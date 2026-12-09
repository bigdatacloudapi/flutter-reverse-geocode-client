import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:bigdatacloud_reverse_geocode_client/src/geo_location.dart';
import 'package:bigdatacloud_reverse_geocode_client/src/api_client.dart';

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
        contains('temporarily banned'),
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
  });

  group('ApiClient.reverseGeocode', () {
    test('throws FairUseViolationException on HTTP 402', () async {
      final mockClient = MockClient((request) async {
        return http.Response('', 402);
      });

      expect(
        () => ApiClient.reverseGeocode(
          latitude: -34.9285,
          longitude: 138.6007,
          client: mockClient,
        ),
        throwsA(isA<FairUseViolationException>()),
      );
    });

    test('throws ReverseGeocodeException on HTTP 400 with error body',
        () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          '{"status":401,"description":"invalid coordinates provided"}',
          400,
        );
      });

      try {
        await ApiClient.reverseGeocode(
          latitude: 999,
          longitude: 999,
          client: mockClient,
        );
        fail('Should have thrown ReverseGeocodeException');
      } on ReverseGeocodeException catch (e) {
        expect(e.statusCode, 400);
        expect(e.message, contains('invalid coordinates'));
      }
    });

    test('parses successful response correctly', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          '''
          {
            "latitude": -34.9285,
            "longitude": 138.6007,
            "lookupSource": "coordinates",
            "city": "Adelaide",
            "countryName": "Australia",
            "countryCode": "AU"
          }
          ''',
          200,
        );
      });

      final result = await ApiClient.reverseGeocode(
        latitude: -34.9285,
        longitude: 138.6007,
        client: mockClient,
      );

      expect(result.city, 'Adelaide');
      expect(result.countryName, 'Australia');
      expect(result.countryCode, 'AU');
    });

    test('handles IP fallback when no coordinates provided', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.queryParameters.containsKey('latitude'), false);
        expect(request.url.queryParameters.containsKey('longitude'), false);
        return http.Response(
          '''
          {
            "latitude": 37.7749,
            "longitude": -122.4194,
            "lookupSource": "ip geolocation",
            "city": "San Francisco",
            "countryName": "United States",
            "countryCode": "US"
          }
          ''',
          200,
        );
      });

      final result = await ApiClient.reverseGeocode(
        client: mockClient,
      );

      expect(result.city, 'San Francisco');
      expect(result.countryName, 'United States');
    });
  });
}
