/// Lookup source for the location data.
enum LookupSource {
  /// Location resolved from GPS coordinates.
  coordinates,

  /// Location resolved from IP geolocation fallback.
  ipGeolocation,
}

/// Location data returned by BigDataCloud's reverse geocoding API.
class LocationData {
  final double latitude;
  final double longitude;
  final LookupSource lookupSource;
  final String? localityLanguageRequested;
  final String continent;
  final String continentCode;
  final String countryName;
  final String countryCode;
  final String principalSubdivision;
  final String principalSubdivisionCode;
  final String city;
  final String locality;
  final String postcode;
  final String? plusCode;
  final Map<String, dynamic>? localityInfo;
  final String? fips;
  final String? csdCode;

  LocationData({
    required this.latitude,
    required this.longitude,
    required this.lookupSource,
    this.localityLanguageRequested,
    this.continent = '',
    this.continentCode = '',
    this.countryName = '',
    this.countryCode = '',
    this.principalSubdivision = '',
    this.principalSubdivisionCode = '',
    this.city = '',
    this.locality = '',
    this.postcode = '',
    this.plusCode,
    this.localityInfo,
    this.fips,
    this.csdCode,
  });

  factory LocationData.fromJson(Map<String, dynamic> json) {
    final lookupSourceStr = json['lookupSource'] as String? ?? '';
    final lookupSource = lookupSourceStr == 'coordinates'
        ? LookupSource.coordinates
        : LookupSource.ipGeolocation;

    return LocationData(
      latitude: (json['latitude'] ?? 0.0).toDouble(),
      longitude: (json['longitude'] ?? 0.0).toDouble(),
      lookupSource: lookupSource,
      localityLanguageRequested: json['localityLanguageRequested'] as String?,
      continent: json['continent'] as String? ?? '',
      continentCode: json['continentCode'] as String? ?? '',
      countryName: json['countryName'] as String? ?? '',
      countryCode: json['countryCode'] as String? ?? '',
      principalSubdivision: json['principalSubdivision'] as String? ?? '',
      principalSubdivisionCode:
          json['principalSubdivisionCode'] as String? ?? '',
      city: json['city'] as String? ?? '',
      locality: json['locality'] as String? ?? '',
      postcode: json['postcode'] as String? ?? '',
      plusCode: json['plusCode'] as String?,
      localityInfo: json['localityInfo'] as Map<String, dynamic>?,
      fips: json['fips'] as String?,
      csdCode: json['csdCode'] as String?,
    );
  }

  @override
  String toString() {
    final sourceStr = lookupSource == LookupSource.coordinates
        ? 'coordinates'
        : 'ip geolocation';
    return '$city, $countryName ($sourceStr)';
  }
}
