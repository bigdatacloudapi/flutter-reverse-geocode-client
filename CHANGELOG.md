## 1.1.0 - 2026-12-09 (Unreleased)

### Added
- Implemented `GeoLocation.detect()` method that was documented but not present in 1.0.x
- Added `geolocator` dependency for real GPS location access
- Added `LookupSource` enum for type-safe lookup source
- Added optional fields to `LocationData`: `plusCode`, `localityInfo`, `fips`, `csdCode`, `localityLanguageRequested`
- Added `FairUseViolationException` for HTTP 402 errors (fair-use violations)
- Added `ReverseGeocodeException` for API errors with detailed error messages
- Added comprehensive unit tests with fixtures
- Added CI workflow for lint, analyse, and test on push/PR
- Added release workflow for pub.dev automated publishing

### Changed
- Updated `LocationData.lookupSource` from `String` to `LookupSource` enum
- Improved error handling: 400 errors now parse API error descriptions
- Fresh GPS fix requested with `maximumAge: 0` equivalent
- Updated README with correct API fields, Australian English, and accurate fair-use policy wording
- Updated example to compile and demonstrate proper error handling

### Fixed
- Fixed `dart analyze` errors in example
- Made all optional API fields properly nullable
- Corrected `lookupSource` values to match API contract: "coordinates" and "ip geolocation"

## 1.0.0

- Initial release
- LocationData model with core response fields
