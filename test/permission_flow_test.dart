import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator_platform_interface/geolocator_platform_interface.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:bigdatacloud_reverse_geocode_client/src/geo_location_internal.dart';

class FakeGeolocatorPlatform extends GeolocatorPlatform
    with MockPlatformInterfaceMixin {
  LocationPermission _permission;
  final bool _serviceEnabled;
  final Position? _position;

  FakeGeolocatorPlatform({
    required LocationPermission permission,
    required bool serviceEnabled,
    Position? position,
  })  : _permission = permission,
        _serviceEnabled = serviceEnabled,
        _position = position;

  @override
  Future<LocationPermission> checkPermission() async => _permission;

  @override
  Future<LocationPermission> requestPermission() async {
    // Simulate user granting permission
    if (_permission == LocationPermission.denied) {
      _permission = LocationPermission.whileInUse;
    }
    return _permission;
  }

  @override
  Future<bool> isLocationServiceEnabled() async => _serviceEnabled;

  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async {
    final position = _position;
    if (position != null) {
      return position;
    }
    throw Exception('No position available');
  }

  // Minimal implementations for other required methods
  @override
  Future<Position?> getLastKnownPosition({
    bool forceLocationManager = false,
  }) async {
    throw UnimplementedError();
  }

  @override
  Stream<Position> getPositionStream({
    LocationSettings? locationSettings,
  }) {
    throw UnimplementedError();
  }

  @override
  Stream<ServiceStatus> getServiceStatusStream() {
    throw UnimplementedError();
  }

  @override
  Future<LocationAccuracyStatus> getLocationAccuracy() async {
    throw UnimplementedError();
  }

  @override
  Future<bool> openAppSettings() async {
    throw UnimplementedError();
  }

  @override
  Future<bool> openLocationSettings() async {
    throw UnimplementedError();
  }

  @override
  Future<LocationAccuracyStatus> requestTemporaryFullAccuracy({
    required String purposeKey,
  }) async {
    throw UnimplementedError();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('GeoLocation permission flow', () {
    tearDown(() {
      // Reset to default after each test
      GeolocatorPlatform.instance = GeolocatorPlatform.instance;
    });

    test('denied → user grants whileInUse → coordinates used', () async {
      final adelaide = Position(
        latitude: -34.9285,
        longitude: 138.6007,
        timestamp: DateTime.now(),
        accuracy: 10.0,
        altitude: 0.0,
        altitudeAccuracy: 0.0,
        heading: 0.0,
        headingAccuracy: 0.0,
        speed: 0.0,
        speedAccuracy: 0.0,
      );

      GeolocatorPlatform.instance = FakeGeolocatorPlatform(
        permission: LocationPermission.denied,
        serviceEnabled: true,
        position: adelaide,
      );

      final mockClient = MockClient((request) async {
        // Verify coordinates are present in the request
        expect(request.url.queryParameters['latitude'], '-34.9285');
        expect(request.url.queryParameters['longitude'], '138.6007');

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

      final result = await detectInternal(httpClient: mockClient);

      expect(result.city, 'Adelaide');
      expect(result.countryName, 'Australia');
      expect(result.latitude, -34.9285);
      expect(result.longitude, 138.6007);
    });

    test('deniedForever → IP fallback with no coordinates', () async {
      GeolocatorPlatform.instance = FakeGeolocatorPlatform(
        permission: LocationPermission.deniedForever,
        serviceEnabled: true,
        position: null,
      );

      final mockClient = MockClient((request) async {
        // Verify NO coordinates are sent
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

      final result = await detectInternal(httpClient: mockClient);

      expect(result.city, 'San Francisco');
      expect(result.countryName, 'United States');
      expect(result.latitude, 37.7749);
      expect(result.longitude, -122.4194);
    });

    test('location services disabled → IP fallback', () async {
      final adelaide = Position(
        latitude: -34.9285,
        longitude: 138.6007,
        timestamp: DateTime.now(),
        accuracy: 10.0,
        altitude: 0.0,
        altitudeAccuracy: 0.0,
        heading: 0.0,
        headingAccuracy: 0.0,
        speed: 0.0,
        speedAccuracy: 0.0,
      );

      GeolocatorPlatform.instance = FakeGeolocatorPlatform(
        permission: LocationPermission.whileInUse,
        serviceEnabled: false, // Location services off
        position: adelaide,
      );

      final mockClient = MockClient((request) async {
        // Verify NO coordinates are sent because services are disabled
        expect(request.url.queryParameters.containsKey('latitude'), false);
        expect(request.url.queryParameters.containsKey('longitude'), false);

        return http.Response(
          '''
          {
            "latitude": 51.5074,
            "longitude": -0.1278,
            "lookupSource": "ip geolocation",
            "city": "London",
            "countryName": "United Kingdom",
            "countryCode": "GB"
          }
          ''',
          200,
        );
      });

      final result = await detectInternal(httpClient: mockClient);

      expect(result.city, 'London');
      expect(result.countryName, 'United Kingdom');
    });

    test('permission already granted (whileInUse) → coordinates used',
        () async {
      final sydney = Position(
        latitude: -33.8688,
        longitude: 151.2093,
        timestamp: DateTime.now(),
        accuracy: 10.0,
        altitude: 0.0,
        altitudeAccuracy: 0.0,
        heading: 0.0,
        headingAccuracy: 0.0,
        speed: 0.0,
        speedAccuracy: 0.0,
      );

      GeolocatorPlatform.instance = FakeGeolocatorPlatform(
        permission: LocationPermission.whileInUse,
        serviceEnabled: true,
        position: sydney,
      );

      final mockClient = MockClient((request) async {
        expect(request.url.queryParameters['latitude'], '-33.8688');
        expect(request.url.queryParameters['longitude'], '151.2093');

        return http.Response(
          '''
          {
            "latitude": -33.8688,
            "longitude": 151.2093,
            "lookupSource": "coordinates",
            "city": "Sydney",
            "countryName": "Australia",
            "countryCode": "AU"
          }
          ''',
          200,
        );
      });

      final result = await detectInternal(httpClient: mockClient);

      expect(result.city, 'Sydney');
      expect(result.countryName, 'Australia');
    });

    test('permission always → coordinates used', () async {
      final melbourne = Position(
        latitude: -37.8136,
        longitude: 144.9631,
        timestamp: DateTime.now(),
        accuracy: 10.0,
        altitude: 0.0,
        altitudeAccuracy: 0.0,
        heading: 0.0,
        headingAccuracy: 0.0,
        speed: 0.0,
        speedAccuracy: 0.0,
      );

      GeolocatorPlatform.instance = FakeGeolocatorPlatform(
        permission: LocationPermission.always,
        serviceEnabled: true,
        position: melbourne,
      );

      final mockClient = MockClient((request) async {
        expect(request.url.queryParameters['latitude'], '-37.8136');
        expect(request.url.queryParameters['longitude'], '144.9631');

        return http.Response(
          '''
          {
            "latitude": -37.8136,
            "longitude": 144.9631,
            "lookupSource": "coordinates",
            "city": "Melbourne",
            "countryName": "Australia",
            "countryCode": "AU"
          }
          ''',
          200,
        );
      });

      final result = await detectInternal(httpClient: mockClient);

      expect(result.city, 'Melbourne');
      expect(result.countryName, 'Australia');
    });
  });
}
