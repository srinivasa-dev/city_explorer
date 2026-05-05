# City Explorer 🏙️

A comprehensive Flutter sample application designed as a reference project and test bed for AI-powered migration frameworks (specifically Flutter to iOS).

## Overview

**City Explorer** is a multi-screen application that fetches public data, manages state predictably using BLoC, enforces MVVM architecture, and utilizes local device capabilities. It acts as a benchmark to ensure that all core Flutter mechanisms (UI, state, networking, permissions, platform channels) can be successfully parsed and migrated by an AI framework.

## Features & Coverage

This app exercises the following Flutter capabilities:

- **State Management**: Full integration of `flutter_bloc` using both Bloc (for complex events) and Cubit (for simple state like themes and converters).
- **Clean Architecture (MVVM)**: Feature-first folder structure separating `view`, `bloc`, `model`, and `repository`.
- **Keyless Open Source APIs**:
  - `JSONPlaceholder` for Users, Posts, and Comments.
  - `Open-Meteo` for Geocoding and Weather forecasts.
- **Theming & Assets**:
  - Dynamic Dark and Light modes persisted via `shared_preferences`.
  - Locally bundled fonts (`Outfit` and `Inter`) instead of runtime fetches.
  - Custom local asset images and icons.
- **Device Permissions & Native Features**:
  - Camera & Photo Library (`image_picker`, `permission_handler`)
  - GPS Location (`geolocator`)
  - File System Storage (`path_provider`)
- **Business Logic Patterns**:
  - **Simple**: Form validation, UI filtering, mathematical unit conversions.
  - **Complex**: API pagination (infinite scroll), optimistic UI updates, local caching strategies, and complex JSON mapping (WMO weather codes).
- **Platform Channels**:
  - `MethodChannel` (`com.example.city_explorer/hardware`) to fetch battery level and toggle device flashlight on Android and iOS.
  - `EventChannel` (`com.example.city_explorer/battery_state`) to stream live battery charging state from native to Flutter.

## Project Structure

```text
lib/
├── core/
│   ├── constants/    # URLs, keys, localization-ready strings
│   ├── network/      # ApiClient HTTP wrapper
│   ├── router/       # Named routes definitions
│   ├── theme/        # Light/Dark Color tokens and Material 3 theme data
│   └── utils/        # Formatters, converters, form validators
├── features/
│   ├── converter/    # Unit conversion logic (Cubit)
│   ├── home/         # Dashboard with animations
│   ├── permissions/  # Native device capabilities (Cubit)
│   ├── posts/        # API posts feed with pagination and optimistic create
│   ├── settings/     # Theme toggling and platform channels
│   ├── users/        # API user directory with search filtering
│   └── weather/      # Location-based open weather data
├── app.dart          # Root widget and bottom navigation shell
└── main.dart         # Entry point
```

## Getting Started

1. **Ensure Flutter is installed** (version `3.x` or higher recommended).
2. **Clone/Download** this repository.
3. **Install Dependencies**:
   ```bash
   flutter pub get
   ```
4. **Run the App**:
   ```bash
   flutter run
   ```

## iOS Specific Configuration

If you are building for iOS or migrating the iOS components, note the following configurations:
- `ios/Runner/Info.plist` contains usage descriptions for:
  - `NSCameraUsageDescription`
  - `NSPhotoLibraryUsageDescription`
  - `NSLocationWhenInUseUsageDescription`
  - `NSLocationAlwaysAndWhenInUseUsageDescription`
  - `NSMicrophoneUsageDescription`
- `ios/Runner/AppDelegate.swift` contains a custom method channel `com.example.city_explorer/device` for device hardware information.

---
*Built for AI Migration Framework Validation*
