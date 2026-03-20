/// Location data returned by BigDataCloud's reverse geocoding API.
class LocationData {
  final double latitude;
  final double longitude;
  final String lookupSource; // "coordinates" or "ipGeolocation"
  final String continent;
  final String continentCode;
  final String countryName;
  final String countryCode;
  final String principalSubdivision;
  final String principalSubdivisionCode;
  final String city;
  final String locality;
  final String postcode;

  LocationData({
    required this.latitude,
    required this.longitude,
    required this.lookupSource,
    this.continent = '',
    this.continentCode = '',
    this.countryName = '',
    this.countryCode = '',
    this.principalSubdivision = '',
    this.principalSubdivisionCode = '',
    this.city = '',
    this.locality = '',
    this.postcode = '',
  });

  factory LocationData.fromJson(Map<String, dynamic> json) {
    return LocationData(
      latitude: (json['latitude'] ?? 0).toDouble(),
      longitude: (json['longitude'] ?? 0).toDouble(),
      lookupSource: json['lookupSource'] ?? '',
      continent: json['continent'] ?? '',
      continentCode: json['continentCode'] ?? '',
      countryName: json['countryName'] ?? '',
      countryCode: json['countryCode'] ?? '',
      principalSubdivision: json['principalSubdivision'] ?? '',
      principalSubdivisionCode: json['principalSubdivisionCode'] ?? '',
      city: json['city'] ?? '',
      locality: json['locality'] ?? '',
      postcode: json['postcode'] ?? '',
    );
  }

  @override
  String toString() => '$city, $countryName ($lookupSource)';
}
