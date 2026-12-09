import 'package:bigdatacloud_reverse_geocode_client/bigdatacloud_reverse_geocode_client.dart';

void main() async {
  // Detect user location: tries GPS first, falls back to IP if denied
  try {
    final location = await GeoLocation.detect();
    print('City: ${location.city}');
    print('Country: ${location.countryName}');
    print('Locality: ${location.locality}');
    print('Postcode: ${location.postcode}');
    print('Source: ${location.lookupSource}');
  } on FairUseViolationException catch (e) {
    print('Fair use violation: $e');
  } on ReverseGeocodeException catch (e) {
    print('Geocoding error: $e');
  } catch (e) {
    print('Unexpected error: $e');
  }

  // Detect with different language
  try {
    final location = await GeoLocation.detect(language: 'ja');
    print('Country (Japanese): ${location.countryName}');
  } on FairUseViolationException catch (e) {
    print('Fair use violation: $e');
  } on ReverseGeocodeException catch (e) {
    print('Geocoding error: $e');
  } catch (e) {
    print('Unexpected error: $e');
  }
}
