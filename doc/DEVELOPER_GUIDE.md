# Developer Guide

## Overview

This guide provides comprehensive information for developers working with the Schedule Selector package, including architecture details, development setup, and contribution guidelines.

## Architecture

### High-Level Architecture

The Schedule Selector package follows a modular architecture with clear separation of concerns:

```dart
├── lib/
│   ├── schedule_selector.dart          # Main library export
│   └── src/
│       ├── view/                       # UI Components
│       │   ├── calendar.dart          # Calendar widget
│       │   ├── filters.dart           # Filters interface
│       │   └── components/            # Reusable components
│       └── procedure/                  # Business Logic
│           ├── parse.dart             # Main controller (Singleton)
│           ├── selector.dart          # Selection algorithms
│           ├── weights.dart           # Weight calculations
│           └── utils.dart             # Utility functions
```

### Design Patterns

#### Singleton Pattern

The `Parse` class implements the singleton pattern to maintain consistent state across the application:

```dart
class Parse {
  static final Parse _instance = Parse._internal();
  Parse._internal();
  
  factory Parse() => _instance;
  
  factory Parse.withParameters(...) {
    // Configure singleton with parameters
    return _instance;
  }
}
```

#### State Management

- **Centralized State**: All schedule-related state is managed through the Parse singleton
- **Reactive Updates**: UI components react to state changes through setState calls
- **Immutable Data**: Core data structures are treated as immutable for consistency

#### Algorithm Design

- **Weight-Based Selection**: Subjects are selected using weighted probability algorithms
- **Conflict Resolution**: Multi-layer conflict detection prevents scheduling issues
- **Constraint Satisfaction**: All user preferences are treated as constraints to satisfy

## Development Setup

### Prerequisites

- Flutter 3.24.3 or higher
- Dart 2.17.0 or higher
- IDE with Flutter support (VS Code, Android Studio, or IntelliJ IDEA)

### Installation

```bash
# Clone the repository
git clone https://github.com/TICsTutoriaFI/schedule_selector.git
cd schedule_selector

# Install dependencies
flutter pub get

# Run tests
flutter test

# Run example application
cd example
flutter run
```

### Development Workflow

1. **Create Feature Branch**

   ```bash
   git checkout -b feature/your-feature-name
   ```

2. **Make Changes**
   - Follow the coding standards
   - Add tests for new functionality
   - Update documentation as needed

3. **Test Changes**

   ```bash
   flutter test
   flutter analyze
   flutter format .
   ```

4. **Commit and Push**

   ```bash
   git add .
   git commit -m "feat: add your feature description"
   git push origin feature/your-feature-name
   ```

5. **Create Pull Request**
   - Provide detailed description of changes
   - Include testing information
   - Link any related issues

## Core Components

### Parse Class (Singleton)

The main controller managing all schedule operations:

```dart
class Parse {
  // Core data
  List<List<dynamic>> careerSchedule = [];
  late String startHour;
  late String endHour;
  late int numSelectedSubjects;
  
  // User preferences
  late List<dynamic> subjectsSelected;
  late Map<String, List<String>> teachersSelected;
  late List<bool> preferedDays;
  
  // Key methods
  void setCareerSchedule(List<List<dynamic>> schedule);
  void setPeriod(String period);
  List<List<String?>> getSchedule();
  void refreshSchedule();
}
```

### Weight Calculation System

The weight system prioritizes subjects based on user preferences:

```dart
List<int> calculateWeights(
  List<List<dynamic>> careerSchedule,
  String startHour,
  String endHour,
  List<int> semesters,
  Map<String, List<String>> teachersSelected,
  Map<String, List<String>> teachersDeSelected,
  List<bool> preferedDays,
) {
  // Weight calculation logic
  // - Time overlap: +7 points
  // - Preferred days: +5/-5 points
  // - Teacher preferences: +10/-10 points
}
```

### Conflict Detection Algorithms

Multi-layer conflict detection ensures valid schedules:

```dart
bool checkSubject(
  List<List<dynamic>> classes,
  List<dynamic> candidate,
  List<int> semesters
) {
  // 1. Semester validation
  if (!semesterCheck(semesters, candidate)) return false;
  
  // 2. Duplicate subject check
  // 3. Time overlap detection
  for (var subject in classes) {
    if (sameSubjectCheck(candidate, subject) || 
        overlappingCheck(candidate, subject)) {
      return false;
    }
  }
  return true;
}
```

## Data Structures

### Subject Format

Each subject follows a standardized format:

```dart
[
  semester,    // int: 1-10
  name,        // String: Subject name
  teacher,     // String: Teacher name
  day1,        // int: 1-6 (Monday-Saturday)
  start1,      // String: "HH:mm"
  end1,        // String: "HH:mm"
  day2,        // int: Second day (optional)
  start2,      // String: Second start (optional)  
  end2,        // String: Second end (optional)
]
```

### Schedule Grid

The calendar uses a 2D grid structure:

