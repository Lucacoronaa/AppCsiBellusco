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
import 'package:squadra_csi/features/events/presentation/add_venue_dialog.dart';
import 'package:squadra_csi/features/events/presentation/calendar_provider.dart';
import 'package:squadra_csi/features/events/presentation/event_formatting.dart';
import 'package:squadra_csi/features/team/presentation/team_providers.dart';

const _meetingOptions = [0, 15, 30, 45, 60];

class CreateEventPage extends ConsumerStatefulWidget {
  const CreateEventPage({super.key});

  @override
  ConsumerState<CreateEventPage> createState() => _CreateEventPageState();
}

class _CreateEventPageState extends ConsumerState<CreateEventPage> {
  final _formKey = GlobalKey<FormState>();
  final _opponentController = TextEditingController();
  EventType _type = EventType.match;
  bool _isHome = true;
  DateTime? _date;
  TimeOfDay? _time;
  int _meetingMinutes = 30;
  String? _venueId;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void dispose() {
    _opponentController.dispose();
    super.dispose();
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

  Future<void> _addVenue() async {
    final venue = await showDialog<Venue>(
      context: context,
      builder: (_) => const AddVenueDialog(),
    );
    if (venue != null && mounted) {
      setState(() => _venueId = venue.id);
    }
  }

  Future<void> _save() async {
    final isFormValid = _formKey.currentState!.validate();
    final date = _date;
    final time = _time;
    final venues = ref.read(venuesProvider).value ?? const <Venue>[];
    final venue = venues.where((v) => v.id == _venueId).firstOrNull;

    if (!isFormValid) {
      return;
    }
    if (date == null || time == null) {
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
      startsAt: DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      ),
      venue: venue,
      meetingBefore: _meetingMinutes == 0
          ? null
          : Duration(minutes: _meetingMinutes),
      opponent: _type == EventType.match
          ? _opponentController.text.trim()
          : null,
      isHome: _isHome,
    );

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      await ref
          .read(eventRepositoryProvider)
          .createEvents(teamId: team.id, createdBy: user.id, drafts: [draft]);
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
                  : const Text('Salva'),
            ),
          ],
        ),
      ),
    );
  }
}
