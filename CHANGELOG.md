## 1.1.0 - 2026-12-09 (Unreleased)

### Added
- Implemented `GeoLocation.detect()` method that was documented but not present in 1.0.x
- Added `geolocator` dependency for real GPS location access
- Added `LookupSource` enum for type-safe lookup source
- Added optional fields to `LocationData`: `plusCode`, `localityInfo`, `fips`, `csdCode`, `localityLanguageRequested`
- Added `FairUseViolationException` for HTTP 402 errors (temporary ban for fair-use violations)
- Added `ReverseGeocodeException` for API errors with detailed error messages
- Added comprehensive unit tests with fixtures, including HTTP 400 and 402 error mapping
- Added CI workflow for lint, analyse, and test on push/PR
- Added release workflow for pub.dev automated publishing via OIDC

### Changed
- Improved error handling: 400 errors now parse API error descriptions from response body
- Updated GPS location logic: now checks permission after requesting if initially denied
- Requests fresh position with `Geolocator.getCurrentPosition` (never the last-known position)
- Updated README with correct API fields, Australian English, and accurate fair-use policy wording
- Updated example to compile and demonstrate proper error handling

### Breaking Changes
- `LocationData.lookupSource` changed from `String` to `LookupSource` enum
  - Migration: Use `LookupSource.coordinates` and `LookupSource.ipGeolocation` instead of string comparisons
  - `.toString()` output unchanged for compatibility

### Fixed
- Fixed `dart analyze` errors in example
- Fixed GPS permission logic: now correctly checks granted permission after user prompt
- Made all optional API fields properly nullable
- Corrected `lookupSource` values to match API contract: "coordinates" and "ip geolocation"
- Fixed TimeoutException clash with dart:async by importing dart:async

## 1.0.0

- Initial release
- LocationData model with core response fields
