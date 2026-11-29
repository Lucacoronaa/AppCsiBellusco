import 'package:squadra_csi/features/events/domain/team_event.dart';
import 'package:squadra_csi/features/team/domain/team_role.dart';

bool canDeleteEvent({
  required TeamEvent event,
  required String userId,
  required TeamRole role,
}) {
  return event.createdBy == userId || role.canManageEvents;
}
