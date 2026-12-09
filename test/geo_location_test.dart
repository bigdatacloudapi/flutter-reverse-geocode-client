import 'package:flutter_test/flutter_test.dart';
import 'package:bigdatacloud_reverse_geocode_client/src/geo_location.dart';

void main() {
  group('GeoLocation exceptions', () {
    test('FairUseViolationException has proper message', () {
      final exception = FairUseViolationException('Test message');
      
      expect(exception.message, 'Test message');
      expect(
        exception.toString(),
        contains('FairUseViolationException'),
      );
      expect(
        exception.toString(),
        contains('fair-use policy'),
      );
    });

    test('ReverseGeocodeException has proper format', () {
      final exception = ReverseGeocodeException(400, 'Invalid coordinates');
      
      expect(exception.statusCode, 400);
      expect(exception.message, 'Invalid coordinates');
      expect(
        exception.toString(),
        'ReverseGeocodeException (400): Invalid coordinates',
      );
    });

    test('TimeoutException has proper message', () {
      final exception = TimeoutException('GPS timeout');
      
      expect(exception.toString(), 'GPS timeout');
    });
  });
}
