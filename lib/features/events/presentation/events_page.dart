import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:squadra_csi/features/events/domain/team_event.dart';
import 'package:squadra_csi/features/events/presentation/calendar_provider.dart';
import 'package:squadra_csi/features/events/presentation/event_formatting.dart';

class EventsPage extends ConsumerWidget {
  const EventsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsState = ref.watch(upcomingEventsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendario'),
        actions: [
          IconButton(
            icon: const Icon(Icons.groups),
            tooltip: 'Rosa',
            onPressed: () => context.push('/team'),
          ),
          IconButton(
            icon: const Icon(Icons.person),
            tooltip: 'Profilo',
            onPressed: () => context.push('/profile'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/events/new'),
        icon: const Icon(Icons.add),
        label: const Text('Nuovo evento'),
      ),
      body: eventsState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) =>
            const Center(child: Text('Impossibile caricare il calendario.')),
        data: (events) => events.isEmpty
            ? const Center(child: Text('Nessun evento in programma'))
            : ListView.builder(
                padding: const EdgeInsets.only(top: 8, bottom: 88),
                itemCount: events.length,
                itemBuilder: (context, index) =>
                    _EventTile(event: events[index]),
              ),
      ),
    );
  }
}

class _EventTile extends StatelessWidget {
  const _EventTile({required this.event});

  final TeamEvent event;

  @override
  Widget build(BuildContext context) {
    final meetingAt = event.meetingAt;
    final when = [
      formatEventDay(event.startsAt),
      formatEventTime(event.startsAt),
      if (meetingAt != null) 'ritrovo ${formatEventTime(meetingAt)}',
    ].join(' · ');
    final where = event.isMatch && !event.isHome
        ? '${event.venueName} (trasferta)'
        : event.venueName;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        leading: Icon(
          event.isMatch ? Icons.sports_soccer : Icons.fitness_center,
        ),
        title: Text(eventTitle(event)),
        subtitle: Text('$when\n$where'),
        isThreeLine: true,
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/events/${event.id}'),
      ),
    );
  }
}
