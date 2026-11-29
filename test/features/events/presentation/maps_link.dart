import 'package:flutter_test/flutter_test.dart';
import 'package:squadra_csi/features/events/presentation/map_link.dart';

void main() {
  test("codifica l'indirizzo nel link di Google Maps", () {
    expect(
      mapsUri(' Via Roma 1, Bellusco ').toString(),
      'https://www.google.com/maps/search/?api=1&query=Via+Roma+1%2C+Bellusco',
    );
  });
}
