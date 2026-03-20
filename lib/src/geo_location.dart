import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'location_data.dart';

/// Free reverse geocoding powered by BigDataCloud.
/// No API key needed. GPS with automatic IP geolocation fallback.
class GeoLocation {
  static const String _apiUrl = 'https://api.bigdatacloud.net/data/reverse-geocode-client';

  /// Detect the user's location automatically.
  /// Tries GPS first, falls back to IP geolocation if GPS is unavailable or denied.
  ///
  /// [language] — ISO 639-1 language code for locality names (default: 'en')
  /// [timeout] — GPS timeout in seconds (default: 10)
  static Future<LocationData> detect({
    String language = 'en',
    int timeout = 10,
  }) async {
    double? lat;
    double? lng;

    // Try GPS
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }

      final finalPermission = await Geolocator.checkPermission();
      if (finalPermission == LocationPermission.whileInUse ||
          finalPermission == LocationPermission.always) {
        final position = await Geolocator.getCurrentPosition(
          locationSettings: LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: timeout),
          ),
        );
        lat = position.latitude;
        lng = position.longitude;
      }
    } catch (_) {
      // GPS failed — fall through to IP fallback
    }

    return reverseGeocode(latitude: lat, longitude: lng, language: language);
  }

  /// Reverse geocode specific coordinates.
  /// If no coordinates provided, uses IP geolocation fallback.
  ///
  /// [latitude] — GPS latitude (optional)
  /// [longitude] — GPS longitude (optional)
  /// [language] — ISO 639-1 language code (default: 'en')
  static Future<LocationData> reverseGeocode({
    double? latitude,
    double? longitude,
    String language = 'en',
  }) async {
    final params = <String, String>{
      'localityLanguage': language,
    };

    if (latitude != null && longitude != null) {
      params['latitude'] = latitude.toString();
      params['longitude'] = longitude.toString();
    }

    final uri = Uri.parse(_apiUrl).replace(queryParameters: params);
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('BigDataCloud API returned ${response.statusCode}');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return LocationData.fromJson(json);
  }
}
