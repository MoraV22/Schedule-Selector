/// # Schedule Selector Package
///
/// A comprehensive Flutter package for creating intelligent academic schedule
/// selectors with advanced filtering, conflict detection, and user preference
/// management.
///
/// ## Features
///
/// - **Smart Schedule Generation**: Automatically generates optimal schedules
///   based on user preferences and constraints
/// - **Interactive Calendar View**: Visual calendar display with time slots
///   and schedule management
/// - **Advanced Filtering**: Filter by time preferences, semester, subjects,
///   and teachers
/// - **Conflict Detection**: Automatic detection and prevention of schedule
///   conflicts
/// - **Favorites Management**: Save and navigate between favorite schedules
/// - **Weighted Selection**: Intelligent subject selection based on user
///   preferences
///
/// ## Quick Start
///
/// ```dart
/// import 'package:flutter/material.dart';
/// import 'package:schedule_selector/schedule_selector.dart';
///
/// // Define your academic data structure
/// const careerScheduleData = [
///   // [semester, subject_name, teacher, day1, start1, end1, day2, start2, end2]
///   [1, "Programming I", "John Doe", 3, "9:00", "11:00", 4, "9:00", "11:00"],
///   [2, "Mathematics", "Jane Smith", 2, "10:00", "12:00", 5, "10:00", "12:00"],
///   // ... more subjects
/// ];
///
/// class MyApp extends StatelessWidget {
///   @override
///   Widget build(BuildContext context) {
///     return MaterialApp(
///       home: FiltersView(careerSchedule: careerScheduleData),
///     );
///   }
/// }
/// ```
///
/// ## Data Structure Format
///
/// Each subject in the career schedule should follow this format:
/// - `[0]`: Semester number (int)
/// - `[1]`: Subject name (String)
/// - `[2]`: Teacher name (String)
/// - `[3]`: First day of week (1=Monday, 6=Saturday)
/// - `[4]`: First day start time (String "HH:mm")
/// - `[5]`: First day end time (String "HH:mm")
/// - `[6]`: Second day of week (optional)
/// - `[7]`: Second day start time (optional)
/// - `[8]`: Second day end time (optional)
///
/// ## Architecture
///
/// The package is organized into several key components:
///
/// ### Views
/// - **FiltersView**: User interface for setting preferences and constraints
/// - **Calendar**: Interactive calendar display for viewing and managing schedules
///
/// ### Procedures
/// - **Parse**: Core singleton class managing schedule generation and state
/// - **Selector**: Algorithm implementations for subject selection
/// - **Weights**: Calculation of subject weights based on user preferences
/// - **Utils**: Utility functions for time handling, conflict detection, etc.
///
/// ## Example Usage
///
/// See the `/example` folder for a complete implementation example.
library schedule_selector;

// Export public views
export 'src/view/calendar.dart';
export 'src/view/filters.dart';
export 'src/procedure/utils.dart';

//weight is call every time a reselections is made

// refactor all utils logic
// refactor calendar view to separate widgets
//refactor filters view to separate widgets
//-- no more than 300 lines per file --
// add a subjects view 
// refactor how data types are handled across the package 
// refactor how all the package is structured to modularize and clean code
//      implement some defined architecture pattern?
// implement metaheuristics selector
// implement unit tests
// improve performance of package
// update documentation
// improve example app
