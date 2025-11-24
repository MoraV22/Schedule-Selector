# Schedule Selector Package

A comprehensive Flutter package for creating intelligent academic schedule selectors with advanced filtering, conflict detection, and user preference management. Designed specifically for university course scheduling with support for complex constraints and teacher preferences.

[![Version](https://img.shields.io/badge/version-1.0.0-blue.svg)](https://pub.dev/packages/schedule_selector)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)
[![Flutter](https://img.shields.io/badge/flutter-%E2%89%A53.24.3-blue.svg)](https://flutter.dev)

## 📋 Table of Contents

- [Features](#-features)
- [Installation](#-installation)
- [Quick Start](#-quick-start)
- [Core Components](#-core-components)
- [Architecture](#-architecture)
- [Detailed Usage](#-detailed-usage)
- [API Reference](#-api-reference)
- [Examples](#-examples)
- [Best Practices](#-best-practices)
- [Contributing](#-contributing)
- [License](#-license)

## 🌟 Features

### Core Features

- **🎯 Smart Schedule Generation**: Automatically generates optimal schedules based on user preferences and constraints using weighted random selection algorithms
- **📅 Interactive Calendar View**: Visual weekly calendar display with time slots from 7:00 AM to 9:00 PM
- **🔍 Advanced Filtering**: Multi-criteria filtering including:
  - Time range preferences (customizable start/end hours)
  - Day of week preferences (Monday through Saturday)
  - Semester-based subject filtering
  - Subject inclusion/exclusion lists
  - Teacher preferences (preferred and non-preferred)
  - Maximum subject count limits
- **⚡ Conflict Detection**: Automatic detection and prevention of schedule conflicts
- **📌 Fixed Classes**: Pin specific subjects to preserve them during schedule regeneration
- **🎨 Smart Cell Merging**: Multi-hour subjects display as unified blocks in the calendar
- **📊 Weighted Selection**: Intelligent subject prioritization based on:
  - Time preferences alignment
  - Teacher preferences
  - Day preferences
  - Subject priority
- **📱 Responsive Design**: Adapts to different screen sizes and orientations
- **📄 PDF Export**: Generate and download schedules as PDF documents
- **🔄 Real-time Updates**: Instant schedule regeneration with updated preferences
- **🎓 Career Management**: Support for multiple academic programs with dynamic data loading

### Advanced Features

- **Singleton Pattern**: Centralized state management through the Parse class
- **Period-based Semester Calculation**: Automatic determination of eligible semesters based on entry period
- **Teacher Preference System**: Dual preference system (include/exclude) per subject
- **Selection Mode**: Visual interface for marking subjects as fixed
- **Gradient Styling**: Professional UI with gradients, shadows, and modern design
- **Form Validation**: Comprehensive validation with user-friendly error messages

## 📦 Installation

Add this package to your `pubspec.yaml` file:

```yaml
dependencies:
  schedule_selector: ^1.0.0
```

Then run:

```bash
flutter pub get
```

Import the package:

```dart
import 'package:schedule_selector/schedule_selector.dart';
```

## 🚀 Quick Start

### Basic Implementation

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
      title: 'Schedule Selector Demo',
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (context) => const FiltersView(),
        '/calendar': (context) => const Calendar(),
      },
    );
  }
}
```

### With Navigation Callbacks

```dart
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Widget _currentView = const FiltersView();

  void _navigateToCalendar() {
    setState(() {
      _currentView = Calendar(
        onNavigateFilters: _navigateToFilters,
      );
    });
  }

  void _navigateToFilters() {
    setState(() {
      _currentView = FiltersView(
        onNavigateCalendar: _navigateToCalendar,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: _currentView,
      ),
    );
  }
}
```

## 🏗️ Core Components

### 1. FiltersView

The main configuration interface for setting schedule preferences.

```dart
FiltersView(
  onNavigateCalendar: () {
    // Navigate to calendar view
  },
  onNavigateTutorInterface: () {
    // Navigate back to previous view
  },
)
```

**Features:**
- Career selection
- Entry period configuration
- Time range slider (7:00 AM - 9:00 PM)
- Day preference chips
- Subject count dropdown
- Semester selection
- Subject inclusion/exclusion
- Teacher preference management
- Form validation

### 2. Calendar

Interactive weekly calendar displaying generated schedules.

```dart
Calendar(
  onNavigateFilters: () {
    // Navigate back to filters
  },
)
```

**Features:**
- Weekly grid view (Monday-Saturday)
- 30-minute time slot intervals
- Multi-hour cell merging
- Selection mode for fixed classes
- Schedule refresh functionality
- PDF export
- Color-coded time preferences
- Visual conflict indicators

### 3. Parse (Singleton)

Core schedule generation and state management class.

```dart
// Get singleton instance
final parse = Parse();

// Initialize with parameters
final parse = Parse.withParameters(
  "8:00",                    // startHour
  "18:00",                   // endHour
  6,                         // numSelectedSubjects
  [],                        // preSelectedSubjects
  {},                        // teachersSelected
  {},                        // teachersDeSelected
  [true, true, true, true, true, false], // preferedDays
  [],                        // preBannedSubjects
  true,                      // filtersSubmitted
);
```

## 🔧 Architecture

### Data Flow

```
User Input (FiltersView)
    ↓
Parse Singleton (State Management)
    ↓
Weight Calculation (preference scoring)
    ↓
Weighted Random Selection (subject selection)
    ↓
Schedule Grid Generation (time slot allocation)
    ↓
Calendar Display (visual representation)
```

### Key Classes

1. **Parse**: Central state manager and schedule generator
2. **FiltersView**: User preference collection interface
3. **Calendar**: Schedule visualization and interaction
4. **Utils**: Helper functions for time conversion, semester calculation
5. **Weights**: Preference scoring algorithms
6. **Selector**: Subject selection logic

## 📖 Detailed Usage

### Setting Up Career Data

```dart
// Career schedule data format
List<List<dynamic>> careerSchedule = [
  [semester, subjectName, teacherName, day1, startTime1, endTime1, day2, startTime2, endTime2],
  [1, "Calculus I", "Dr. Smith", 1, "8:00", "10:00", 3, "8:00", "10:00"],
  [1, "Physics I", "Prof. Jones", 2, "10:00", "12:00", 4, "10:00", "12:00"],
  // ... more subjects
];

// Initialize Parse with data
final parse = Parse();
parse.setCareerSchedule(careerSchedule);
```

### Configuring Period and Semesters

```dart
// Set entry period
parse.setPeriod("2024-1"); // Odd semesters: 1, 3, 5, 7, 9

// Get calculated semesters
List<int> availableSemesters = parse.semesters;
print(availableSemesters); // [1, 3, 5, 7, 9]
```

### Managing Subject Preferences

```dart
// Pre-select specific subjects
List<dynamic> selectedSubjects = [
  [1, "Calculus I"],
  [1, "Physics I"],
];

// Ban specific subjects
List<dynamic> bannedSubjects = [
  [3, "Statistics"],
];

// Set teacher preferences
Map<String, List<String>> preferredTeachers = {
  "Calculus I": ["Dr. Smith"],
  "Physics I": ["Prof. Jones", "Dr. Williams"],
};

Map<String, List<String>> excludedTeachers = {
  "Chemistry": ["Prof. Brown"],
};
```

### Generating Schedules

```dart
// Apply all filters
parse.withParameters(
  "8:00",                    // Start at 8 AM
  "18:00",                   // End at 6 PM
  6,                         // Take 6 subjects
  selectedSubjects,
  preferredTeachers,
  excludedTeachers,
  [true, true, true, true, true, false], // Mon-Fri preferred
  bannedSubjects,
  true,                      // Filters submitted
);

// Generate schedule
parse.setCells();

// Get results
List<List<dynamic>> generatedClasses = parse.getClasses();
List<List<String?>> scheduleGrid = parse.getCells();
```

### Working with Fixed Classes

```dart
// Set fixed classes that won't change on refresh
List<List<dynamic>> fixedClasses = [
  [1, "Calculus I", "Dr. Smith", 1, "8:00", "10:00"],
];

parse.setFixedClasses(fixedClasses);
parse.setCells(); // Regenerate with fixed classes preserved
```

### Exporting to PDF

```dart
// From Calendar widget
void _exportSchedule() async {
  // Internal method handles PDF generation and download
  await _downloadSchedule();
}
```

## 📚 API Reference

### Parse Class

#### Properties

| Property | Type | Description |
|----------|------|-------------|
| `careerSchedule` | `List<List<dynamic>>` | Master schedule data |
| `startHour` | `String` | Earliest time slot (default: "7:00") |
| `endHour` | `String` | Latest time slot (default: "21:00") |
| `numSelectedSubjects` | `int` | Maximum subjects (default: 6) |
| `period` | `String?` | Entry period (e.g., "2024-1") |
| `semesters` | `List<int>` | Available semesters |
| `preferedDays` | `List<bool>` | Day preferences [Mon-Sat] |
| `classes` | `List<List<dynamic>>` | Generated schedule |
| `fixedClasses` | `List<List<dynamic>>` | Fixed classes |

#### Methods

| Method | Parameters | Returns | Description |
|--------|-----------|---------|-------------|
| `Parse()` | - | `Parse` | Get singleton instance |
| `Parse.withParameters()` | Multiple | `Parse` | Initialize with filters |
| `setCareerSchedule()` | `List<List<dynamic>>` | `void` | Set schedule data |
| `setPeriod()` | `String` | `void` | Set entry period |
| `setFixedClasses()` | `List<List<dynamic>>` | `void` | Set fixed classes |
| `setCells()` | - | `void` | Generate schedule |
| `getCells()` | - | `List<List<String?>>` | Get schedule grid |
| `getClasses()` | - | `List<List<dynamic>>` | Get class list |
| `getSubjectsXSemesters()` | - | `List<List<dynamic>>` | Get subjects by semester |
| `getTeachersXSubject()` | `String, List` | `List<String>` | Get teachers for subject |

### FiltersView Widget

#### Properties

| Property | Type | Description |
|----------|------|-------------|
| `onNavigateCalendar` | `VoidCallback?` | Calendar navigation callback |
| `onNavigateTutorInterface` | `VoidCallback?` | Back navigation callback |

### Calendar Widget

#### Properties

| Property | Type | Description |
|----------|------|-------------|
| `onNavigateFilters` | `VoidCallback?` | Filters navigation callback |

## 💡 Examples

### Example 1: Basic Setup

```dart
void main() {
  // Initialize Parse singleton
  final parse = Parse();
  
  // Load career data
  parse.setCareerSchedule(myCareerData);
  
  // Set period
  parse.setPeriod("2024-1");
  
  // Configure preferences
  parse.withParameters(
    "8:00", "18:00", 5,
    [], {}, {}, 
    [true, true, true, true, true, false],
    [], true,
  );
  
  // Generate schedule
  parse.setCells();
  
  runApp(MyApp());
}
```

### Example 2: With Teacher Preferences

```dart
Map<String, List<String>> preferred = {
  "Calculus I": ["Dr. Smith", "Prof. Johnson"],
  "Physics I": ["Dr. Williams"],
};

Map<String, List<String>> excluded = {
  "Chemistry": ["Prof. Brown"],
};

final parse = Parse.withParameters(
  "9:00", "17:00", 6,
  [], preferred, excluded,
  [true, true, true, true, true, false],
  [], true,
);
```

### Example 3: Custom Navigation

```dart
class ScheduleApp extends StatefulWidget {
  @override
  _ScheduleAppState createState() => _ScheduleAppState();
}

class _ScheduleAppState extends State<ScheduleApp> {
  int _currentIndex = 0;
  
  final List<Widget> _views = [
    FiltersView(
      onNavigateCalendar: () => setState(() => _currentIndex = 1),
    ),
    Calendar(
      onNavigateFilters: () => setState(() => _currentIndex = 0),
    ),
  ];
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _views[_currentIndex],
    );
  }
}
```

## ✅ Best Practices

### 1. Data Management

```dart
// ✅ Good: Initialize Parse once
final parse = Parse();
parse.setCareerSchedule(data);

// ❌ Bad: Reinitializing repeatedly
Parse().setCareerSchedule(data);
Parse().setCareerSchedule(data);
```

### 2. Filter Validation

```dart
// ✅ Good: Validate before generating
if (selectedPeriod != null && semesters.isNotEmpty) {
  parse.setCells();
}

// ❌ Bad: Generating without validation
parse.setCells(); // May fail if period not set
```

### 3. State Management

```dart
// ✅ Good: Use callbacks for navigation
FiltersView(
  onNavigateCalendar: _goToCalendar,
)

// ❌ Bad: Hardcoded navigation
Navigator.pushNamed(context, '/calendar');
```

### 4. Performance

```dart
// ✅ Good: Cache teacher lookups
findTeachers(subjectName); // Checks cache first

// ❌ Bad: Repeated lookups
getTeachersXSubject(subjectName, fullSchedule); // Every time
```

### 5. Error Handling

```dart
// ✅ Good: Handle async errors
try {
  await loadCareerSchedule(careerId);
} catch (e) {
  showErrorMessage(context, e.toString());
}

// ❌ Bad: No error handling
await loadCareerSchedule(careerId); // Unhandled exceptions
```

## 🤝 Contributing

Contributions are welcome! If you encounter any issues or have feature requests, please file them in the [issue tracker](https://github.com/TICsTutoriaFI/schedule_selector/issues).

### Development Setup

1. Fork the repository
2. Clone your fork: `git clone https://github.com/YOUR_USERNAME/schedule_selector.git`
3. Create a branch: `git checkout -b feature/my-feature`
4. Make your changes
5. Run tests: `flutter test`
6. Commit: `git commit -am 'Add new feature'`
7. Push: `git push origin feature/my-feature`
8. Submit a pull request

### Coding Standards

- Follow [Effective Dart](https://dart.dev/guides/language/effective-dart) guidelines
- Add documentation comments for public APIs
- Include tests for new features
- Update README for significant changes

## 📄 License

This package is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.

- **Documentation**: [GitHub Wiki](https://github.com/TICsTutoriaFI/schedule_selector/wiki)
- **Issues**: [GitHub Issues](https://github.com/TICsTutoriaFI/schedule_selector/issues)
- **Discussions**: [GitHub Discussions](https://github.com/TICsTutoriaFI/schedule_selector/discussions)
