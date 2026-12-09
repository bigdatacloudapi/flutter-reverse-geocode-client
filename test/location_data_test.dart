import 'package:flutter_test/flutter_test.dart';
import 'package:bigdatacloud_reverse_geocode_client/bigdatacloud_reverse_geocode_client.dart';

void main() {
  group('LocationData', () {
    test('fromJson parses Adelaide coordinates response correctly', () {
      final json = {
        'latitude': -34.9285,
        'longitude': 138.6007,
        'lookupSource': 'coordinates',
        'localityLanguageRequested': 'en',
        'continent': 'Oceania',
        'continentCode': 'OC',
        'countryName': 'Australia',
        'countryCode': 'AU',
        'principalSubdivision': 'South Australia',
        'principalSubdivisionCode': 'AU-SA',
        'city': 'Adelaide',
        'locality': 'Adelaide city centre',
        'postcode': '5000',
        'plusCode': '4QQW3JC2+J7',
        'localityInfo': {
          'administrative': [
            {
              'name': 'South Australia',
              'description': 'state',
              'order': 1,
              'adminLevel': 4,
              'isoCode': 'AU-SA',
              'isoName': 'South Australia',
            }
          ],
          'informative': [
            {
              'name': 'Adelaide',
              'description': 'city',
              'order': 2,
            }
          ],
        },
      };

      final location = LocationData.fromJson(json);

      expect(location.latitude, -34.9285);
      expect(location.longitude, 138.6007);
      expect(location.lookupSource, LookupSource.coordinates);
      expect(location.localityLanguageRequested, 'en');
      expect(location.continent, 'Oceania');
      expect(location.continentCode, 'OC');
      expect(location.countryName, 'Australia');
      expect(location.countryCode, 'AU');
      expect(location.principalSubdivision, 'South Australia');
      expect(location.principalSubdivisionCode, 'AU-SA');
      expect(location.city, 'Adelaide');
      expect(location.locality, 'Adelaide city centre');
      expect(location.postcode, '5000');
      expect(location.plusCode, '4QQW3JC2+J7');
      expect(location.localityInfo, isNotNull);
      expect(location.localityInfo!['administrative'], isList);
      expect(location.fips, isNull);
      expect(location.csdCode, isNull);
    });

    test('fromJson handles IP geolocation response', () {
      final json = {
        'latitude': 37.7749,
        'longitude': -122.4194,
        'lookupSource': 'ip geolocation',
        'city': 'San Francisco',
        'countryName': 'United States',
        'countryCode': 'US',
      };

      final location = LocationData.fromJson(json);

      expect(location.lookupSource, LookupSource.ipGeolocation);
      expect(location.city, 'San Francisco');
      expect(location.countryName, 'United States');
    });

    test('fromJson handles ocean point with empty strings', () {
      final json = {
        'latitude': -40.0,
        'longitude': 160.0,
        'lookupSource': 'coordinates',
        'continent': '',
        'continentCode': '',
        'countryName': '',
        'countryCode': '',
        'city': '',
        'locality': '',
        'postcode': '',
        'principalSubdivision': '',
        'principalSubdivisionCode': '',
        'localityInfo': {
          'administrative': [],
          'informative': [],
        },
      };

      final location = LocationData.fromJson(json);

      expect(location.latitude, -40.0);
      expect(location.longitude, 160.0);
      expect(location.lookupSource, LookupSource.coordinates);
      expect(location.city, '');
      expect(location.countryName, '');
      expect(location.countryCode, '');
    });

    test('fromJson handles optional fields missing', () {
      final json = {
        'latitude': 51.5074,
        'longitude': -0.1278,
        'lookupSource': 'coordinates',
        'city': 'London',
        'countryName': 'United Kingdom',
        'countryCode': 'GB',
      };

      final location = LocationData.fromJson(json);

      expect(location.plusCode, isNull);
      expect(location.localityInfo, isNull);
      expect(location.fips, isNull);
      expect(location.csdCode, isNull);
      expect(location.postcode, '');
      expect(location.locality, '');
    });

    test('toString returns expected format', () {
      final location = LocationData(
        latitude: -34.9285,
        longitude: 138.6007,
        lookupSource: LookupSource.coordinates,
        city: 'Adelaide',
        countryName: 'Australia',
      );

      expect(location.toString(), 'Adelaide, Australia (coordinates)');
    });

    test('toString with IP geolocation source', () {
      final location = LocationData(
        latitude: 37.7749,
        longitude: -122.4194,
        lookupSource: LookupSource.ipGeolocation,
        city: 'San Francisco',
        countryName: 'United States',
      );

      expect(
          location.toString(), 'San Francisco, United States (ip geolocation)');
    });
  });
}
