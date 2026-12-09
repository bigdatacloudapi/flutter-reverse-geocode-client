import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'api_client.dart';
import 'location_data.dart';

/// Exception thrown when BigDataCloud API returns a 402 status code.
/// This indicates the caller has been temporarily banned for fair-use policy violations.
class FairUseViolationException implements Exception {
  final String message;

  FairUseViolationException(this.message);

  @override
  String toString() => 'FairUseViolationException: $message\n\n'
      'Your IP address has been temporarily banned for violating BigDataCloud\'s fair-use policy.\n'
      'The free client-side API is for resolving the current device\'s real-time location only.\n'
      'See: https://www.bigdatacloud.com/docs/article/fair-use-policy-for-free-client-side-reverse-geocoding-api';
}

/// Exception thrown when the API returns an error response.
class ReverseGeocodeException implements Exception {
  final int statusCode;
  final String message;

  ReverseGeocodeException(this.statusCode, this.message);

  @override
  String toString() => 'ReverseGeocodeException ($statusCode): $message';
}

/// Free reverse geocoding powered by BigDataCloud.
/// No API key needed. Resolves the current device's real-time GPS location only.
class GeoLocation {
  /// Automatically detects the user's location.
  ///
  /// Attempts to get the device's current GPS position first. If location
  /// permission is denied or unavailable, calls the API with no coordinates
  /// to fall back to IP geolocation.
  ///
  /// [language] — ISO 639-1 language code for locality names (default: 'en')
  ///
  /// Throws [FairUseViolationException] if the IP has been temporarily banned (HTTP 402).
  /// Throws [ReverseGeocodeException] for other API errors.
  static Future<LocationData> detect({String language = 'en'}) async {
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
    );
  }
}
