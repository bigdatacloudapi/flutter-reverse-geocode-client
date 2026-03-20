import 'dart:convert';
import 'package:http/http.dart' as http;
import 'location_data.dart';

/// Free reverse geocoding powered by BigDataCloud.
/// No API key needed. Works with any GPS coordinates or falls back to IP geolocation.
class GeoLocation {
  static const String _apiUrl =
      'https://api.bigdatacloud.net/data/reverse-geocode-client';

  /// Reverse geocode coordinates to location data.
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
