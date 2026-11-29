import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:squadra_csi/app/app.dart';
import 'package:squadra_csi/features/auth/data/auth_repository_provider.dart';
import 'package:squadra_csi/features/auth/domain/app_user.dart';
import 'package:squadra_csi/features/auth/presentation/login_page.dart';
import 'package:squadra_csi/features/events/data/event_providers.dart';
import 'package:squadra_csi/features/events/domain/event_type.dart';
import 'package:squadra_csi/features/events/domain/team_event.dart';
import 'package:squadra_csi/features/team/data/team_repository_provider.dart';
import 'package:squadra_csi/features/team/domain/team.dart';
import 'package:squadra_csi/features/team/domain/team_member.dart';
import 'package:squadra_csi/features/team/domain/team_role.dart';
import 'package:squadra_csi/features/team/presentation/team_setup_page.dart';

import 'helpers/fake_auth_repository.dart';
import 'helpers/fake_event_repository.dart';
import 'helpers/fake_team_repository.dart';
import 'helpers/fake_venue_repository.dart';

const _testUser = AppUser(id: 'test-user', email: 'mario@example.com');

const _testTeam = Team(
  id: 'team-1',
  name: 'Real Bellusco',
  inviteCode: 'ABC234',
);

const _testMembers = [
  TeamMember(userId: 'test-user', displayName: 'Mario', role: TeamRole.manager),
  TeamMember(userId: 'u2', displayName: 'Luca', role: TeamRole.player),
];

TeamEvent _upcomingMatch() {
  return TeamEvent(
    id: 'e1',
    type: EventType.match,
    startsAt: DateTime.now().add(const Duration(days: 3)),
    venueName: 'Comunale',
    venueAddress: 'Via Roma 1',
    createdBy: 'test-user',
    opponent: 'Usmate',
  );
}

Widget _buildApp({
  AppUser? user,
  Team? team,
  List<TeamMember> members = const [],
  List<TeamEvent> events = const [],
}) {
  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(
        FakeAuthRepository(initialUser: user),
      ),
      teamRepositoryProvider.overrideWithValue(
        FakeTeamRepository(team: team, members: members),
      ),
      eventRepositoryProvider.overrideWithValue(
        FakeEventRepository(events: events),
      ),
      venueRepositoryProvider.overrideWithValue(FakeVenueRepository()),
    ],
    child: const App(),
  );
}

void main() {
  testWidgets('mostra il login se nessuno è autenticato', (tester) async {
    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets("mostra il setup se l'utente non ha una squadra", (tester) async {
    await tester.pumpWidget(_buildApp(user: _testUser));
    await tester.pumpAndSettle();

    expect(find.byType(TeamSetupPage), findsOneWidget);
  });

  testWidgets("mostra il calendario se l'utente ha una squadra", (
    tester,
  ) async {
    await tester.pumpWidget(_buildApp(user: _testUser, team: _testTeam));
    await tester.pumpAndSettle();

    expect(find.text('Calendario'), findsOneWidget);
    expect(find.text('Nessun evento in programma'), findsOneWidget);
  });

  testWidgets('mostra le partite in calendario', (tester) async {
    await tester.pumpWidget(
      _buildApp(user: _testUser, team: _testTeam, events: [_upcomingMatch()]),
    );
    await tester.pumpAndSettle();

    expect(find.text('Partita contro Usmate'), findsOneWidget);
  });

  testWidgets("apre il dettaglio con l'indirizzo e Maps", (tester) async {
    await tester.pumpWidget(
      _buildApp(
        user: _testUser,
        team: _testTeam,
        members: _testMembers,
        events: [_upcomingMatch()],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Partita contro Usmate'));
    await tester.pumpAndSettle();

    expect(find.text('Via Roma 1'), findsOneWidget);
    expect(find.text('Apri in Maps'), findsOneWidget);
    expect(find.byIcon(Icons.delete_outline), findsOneWidget);
  });

  testWidgets('apre il profilo dal calendario', (tester) async {
    await tester.pumpWidget(_buildApp(user: _testUser, team: _testTeam));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.person));
    await tester.pumpAndSettle();

    expect(find.text('Profilo'), findsOneWidget);
    expect(find.text('mario@example.com'), findsOneWidget);
  });

  testWidgets('mostra la rosa con il codice invito', (tester) async {
    await tester.pumpWidget(
      _buildApp(user: _testUser, team: _testTeam, members: _testMembers),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.groups));
    await tester.pumpAndSettle();

    expect(find.text('ABC234'), findsOneWidget);
    expect(find.text('Dirigente'), findsOneWidget);
    expect(find.text('Giocatore'), findsOneWidget);
    expect(find.text('Tu'), findsOneWidget);
  });
}
