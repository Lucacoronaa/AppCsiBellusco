import 'package:intl/intl.dart';
import 'package:squadra_csi/features/events/domain/team_event.dart';

String formatEventDay(DateTime date) =>
    DateFormat('EEE d MMM', 'it').format(date);

String formatEventLongDay(DateTime date) =>
    DateFormat('EEEE d MMMM', 'it').format(date);

String formatEventTime(DateTime date) => DateFormat('HH:mm', 'it').format(date);

String eventTitle(TeamEvent event) {
  if (!event.isMatch) {
    return 'Allenamento';
  }
  final opponent = event.opponent ?? 'Avversario';
  return 'Partita contro $opponent';
}
