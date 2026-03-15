# RoamviA - Tech Stack Document

## 1. Application Framework
- **Primary SDK**: Flutter (^3.11.1)
- **Language**: Dart (3.1.0+)
- **Build Targets**: Web (WASM enabled), iOS, Android

## 2. Core Dependencies
A comprehensive review of packages managed via `pubspec.yaml`:

### 2.1 Routing & State Management
- `go_router` (^17.1.0): Declarative routing system powering URI-based navigation patterns (e.g., handling `/emergency?autoStart=true` deep link parameters).
- `provider` (^6.1.5+1): Predictable state management handling cross-widget data mutations (Future/Ongoing implementation).
- `visibility_detector` (^0.4.0+2): Identifying when widgets enter/exit the viewport.

### 2.2 Device Hardware & Sensors
- `sensors_plus` (^7.0.0): Harnessing internal accelerometer hardware to process User Accelerometer Events (detecting 3 rapid shakes >2.7g).
- `vibration` (^3.1.8): Triggering device haptics (custom `pattern: [0, 200, 100, 200, 100, 500]`) on SOS activation.
- `battery_plus` (^7.0.0): Capturing device power state for emergency dispatch payloads.
- `device_info_plus` (^12.3.0): Compiling OS variables for hardware context.
- `geolocator` (^14.0.2): Accessing absolute coordinate mappings. Requires `AndroidManifest.xml` and `Info.plist` fine and background location permission keys.

### 2.3 System Integrations
- `url_launcher` (^6.3.2): Escaping the app sandbox to trigger native OS dialers (`tel:100`, `tel:108`).
- `connectivity_plus` (^7.0.0): Ascertaining active cellular/WiFi state to conditionally toggle offline SMS gateways vs HTTPS web socket communication.

### 2.4 UI & Theming
- `google_fonts` (^8.0.2): Loading typography dynamically (`Playfair Display`).
- `cached_network_image` (^3.4.1): Aggressive image caching for optimized rendering of network-loaded destination imagery.
- `cupertino_icons` (^1.0.8): Apple-styled iconography.

## 3. Architecture Structure
- `lib/main.dart` - Entrypoint and GoRouter definition.
- `lib/config/` - Theming rules (`AppTheme`) and static content (`SiteContent`).
- `lib/pages/` - Top-level screen layouts (`DashboardPage`, `EmergencyPage`, `AuthPage`).
- `lib/services/` - Standalone singleton logic models (`SafetyService`).
- `lib/widgets/` - Reusable interface components (`SOSButton`, `Glassmorphism`, Navbar/Footer).
- `assets/images/` - Local media directories currently housing the primary application logo `app_logo.png`.

## 4. Compilation Environment
- **Web compilation flag**: `flutter build web --wasm` (Wasm dry runs succeeded without tree-shaking failures).
- **Android Compilation**: Migrated legacy environments to updated declarative structures utilizing `build.gradle.kts`. Compiled successfully via `flutter build apk` targeting Android API 36 (AArch64).
