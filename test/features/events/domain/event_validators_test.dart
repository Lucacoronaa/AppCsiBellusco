import 'package:flutter_test/flutter_test.dart';
import 'package:squadra_csi/features/events/domain/event_validators.dart';

void main() {
  test('accetta un indirizzo completo', () {
    expect(isValidAddress('Via Roma 1, Bellusco'), isTrue);
  });

  test('rifiuta un avversario vuoto', () {
    expect(isValidOpponent('   '), isFalse);
  });
}
