# bigdatacloud_reverse_geocode_client

Free reverse geocoding for Flutter & Dart — detect city, country, and locality from the device's current GPS location with automatic IP fallback. **No API key needed.**

[![pub package](https://img.shields.io/pub/v/bigdatacloud_reverse_geocode_client.svg)](https://pub.dev/packages/bigdatacloud_reverse_geocode_client)

Powered by [BigDataCloud's](https://www.bigdatacloud.com) free client-side reverse geocoding API.

## Install

Add to your `pubspec.yaml`:

```yaml
dependencies:
  bigdatacloud_reverse_geocode_client: ^1.1.0
```

Then run:

```bash
flutter pub get
```

## Quick Start

```dart
import 'package:bigdatacloud_reverse_geocode_client/bigdatacloud_reverse_geocode_client.dart';

// Auto-detect: GPS first, IP fallback if permission denied
try {
  final location = await GeoLocation.detect();
  print('${location.city}, ${location.countryName}');
  print('Locality: ${location.locality}');
  print('Postcode: ${location.postcode}');
  print('Source: ${location.lookupSource}');
} on FairUseViolationException catch (e) {
  print('Fair use violation: $e');
} on ReverseGeocodeException catch (e) {
  print('Geocoding error: $e');
}

// Multi-language support
final location = await GeoLocation.detect(language: 'ja');
print(location.countryName); // Japanese country name
```

## How It Works

1. **GPS first** — `GeoLocation.detect()` requests a fresh position with `Geolocator.getCurrentPosition` (never the last-known position)
2. **Automatic fallback** — If GPS permission is denied or unavailable, the API automatically resolves location from the device's IP address
3. **Reverse geocode** — Coordinates (or IP) are sent to BigDataCloud's free API endpoint which returns locality data
4. **No API key** — The client endpoint is completely free with no authentication required

## API Reference

### `GeoLocation.detect()`

Automatically detects the user's current location. Requests a fresh GPS fix first; falls back to IP geolocation if permission is denied.

```dart
static Future<LocationData> detect({
  String language = 'en',  // ISO 639-1 language code
})
```

**Throws:**
- `FairUseViolationException` — HTTP 402, IP address temporarily banned for fair-use violations
- `ReverseGeocodeException` — Other API errors (e.g., HTTP 400 for invalid coordinates)

### `LocationData` Fields

| Field | Type | Description |
|-------|------|-------------|
| `latitude` | `double` | Latitude of the resolved location |
| `longitude` | `double` | Longitude of the resolved location |
| `lookupSource` | `LookupSource` | `coordinates` or `ipGeolocation` |
| `localityLanguageRequested` | `String?` | Requested language code |
| `continent` | `String` | Continent name |
| `continentCode` | `String` | Continent code (e.g., `"OC"`) |
| `countryName` | `String` | Country name |
| `countryCode` | `String` | ISO 3166-1 alpha-2 country code |
| `principalSubdivision` | `String` | State/province/region |
| `principalSubdivisionCode` | `String` | Subdivision code (e.g., `"AU-SA"`) |
| `city` | `String` | City name |
| `locality` | `String` | Locality/suburb name |
| `postcode` | `String` | Postal/zip code |
| `plusCode` | `String?` | Plus Code (e.g., `"4QQW3JC2+J7"`) |
| `localityInfo` | `Map<String, dynamic>?` | Administrative and informative locality data |
| `fips` | `String?` | FIPS code (US locations) |
| `csdCode` | `String?` | CSD code (Canadian locations) |

**Note:** Ocean points and remote locations may return empty strings for `city`, `countryName`, etc., and `localityInfo.administrative` may be an empty array.

## Android / iOS Setup

Since this package uses GPS via `geolocator`, you need to configure platform permissions:

### Android

Add to `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
```

### iOS

Add to `ios/Runner/Info.plist`:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>This app needs access to your location to provide relevant local information.</string>
```

## Fair Use Policy

This library uses BigDataCloud's free client-side reverse geocoding API, governed by the [Fair Use Policy](https://www.bigdatacloud.com/docs/article/fair-use-policy-for-free-client-side-reverse-geocoding-api).

**They resolve the current device's real-time GPS location only.** See the [Fair Use Policy](https://www.bigdatacloud.com/docs/article/fair-use-policy-for-free-client-side-reverse-geocoding-api) for details.

**This API is for client-side use only.** For server-side geocoding or if you need to geocode coordinates you already have, use BigDataCloud's [keyed Reverse Geocoding API](https://www.bigdatacloud.com/docs/reverse-geocoding/reverse-geocode-to-city-api) and [server-side SDKs](https://www.bigdatacloud.com/docs/sdks).

Key rules:
- **Fresh fixes only** — This library requests a fresh position with `Geolocator.getCurrentPosition` (never the last-known position).
- **No caller-supplied coordinates** — The public API does not accept coordinates as parameters. It resolves only the current device's real-time location.
- **User consent required** — Coordinates are obtained via platform geolocation APIs with the user's permission.
- **IP fallback** — If location permission is denied or unavailable, the API is called with no coordinates, triggering IP-based geolocation.

Violations may result in a **temporary 402 error and your IP address being banned**. You can request a review to have the ban lifted (`FairUseViolationException`).

## Privacy

Requests to this free endpoint carry no API key, so BigDataCloud cannot link them to any app, website or person. BigDataCloud does not log requests in full; it keeps only limited samples of request data for service monitoring and abuse prevention. See the [BigDataCloud Privacy and Cookie Policy](https://www.bigdatacloud.com/privacy-and-cookie-policy).

This library itself does not store or log coordinates on the device.

## Need More?

BigDataCloud offers server-side geocoding with extended data:

- **[Keyed Reverse Geocoding API](https://www.bigdatacloud.com/docs/reverse-geocoding/reverse-geocode-to-city-api)** — Server-side API with 50,000 free queries per month
- **[BigDataCloud SDKs](https://www.bigdatacloud.com/docs/sdks)** — Server-side SDKs for multiple languages
- **[IP Geolocation](https://www.bigdatacloud.com/packages/ip-geolocation)** — Detailed IP-based location data

Visit [bigdatacloud.com](https://www.bigdatacloud.com) for the complete API catalogue.

## License

MIT License — see [LICENSE](LICENSE) for details.

Copyright © BigDataCloud Pty Ltd
