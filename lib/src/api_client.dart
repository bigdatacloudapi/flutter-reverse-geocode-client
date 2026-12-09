import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'geo_location.dart';
import 'location_data.dart';

/// Internal API client for reverse geocoding requests.
/// This is not exported and should not be used directly by consumers.
class ApiClient {
  static const String _apiUrl =
      'https://api.bigdatacloud.net/data/reverse-geocode-client';

  /// Makes a reverse geocoding request to BigDataCloud API.
  ///
  /// If no coordinates provided, uses IP geolocation fallback.
  /// [client] is exposed for testing only.
  static Future<LocationData> reverseGeocode({
    double? latitude,
    double? longitude,
    String language = 'en',
    http.Client? client,
  }) async {
    final params = <String, String>{
      'localityLanguage': language,
    };

    if (latitude != null && longitude != null) {
      params['latitude'] = latitude.toString();
      params['longitude'] = longitude.toString();
    }

    final uri = Uri.parse(_apiUrl).replace(queryParameters: params);
    final httpClient = client ?? http.Client();
    final shouldCloseClient = client == null;

    try {
      final response = await httpClient.get(uri);

      if (response.statusCode == 402) {
        throw FairUseViolationException(
          'HTTP 402: Fair-use policy violation. IP address temporarily banned.',
        );
      }

      if (response.statusCode == 400) {
        try {
          final json = jsonDecode(response.body) as Map<String, dynamic>;
          final description =
              json['description'] as String? ?? 'Invalid request';
          throw ReverseGeocodeException(400, description);
        } catch (e) {
          if (e is ReverseGeocodeException) rethrow;
          throw ReverseGeocodeException(
              400, 'Invalid coordinates or request parameters');
        }
      }

      if (response.statusCode != 200) {
        throw ReverseGeocodeException(
          response.statusCode,
          'BigDataCloud API returned ${response.statusCode}',
        );
      }

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return LocationData.fromJson(json);
    } finally {
      if (shouldCloseClient) {
        httpClient.close();
      }
    }
  }
}
