import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:squadra_csi/features/auth/data/auth_repository_provider.dart';
import 'package:squadra_csi/features/events/data/event_providers.dart';
import 'package:squadra_csi/features/events/domain/event_draft.dart';
import 'package:squadra_csi/features/events/domain/event_failure.dart';
import 'package:squadra_csi/features/events/domain/event_type.dart';
import 'package:squadra_csi/features/events/domain/event_validators.dart';
import 'package:squadra_csi/features/events/domain/venue.dart';
import 'package:squadra_csi/features/events/domain/weekly_series.dart';
import 'package:squadra_csi/features/events/presentation/add_venue_dialog.dart';
import 'package:squadra_csi/features/events/presentation/calendar_provider.dart';
import 'package:squadra_csi/features/events/presentation/event_formatting.dart';
import 'package:squadra_csi/features/team/presentation/team_providers.dart';

const _meetingOptions = [0, 15, 30, 45, 60];

const _weekdayLabels = ['Lun', 'Mar', 'Mer', 'Gio', 'Ven', 'Sab', 'Dom'];

class CreateEventPage extends ConsumerStatefulWidget {
  const CreateEventPage({super.key});

  @override
  ConsumerState<CreateEventPage> createState() => _CreateEventPageState();
}

class _CreateEventPageState extends ConsumerState<CreateEventPage> {
  final _formKey = GlobalKey<FormState>();
  final _opponentController = TextEditingController();
  final Set<int> _weekdays = {};
  EventType _type = EventType.match;
  bool _isHome = true;
  DateTime? _date;
  TimeOfDay? _time;
  int _meetingMinutes = 30;
  String? _venueId;
  bool _repeatWeekly = false;
  DateTime? _repeatUntil;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void dispose() {
    _opponentController.dispose();
    super.dispose();
  }

  bool get _isSeries => _type == EventType.training && _repeatWeekly;

