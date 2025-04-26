# Schedule_Selector Package

The `Schedule_Selector` package provides a customizable and interactive calendar view for scheduling and managing events. It is designed with Flutter and supports low-to-mid level widgets for flexibility and ease of use.

## Features

- Interactive calendar view with customizable time slots and days.
- Save and manage favorite schedules.
- Navigate between saved schedules.
- Refresh events dynamically.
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
