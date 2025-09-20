# Schedule Selector Tutorial

## Table of Contents

1. [Getting Started](#getting-started)
2. [Basic Implementation](#basic-implementation)
3. [Understanding the Data Structure](#understanding-the-data-structure)
4. [Configuring Filters](#configuring-filters)
5. [Working with the Calendar](#working-with-the-calendar)
6. [Advanced Features](#advanced-features)
7. [Troubleshooting](#troubleshooting)

## Getting Started

This tutorial will guide you through implementing the Schedule Selector package in your Flutter application, from basic setup to advanced customization.

### Prerequisites

Before starting, ensure you have:

- Flutter 3.24.3 or higher installed
- Basic knowledge of Flutter and Dart
- A Flutter project set up

### Installation

Add the package to your `pubspec.yaml`:

```yaml
dependencies:
  schedule_selector: ^1.0.0
```

Run:

```bash
flutter pub get
```

Import the package:

```dart
import 'package:schedule_selector/schedule_selector.dart';
```

## Basic Implementation

### Step 1: Prepare Your Data

The Schedule Selector requires academic data in a specific format. Each subject is represented as a list:

```dart
const careerScheduleData = [
  [1, "Programming I", "John Doe", 2, "9:00", "11:00", 4, "9:00", "11:00"],
  [1, "Mathematics I", "Jane Smith", 3, "10:00", "12:00", 5, "10:00", "12:00"],
  [2, "Data Structures", "Bob Johnson", 1, "14:00", "16:00", 3, "14:00", "16:00"],
  // Add more subjects...
];
```

### Step 2: Create the Basic App Structure

```dart
import 'package:flutter/material.dart';
import 'package:schedule_selector/schedule_selector.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Schedule Selector Demo',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: FiltersView(careerSchedule: careerScheduleData),
      routes: {
        '/calendar': (context) => Calendar(),
      },
    );
  }
}
```

### Step 3: Run Your Application

```bash
flutter run
```

You should now see the filters interface where users can set their preferences.

## Understanding the Data Structure

### Subject Format Explained

Each subject entry contains the following information:

```dart
[
  1,              // Semester number (1-10)
  "Programming I", // Subject name
  "John Doe",     // Teacher name
  2,              // First day (1=Monday, 2=Tuesday, ..., 6=Saturday)
  "9:00",         // First day start time
  "11:00",        // First day end time
  4,              // Second day (optional)
  "9:00",         // Second day start time (optional)
  "11:00",        // Second day end time (optional)
]
```

### Data Validation Format

The package automatically validates your data. Make sure:

- Semester numbers are between 1 and 10
- Day numbers are between 1 and 6
- Times are in "HH:mm" format (24-hour)
- All required fields are present

### Example: Creating a Complete Dataset

```dart
const careerScheduleData = [
  // First Semester
  [1, "Introduction to Programming", "Dr. Smith", 1, "8:00", "10:00", 3, "8:00", "10:00"],
  [1, "Calculus I", "Prof. Johnson", 2, "10:00", "12:00", 4, "10:00", "12:00"],
  [1, "Physics I", "Dr. Brown", 5, "14:00", "16:00"],
  [1, "English I", "Prof. Davis", 1, "16:00", "18:00"],
  [1, "Chemistry", "Dr. Wilson", 2, "8:00", "10:00"],
  
  // Second Semester
  [2, "Object-Oriented Programming", "Dr. Smith", 1, "10:00", "12:00", 3, "10:00", "12:00"],
  [2, "Calculus II", "Prof. Johnson", 2, "14:00", "16:00", 4, "14:00", "16:00"],
  [2, "Physics II", "Dr. Brown", 5, "16:00", "18:00"],
  [2, "English II", "Prof. Davis", 1, "18:00", "20:00"],
  [2, "Linear Algebra", "Dr. Garcia", 3, "8:00", "10:00"],
  
  // Add more semesters as needed...
];
```

## Configuring Filters

### Understanding the Filters Interface

The `FiltersView` provides several configuration options:

1. **Entry Period**: When the student started their program
2. **Time Preferences**: Preferred study hours
3. **Subject Count**: How many subjects to take
4. **Subject Selection**: Specific subjects to include

### Step-by-Step Configuration

#### 1. Entry Period Selection

The entry period determines which semesters are available to the student:

```dart
// If a student entered in 2025A (first semester 2025)
// They can take subjects from semesters 1, 2, 3, etc.
```

#### 2. Time Range Selection

Users can set their preferred study hours using the range slider:

```dart
// The system will prioritize subjects that fall within
// the selected time range
```

#### 3. Subject Count

Specify how many subjects to include in the schedule:

```dart
// The algorithm will select exactly this many subjects
// if possible, considering all constraints
```

#### 4. Subject Selection by Semester

Users can manually select specific subjects they want to take:

```dart
// Selected subjects will be prioritized in the schedule
// but must still satisfy conflict constraints
```

### Advanced Filter Customization

For more control, you can directly configure the Parse singleton:

```dart
final parse = Parse.withParameters(
  startHour: "8:00",
  endHour: "18:00", 
  subjectsToTake: 6,
  preSelectedSubjects: [
    [1, "Programming I", "John Doe", 2, "9:00", "11:00"]
  ],
  teachersSelected: {
    "Mathematics": ["Dr. Smith", "Prof. Johnson"]
  },
  teachersDeSelected: {
    "Physics": ["Prof. Brown"]
  },
  preferedDays: [true, true, true, true, true, false], // Prefer Mon-Fri
  preBannedSubjects: [],
  filtersSubmitted: true,
);

parse.setCareerSchedule(careerScheduleData);
```

## Working with the Calendar

### Understanding the Calendar Interface

The `Calendar` widget displays the generated schedule in a weekly grid format:

- **Days**: Monday through Saturday (columns)
- **Time Slots**: 30-minute intervals from 7:00 AM to 9:00 PM (rows)
- **Subject Information**: Each cell shows semester, subject name, and teacher
- **Color Coding**: Different colors for preferred vs. non-preferred time slots

### Navigation and Controls

The calendar provides several interactive controls:

#### Save/Unsave Schedules

```dart
// Users can save schedules they like
// Saved schedules are stored in the favorites list
```

#### Navigate Between Schedules

```dart
// Previous/Next buttons allow browsing saved schedules
// Useful for comparing different options
```

#### Refresh Schedule

```dart
// Generate a new schedule with current filter settings
// Helpful for finding alternative arrangements
```

### Custom Navigation

You can provide custom navigation callbacks:

```dart
Calendar(
  onNavigateCalendar: () {
    // Custom navigation logic
    Navigator.pushNamed(context, '/custom_route');
  },
)
```

### PDF Export

The calendar includes PDF export functionality:

```dart
// Users can download their schedule as a PDF
// Useful for printing or sharing
```

## Advanced Features

### Weighted Selection Algorithm

The package uses intelligent algorithms to select subjects based on preferences:

```dart
// Factors affecting selection:
// - Time overlap with preferred hours: +7 points
// - Preferred days: +5 points, non-preferred: -5 points  
// - Selected teachers: +10 points, avoided: -10 points
// - Semester constraints: subjects must be available
```

### Conflict Detection

Multiple layers of conflict detection ensure valid schedules:

```dart
// The system prevents:
// - Time overlaps between subjects
// - Duplicate subjects (same name, different teacher)
// - Subjects from unavailable semesters
```

### State Management

The Parse singleton maintains application state:

```dart
// Get the current singleton instance
final parse = Parse();

// Access current schedule
final schedule = parse.getSchedule();

// Refresh with new data
parse.setCareerSchedule(newData);
parse.refreshSchedule();
```

### Custom Preferences

Advanced preference configuration:

```dart
final parse = Parse.withParameters(
  // Basic settings
  startHour: "9:00",
  endHour: "17:00",
  subjectsToTake: 5,
  
  // Teacher preferences
  teachersSelected: {
    "Programming": ["Dr. Smith"],
    "Mathematics": ["Prof. Johnson", "Dr. García"]
  },
  teachersDeSelected: {
    "Physics": ["Prof. Brown"]
  },
  
  // Day preferences (Monday=0, Saturday=5)
  preferedDays: [true, true, true, true, false, false],
  
  // Pre-selected subjects
  preSelectedSubjects: [
    [1, "Programming I", "Dr. Smith", 2, "9:00", "11:00"]
  ],
  
  // Banned subjects
  preBannedSubjects: [
    [1, "Chemistry", "Dr. Wilson", 5, "8:00", "10:00"]
  ],
  
  filtersSubmitted: true,
);
```

## Integration Examples

### With Navigation 2.0

```dart
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerDelegate: AppRouterDelegate(),
      routeInformationParser: AppRouteInformationParser(),
    );
  }
}

class AppRouterDelegate extends RouterDelegate<AppRoute> {
  @override
  Widget build(BuildContext context) {
    return Navigator(
      pages: [
        MaterialPage(
          child: FiltersView(
            careerSchedule: careerScheduleData,
            onNavigateCalendar: () {
              // Navigate to calendar using Navigation 2.0
              routeInformation = CalendarRoute();
            },
          ),
        ),
      ],
      onPopPage: (route, result) => route.didPop(result),
    );
  }
}
```

### With State Management (Provider)

```dart
class ScheduleProvider extends ChangeNotifier {
  final Parse _parse = Parse();
  
  void updateSchedule() {
    _parse.refreshSchedule();
    notifyListeners();
  }
  
  List<List<String?>> get currentSchedule => _parse.getSchedule();
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ScheduleProvider(),
      child: MaterialApp(
        home: Consumer<ScheduleProvider>(
          builder: (context, provider, child) {
            return FiltersView(
              careerSchedule: careerScheduleData,
              onNavigateCalendar: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => Calendar()),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
```

### With Custom Themes

```dart
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: FiltersView(careerSchedule: careerScheduleData),
    );
  }
}
```

## Troubleshooting

### Common Issues and Solutions

#### Issue: No schedules generated

**Problem**: The algorithm can't find valid combinations.
**Solution**:

```dart
// Check your constraints:
// 1. Reduce the number of required subjects
// 2. Expand the time range
// 3. Reduce the number of pre-selected subjects
// 4. Check for data format issues
```

#### Issue: Subjects not showing in filters

**Problem**: Subjects not appearing in semester lists.
**Solution**:

```dart
// Verify data format:
// - Semester numbers should be integers 1-10
// - Check entry period calculation
// - Ensure subjects exist for calculated semesters
```

#### Issue: Calendar not updating

**Problem**: Changes not reflected in calendar.
**Solution**:

```dart
// Ensure filters are submitted:
// 1. Complete all required fields in FiltersView
// 2. Press the "Confirmar" button
// 3. Check for validation errors
```

#### Issue: Performance problems with large datasets

**Problem**: App becomes slow with many subjects.
**Solution**:

```dart
// Optimization strategies:
// 1. Limit the dataset size if possible
// 2. Use efficient data structures
// 3. Consider pagination for very large datasets
```

### Debug Mode

Enable debug output to understand algorithm decisions:

```dart
void main() {
  debugPrint('Starting Schedule Selector');
  runApp(MyApp());
}

// In your widgets, add debug information:
@override
Widget build(BuildContext context) {
  debugPrint('Building FiltersView with ${widget.careerSchedule.length} subjects');
  return // ... widget tree
}
```

### Data Validation

Validate your data before using it:

```dart
bool validateSubjectData(List<List<dynamic>> data) {
  for (var subject in data) {
    // Check minimum required fields
    if (subject.length < 6) return false;
    
    // Validate semester
    if (subject[0] < 1 || subject[0] > 10) return false;
    
    // Validate day
    if (subject[3] < 1 || subject[3] > 6) return false;
    
    // Validate time format
    if (!RegExp(r'^\d{1,2}:\d{2}$').hasMatch(subject[4])) return false;
    if (!RegExp(r'^\d{1,2}:\d{2}$').hasMatch(subject[5])) return false;
  }
  return true;
}

// Use validation before creating widgets
if (validateSubjectData(careerScheduleData)) {
  return FiltersView(careerSchedule: careerScheduleData);
} else {
  return ErrorScreen(message: 'Invalid subject data format');
}
```

This tutorial covers the essential aspects of implementing and using the Schedule Selector package. For more advanced usage and API details, refer to the [API Documentation](API.md) and [Developer Guide](DEVELOPER_GUIDE.md).
