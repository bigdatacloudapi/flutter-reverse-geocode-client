import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'api_client.dart';
import 'location_data.dart';

/// Internal helper for GeoLocation.detect() that allows dependency injection for testing.
/// This is not exported and should not be used by consumers.
Future<LocationData> detectInternal({
  String language = 'en',
  http.Client? httpClient,
}) async {
  Position? position;

  try {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if ((permission == LocationPermission.whileInUse ||
            permission == LocationPermission.always) &&
        await Geolocator.isLocationServiceEnabled()) {
      position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
          timeLimit: Duration(seconds: 10),
        ),
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw TimeoutException('GPS timeout'),
      );
    }
  } catch (e) {
    position = null;
  }

  return ApiClient.reverseGeocode(
    latitude: position?.latitude,
    longitude: position?.longitude,
    language: language,
    client: httpClient,
  );
}
