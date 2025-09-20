# Schedule Selector Package

A comprehensive Flutter package for creating intelligent academic schedule selectors with advanced filtering, conflict detection, and user preference management.

[![Version](https://img.shields.io/badge/version-1.0.0-blue.svg)](https://pub.dev/packages/schedule_selector)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)
[![Flutter](https://img.shields.io/badge/flutter-%E2%89%A53.24.3-blue.svg)](https://flutter.dev)

## 🌟 Features

### Core Features

- **Smart Schedule Generation**: Automatically generates optimal schedules based on user preferences and constraints
- **Interactive Calendar View**: Visual calendar display with time slots and schedule management
- **Advanced Filtering**: Filter by time preferences, semester, subjects, and teachers
- **Conflict Detection**: Automatic detection and prevention of schedule conflicts
- **Favorites Management**: Save and navigate between favorite schedules
- **Weighted Selection**: Intelligent subject selection based on user preferences
- Easy integration with navigation and callbacks.

## Getting Started

To use this package, add it as a dependency in your `pubspec.yaml` file:

```yaml
dependencies:
  schedule_selector: ^1.0.0
```

Then, import the package in your Dart file:

```dart
import 'package:schedule_selector/schedule_selector.dart';
```

## Usage

Here is a basic example of how to use the `Calendario` widget:

```dart
import 'package:flutter/material.dart';
import 'package:schedule_selector/schedule_selector.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const SimplePage(),
      routes: {
        "/filters": (context) =>const FiltersView(careerSchedule: careerScheduleData),
        "/calendario": (context) => const Calendario(),
      },
    );
  }
}

class SimplePage extends StatelessWidget {
  const SimplePage({super.key});
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: FiltersView(careerSchedule: careerScheduleData),
    );
  }
}
```

## Example

For a complete example, check the `/example` folder in the repository.

## Contributing

Contributions are welcome! If you encounter any issues or have feature requests, please file them in the [issue tracker](https://github.com/TICsTutoriaFI/schedule_selector/issues).

To contribute:

1. Fork the repository.
2. Create a new branch for your feature or bugfix.
3. Commit your changes and push them to your fork.
4. Submit a pull request.

## License

This package is licensed under the MIT License. See the `LICENSE` file for details.

## Additional Information

For more details, visit the [official documentation](https://github.com/TICsTutoriaFI/schedule_selector). If you have any questions, feel free to reach out to the maintainers.
