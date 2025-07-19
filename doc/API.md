# Schedule Selector API Documentation

## Overview

The Schedule Selector package provides a comprehensive solution for creating intelligent academic schedule selectors with advanced filtering, conflict detection, and user preference management.

## Core Components

### Views

#### FiltersView

The primary interface for setting up schedule preferences and constraints.

```dart
FiltersView({
  required List<List<dynamic>> careerSchedule,
  VoidCallback? onNavigateCalendar,
})
```

**Parameters:**

- `careerSchedule`: List of subjects with their schedule information
- `onNavigateCalendar`: Optional callback for navigation to calendar view

**Features:**

- Period selection (entry semester/year)
- Time preferences with range slider
- Subject count specification
- Individual subject selection by semester
- Form validation and error handling

#### Calendar

Interactive calendar widget for displaying and managing academic schedules.

```dart
Calendar({
  VoidCallback? onNavigateCalendar,
})
```

**Parameters:**

- `onNavigateCalendar`: Optional callback for navigation back to filters

**Features:**

- Visual weekly schedule display (Monday-Saturday)
- 30-minute time slots from 7:00 AM to 9:00 PM
- Favorites system for saving multiple schedules
- Schedule navigation and refresh capabilities
- PDF export functionality

### Core Classes

#### Parse (Singleton)

Central controller managing schedule generation and application state.

```dart
// Get singleton instance
final parse = Parse();

// Initialize with parameters
final parse = Parse.withParameters(
  String startHour,
  String endHour, 
  int subjectsToTake,
  List<dynamic> preSelectedSubjects,
  Map<String, List<String>> teachersSelected,
  Map<String, List<String>> teachersDeSelected,
  List<bool> preferedDays,
  List<dynamic> preBannedSubjects,
  bool filtersSubmitted,
);
```

**Key Methods:**

- `setCareerSchedule(List<List<dynamic>> schedule)`: Initialize master schedule data
- `setPeriod(String period)`: Set entry period and calculate available semesters
- `setFilters()`: Apply user preferences and constraints
- `getSchedule()`: Generate and return optimized schedule
- `refreshSchedule()`: Regenerate schedule with current settings

## Data Structures

### Subject Format

Each subject in the career schedule follows this format:

```dart
[
  semester,        // int: Semester number (1-10)
  subject_name,    // String: Name of the subject
  teacher,         // String: Teacher name
  day1,            // int: First day of week (1=Monday, 6=Saturday)  
  start1,          // String: First day start time ("HH:mm")
  end1,            // String: First day end time ("HH:mm")
  day2,            // int: Second day of week (optional)
  start2,          // String: Second day start time (optional)
  end2,            // String: Second day end time (optional)
]
```

**Example:**

```dart
[1, "Programming I", "John Doe", 3, "9:00", "11:00", 4, "9:00", "11:00"]
```

### Period Format

Entry periods use the format: `YYYY[A|B]`

- `A`: First semester (January-June)
- `B`: Second semester (August-December)

**Examples:**

- `"2025A"`: First semester 2025
- `"2024B"`: Second semester 2024

## Utility Functions

### Time Management

#### `timeOverlap(DateTime start1, DateTime end1, DateTime start2, DateTime end2)`

Checks if two time intervals overlap.

#### `fromDoubleToStringTime(double time)`

Converts decimal time (9.5) to string format ("9:30").

#### `timeToIndex(String time)`

Converts time string to calendar index (7:00 AM = 0).

#### `indexOfTime(String time)`

Gets index position for a given time in schedule grid.

### Schedule Validation

#### `sameSubjectCheck(List<dynamic> subject1, List<dynamic> subject2)`

Checks if two subjects are the same course.

#### `overlappingCheck(List subject1, List subject2)`

Detects schedule conflicts between subjects.

#### `semesterCheck(List<int> semesters, List subject)`

Validates if subject belongs to allowed semesters.

#### `checkSubject(List<List<dynamic>> classes, List<dynamic> candidate, List<int> semesters)`

Comprehensive validation for subject selection including overlaps, duplicates, and semester constraints.

### Selection Algorithms

#### `randomWeightedSelection(List<int> weights)`

Selects subject index based on weighted probabilities.

#### `maxWeightSubject(List<int> weights, List<List<dynamic>> careerSchedule, String name)`

Finds highest-weighted instance of a specific subject.

### Semester Calculations

#### `semesterRange(String period)`

Calculates available semesters based on entry period.

## Weight System

The package uses an intelligent weight system to prioritize subjects:

- **Time Overlap**: +7 points for preferred time ranges
- **Preferred Days**: +5 points for preferred days, -5 for others
- **Teacher Preferences**: +10 for selected teachers, -10 for avoided
- **Semester Filtering**: Only allowed semesters receive weights

## Error Handling

The package includes comprehensive error handling:

- Form validation with user-friendly messages
- Conflict detection with visual feedback
- Graceful degradation when optimal schedules aren't possible
- Warning messages for selection issues

## Best Practices

### Data Preparation

1. Ensure all subjects follow the exact data format
2. Use consistent time formatting (HH:mm)
3. Validate day numbers (1-6 for Monday-Saturday)
4. Include all required fields for each subject

### Performance

1. The singleton pattern ensures efficient state management
2. Weight calculations are optimized for large subject catalogs
3. Conflict detection uses efficient algorithms
4. Calendar rendering is optimized for smooth interaction

### Integration

1. Use the provided callback system for navigation
2. Handle state changes through the Parse singleton
3. Implement proper error handling for edge cases
4. Test with realistic data sets

## Migration Guide

### From version 0.x to 1.0

1. Update import statements to use the new package structure
2. Replace old widget names with new documented names
3. Update data format to match current specifications
4. Implement proper error handling as documented

## Examples

See the `/example` folder for complete implementation examples demonstrating:

- Basic setup and configuration
- Advanced filtering options
- Custom navigation integration
- Error handling best practices
