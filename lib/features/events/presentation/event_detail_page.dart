import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:squadra_csi/features/auth/presentation/auth_state_provider.dart';
import 'package:squadra_csi/features/events/data/event_providers.dart';
import 'package:squadra_csi/features/events/domain/event_failure.dart';
import 'package:squadra_csi/features/events/domain/event_permission.dart';
import 'package:squadra_csi/features/events/domain/team_event.dart';
import 'package:squadra_csi/features/events/presentation/calendar_provider.dart';
import 'package:squadra_csi/features/events/presentation/event_formatting.dart';
import 'package:squadra_csi/features/events/presentation/map_link.dart';
import 'package:squadra_csi/features/team/domain/team_role.dart';
import 'package:squadra_csi/features/team/presentation/team_providers.dart';
import 'package:url_launcher/url_launcher.dart';

class EventDetailPage extends ConsumerWidget {
  const EventDetailPage({required this.eventId, super.key});

  final String eventId;

  Future<void> _openMaps(BuildContext context, String address) async {
    final opened = await launchUrl(
      mapsUri(address),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Impossibile aprire Maps.')));
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    TeamEvent event,
    String teamId,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Eliminare l'evento?"),
        content: const Text(
          'Verrà rimosso dal calendario di tutta la squadra.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Annulla'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Elimina'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }

    try {
      await ref
          .read(eventRepositoryProvider)
          .deleteEvent(teamId: teamId, eventId: event.id);
      if (context.mounted) {
        context.pop();
      }
    } on EventFailure {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Eliminazione non riuscita.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(upcomingEventsProvider).value ?? const [];
    final event = events.where((e) => e.id == eventId).firstOrNull;
    final team = ref.watch(currentTeamProvider).value;
    final userId = ref.watch(authStateChangesProvider).value?.id;
    final role = ref.watch(currentMemberProvider)?.role ?? TeamRole.player;

    if (event == null || team == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Evento non trovato.')),
      );
    }

    final meetingAt = event.meetingAt;
    final canDelete =
        userId != null &&
        canDeleteEvent(event: event, userId: userId, role: role);

    return Scaffold(
      appBar: AppBar(
        title: Text(eventTitle(event)),
        actions: [
          if (canDelete)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Elimina',
              onPressed: () => _confirmDelete(context, ref, event, team.id),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(Icons.event),
            title: Text(formatEventLongDay(event.startsAt)),
            subtitle: Text('Inizio ${formatEventTime(event.startsAt)}'),
          ),
          if (meetingAt != null)
            ListTile(
              leading: const Icon(Icons.groups),
              title: Text('Ritrovo ${formatEventTime(meetingAt)}'),
            ),
          if (event.isMatch)
            ListTile(
              leading: Icon(event.isHome ? Icons.home : Icons.directions_car),
              title: Text(event.isHome ? 'In casa' : 'Trasferta'),
            ),
          ListTile(
            leading: const Icon(Icons.place),
            title: Text(event.venueName),
            subtitle: Text(event.venueAddress),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => _openMaps(context, event.venueAddress),
            icon: const Icon(Icons.map),
            label: const Text('Apri in Maps'),
          ),
        ],
      ),
    );
  }
}