  DateTime? get _startsAt {
    final date = _date;
    final time = _time;
    if (date == null || time == null) {
      return null;
    }
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  List<DateTime> _seriesDates() {
    final start = _startsAt;
    final until = _repeatUntil;
    if (!_isSeries || start == null || until == null) {
      return const [];
    }
    return weeklyOccurrences(
      firstStart: start,
      weekdays: _weekdays,
      until: until,
    );
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? today,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() => _date = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 20, minute: 30),
    );
    if (picked != null && mounted) {
      setState(() => _time = picked);
    }
  }

  Future<void> _pickRepeatUntil() async {
    final start = _date ?? DateUtils.dateOnly(DateTime.now());
    final current = _repeatUntil;
    final initial = current != null && !current.isBefore(start)
        ? current
        : start.add(const Duration(days: 28));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: start,
      lastDate: start.add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() => _repeatUntil = picked);
    }
  }

  Future<void> _addVenue() async {
    final venue = await showDialog<Venue>(
      context: context,
      builder: (_) => const AddVenueDialog(),
    );
    if (venue != null && mounted) {
      setState(() => _venueId = venue.id);
    }
  }

  void _toggleRepeat(bool value) {
    setState(() {
      _repeatWeekly = value;
      final date = _date;
      if (value && _weekdays.isEmpty && date != null) {
        _weekdays.add(date.weekday);
      }
    });
  }

  void _toggleWeekday(int day, {required bool selected}) {
    setState(() {
      if (selected) {
        _weekdays.add(day);
      } else {
        _weekdays.remove(day);
      }
    });
  }

  Future<void> _save() async {
    final isFormValid = _formKey.currentState!.validate();
    final startsAt = _startsAt;
    final venues = ref.read(venuesProvider).value ?? const <Venue>[];
    final venue = venues.where((v) => v.id == _venueId).firstOrNull;

    if (!isFormValid) {
      return;
    }
    if (startsAt == null) {
      setState(() => _errorMessage = 'Scegli data e ora.');
      return;
    }
    if (venue == null) {
      setState(() => _errorMessage = 'Scegli il campo.');
      return;
    }

    final user = ref.read(authRepositoryProvider).currentUser;
    final team = ref.read(currentTeamProvider).value;
    if (user == null || team == null) {
      return;
    }

    final draft = EventDraft(
      type: _type,
      startsAt: startsAt,
      venue: venue,
      meetingBefore: _meetingMinutes == 0
          ? null
          : Duration(minutes: _meetingMinutes),
      opponent: _type == EventType.match
          ? _opponentController.text.trim()
          : null,
      isHome: _isHome,
    );

    final List<EventDraft> drafts;
    if (_isSeries) {
      final dates = _seriesDates();
      if (dates.isEmpty) {
        setState(
          () => _errorMessage =
              'Scegli i giorni e la data di fine della ripetizione.',
        );
        return;
      }
      drafts = [for (final date in dates) draft.withStart(date)];
    } else {
      drafts = [draft];
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      await ref
          .read(eventRepositoryProvider)
          .createEvents(teamId: team.id, createdBy: user.id, drafts: drafts);
      if (mounted) {
        context.pop();
      }
    } on EventFailure {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _errorMessage = 'Salvataggio non riuscito. Riprova.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final venues = ref.watch(venuesProvider).value ?? const <Venue>[];
    final isMatch = _type == EventType.match;
    final date = _date;
    final time = _time;
    final repeatUntil = _repeatUntil;
    final seriesCount = _seriesDates().length;

    return Scaffold(
      appBar: AppBar(title: const Text('Nuovo evento')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            SegmentedButton<EventType>(
              segments: const [
                ButtonSegment(
                  value: EventType.match,
                  label: Text('Partita'),
                  icon: Icon(Icons.sports_soccer),
                ),
                ButtonSegment(
                  value: EventType.training,
                  label: Text('Allenamento'),
                  icon: Icon(Icons.fitness_center),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (selection) =>
                  setState(() => _type = selection.first),
            ),
            const SizedBox(height: 24),
            if (isMatch) ...[
              TextFormField(
                controller: _opponentController,
                decoration: const InputDecoration(labelText: 'Avversario'),
                textCapitalization: TextCapitalization.words,
                validator: (value) => isValidOpponent(value ?? '')
                    ? null
                    : 'Inserisci il nome della squadra avversaria.',
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('In casa'),
                subtitle: Text(
                  _isHome ? 'Giochiamo nel nostro campo' : 'Trasferta',
                ),
                value: _isHome,
                onChanged: (value) => setState(() => _isHome = value),
              ),
              const SizedBox(height: 8),
            ],
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today),
                    label: Text(date == null ? 'Data' : formatEventDay(date)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickTime,
                    icon: const Icon(Icons.schedule),
                    label: Text(time == null ? 'Ora' : time.format(context)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<int>(
              initialValue: _meetingMinutes,
              decoration: const InputDecoration(labelText: 'Ritrovo'),
              items: [
                for (final minutes in _meetingOptions)
                  DropdownMenuItem(
                    value: minutes,
                    child: Text(
                      minutes == 0 ? 'Nessun ritrovo' : '$minutes minuti prima',
                    ),
                  ),
              ],
              onChanged: (value) =>
                  setState(() => _meetingMinutes = value ?? 0),
            ),
            if (!isMatch) ...[
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Ripeti ogni settimana'),
                value: _repeatWeekly,
                onChanged: _toggleRepeat,
              ),
              if (_repeatWeekly) ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (
                      var day = DateTime.monday;
                      day <= DateTime.sunday;
                      day++
                    )
                      FilterChip(
                        label: Text(_weekdayLabels[day - 1]),
                        selected: _weekdays.contains(day),
                        onSelected: (selected) =>
                            _toggleWeekday(day, selected: selected),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _pickRepeatUntil,
                  icon: const Icon(Icons.event_repeat),
                  label: Text(
                    repeatUntil == null
                        ? 'Fino al…'
                        : 'Fino al ${formatEventDay(repeatUntil)}',
                  ),
                ),
              ],
            ],
            const SizedBox(height: 24),
            Text('Campo', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final venue in venues)
                  ChoiceChip(
                    label: Text(venue.name),
                    selected: venue.id == _venueId,
                    onSelected: (_) => setState(() => _venueId = venue.id),
                  ),
                ActionChip(
                  avatar: const Icon(Icons.add, size: 18),
                  label: const Text('Nuovo campo'),
                  onPressed: _addVenue,
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (_errorMessage != null) ...[
              Text(
                _errorMessage!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              const SizedBox(height: 16),
            ],
            FilledButton(
              onPressed: _isSaving ? null : _save,
              child: _isSaving
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      _isSeries && seriesCount > 0
                          ? 'Salva $seriesCount allenamenti'
                          : 'Salva',
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
