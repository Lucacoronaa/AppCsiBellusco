import 'package:flutter_test/flutter_test.dart';
import 'package:squadra_csi/features/events/domain/event_permission.dart';
import 'package:squadra_csi/features/events/domain/event_type.dart';
import 'package:squadra_csi/features/events/domain/team_event.dart';
import 'package:squadra_csi/features/team/domain/team_role.dart';

final _event = TeamEvent(
  id: 'e1',
  type: EventType.training,
  startsAt: DateTime(2026, 12, 1, 20, 30),
  venueName: 'Comunale',
  venueAddress: 'Via Roma 1',
  createdBy: 'autore',
);

void main() {
  test("chi ha creato l'evento può cancellarlo", () {
    expect(
      canDeleteEvent(event: _event, userId: 'autore', role: TeamRole.player),
      isTrue,
    );
  });

  test('il dirigente può cancellare gli eventi degli altri', () {
    expect(
      canDeleteEvent(event: _event, userId: 'altro', role: TeamRole.manager),
      isTrue,
    );
  });

  test('un giocatore non può cancellare gli eventi degli altri', () {
    expect(
      canDeleteEvent(event: _event, userId: 'altro', role: TeamRole.player),
      isFalse,
    );
  });
}