```dart
List<List<String?>> events = List.generate(
  6,   // Days (Monday-Saturday)
  (_) => List.generate(30, (_) => null) // 30-minute slots (7:00-21:30)
);
```

### Time Calculations

Time handling utilities:

```dart
// Convert time string to grid index
int timeToIndex(String time) {
  var parts = time.split(':');
  int hour = int.parse(parts[0]);
  int minute = int.parse(parts[1]);
  return (hour - 7) * 2 + (minute ~/ 30);
}

// Generate time slots
List<String> generateTimeSlots() {
  return List.generate(30, (i) {
    final hour = 7 + (i ~/ 2);
    final minute = (i % 2 == 0) ? '00' : '30';
    return '$hour:$minute';
  });
}
```

## Testing Strategy

### Test Structure

```dart
test/
├── unit/                    # Unit tests
│   ├── parse_test.dart     # Parse class tests
│   ├── utils_test.dart     # Utility function tests
│   └── weights_test.dart   # Weight calculation tests
├── widget/                  # Widget tests  
│   ├── calendar_test.dart  # Calendar widget tests
│   └── filters_test.dart   # Filters widget tests
└── integration/             # Integration tests
    └── app_test.dart       # End-to-end tests
```

### Test Examples

#### Unit Test Example

```dart
void main() {
  group('Parse', () {
    test('should calculate correct semesters for period', () {
      final parse = Parse();
      parse.setPeriod('2025A');
      expect(parse.semesters, equals([1, 2, 3]));
    });
  });
}
```

#### Widget Test Example

```dart
void main() {
  testWidgets('FiltersView shows dropdown for period selection', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: FiltersView(careerSchedule: testData),
    ));
    
    expect(find.text('Selecciona tu periodo de ingreso'), findsOneWidget);
    await tester.tap(find.text('Selecciona tu periodo de ingreso'));
    await tester.pumpAndSettle();
    expect(find.text('2025A'), findsOneWidget);
  });
}
```

### Code Coverage

Run tests with coverage:

```bash
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
```

Target coverage: 90%+ for critical paths

## Performance Considerations

### Algorithm Optimization

- **Weight Calculations**: O(n) complexity for n subjects
- **Conflict Detection**: O(m²) for m selected subjects  
- **Schedule Generation**: Bounded by maximum attempts (1000)

### Memory Management

- **Singleton Pattern**: Prevents multiple instances of heavy objects
- **Lazy Loading**: Subjects loaded only when needed
- **Efficient Data Structures**: Use appropriate collections for operations

### UI Optimization

- **Widget Rebuilds**: Minimize unnecessary rebuilds with proper state management
- **List Performance**: Use ListView.builder for large data sets
- **Animation Performance**: 60fps target for smooth interactions

## API Design Principles

### Consistency

- Method names follow Flutter conventions
- Parameter ordering is consistent across methods
- Return types are predictable

### Flexibility

- Optional parameters for customization
- Callback system for custom navigation
- Configurable constraints and preferences

### Error Handling

- Graceful degradation when constraints can't be satisfied
- User-friendly error messages
- Comprehensive validation

## Contributing Guidelines

### Code Style

Follow the official Flutter style guide:

- Use `lowerCamelCase` for variables and functions
- Use `UpperCamelCase` for classes and types
- Use meaningful names for variables and functions
- Add comprehensive documentation

### Documentation Standards

- All public APIs must have documentation comments
- Include usage examples for complex functions
- Document parameter types and return values
- Update API documentation for changes

### Testing Requirements

- Unit tests for all business logic
- Widget tests for UI components
- Integration tests for critical user flows
- Maintain 90%+ code coverage

### Pull Request Process

1. Fork the repository
2. Create feature branch from main
3. Implement changes with tests
4. Update documentation
5. Submit pull request with detailed description

## Debugging and Troubleshooting

### Common Issues

#### Schedule Generation Problems

```dart
// Enable debug logging
void main() {
  // Add debug prints to selector algorithms
  print('Selected subjects: $selectedSubjects');
  print('Weights: $weights');
}
```

#### UI Rendering Issues

```dart
// Use Flutter Inspector
flutter run --debug
// Then use the Flutter Inspector in your IDE
```

#### Performance Issues

```dart
// Profile widget rebuilds
flutter run --profile
// Use Flutter DevTools for performance analysis
```

### Debug Tools

- **Flutter Inspector**: Visual debugging of widget tree
- **Dart DevTools**: Performance profiling and debugging
- **Debug Console**: Print statements and logging
- **Hot Reload**: Quick iteration during development

## Future Development

### Planned Features

- Advanced teacher preference algorithms
- Room/location scheduling
- Multi-semester planning
- Export to external calendar systems
- Mobile-responsive improvements

### Architecture Improvements

- State management with Provider/Riverpod
- Improved error handling system
- Caching for better performance
- Offline support

### API Enhancements

- More granular customization options
- Additional export formats
- Webhook support for external systems
- REST API for web integration

This guide provides the foundation for understanding and contributing to the Schedule Selector package. For specific questions or clarifications, please refer to the API documentation or create an issue on GitHub.
