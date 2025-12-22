import 'package:schedule_selector/src/procedure/parse.dart';
import 'package:schedule_selector/src/procedure/utils.dart';
import 'package:flutter/material.dart';
import 'dart:html' as html;
import 'package:pdf/widgets.dart' as pw;
import 'dart:typed_data';
import 'package:schedule_selector/src/components/pdf_Component.dart';

/// Interactive calendar widget for displaying and managing academic schedules.
///
/// The `Calendar` widget provides a visual representation of weekly schedules
/// with advanced features for schedule management and navigation.
///
/// ## Features
///
/// - **Visual Schedule Display**: Shows subjects in a weekly calendar grid
/// - **Smart Cell Merging**: Multi-hour subjects appear as single, larger cells
/// - **Time Slot Management**: Displays schedules from 7:00 AM to 9:00 PM
/// - **Schedule Navigation**: Browse between saved favorite schedules
/// - **Real-time Refresh**: Regenerate schedules with updated preferences
/// - **Conflict Highlighting**: Visual indicators for preferred time ranges
/// - **Professional Styling**: Gradient backgrounds, shadows, and modern design
/// - **PDF Export**: Generate PDF documents of schedules
/// - **Selection Mode**: Long-press or toggle to select subjects as fixed classes
///
/// ## Schedule Display
///
/// - **Days**: Monday through Saturday (columns)
/// - **Time Slots**: 30-minute intervals from 7:00 AM to 9:00 PM
/// - **Subject Info**: Each cell shows semester, subject name, and teacher
/// - **Color Coding**: Highlights preferred time ranges vs. other slots
/// - **Merged Cells**: Subjects spanning multiple hours display as unified blocks
/// - **Visual Hierarchy**: Different styling for single vs. multi-hour subjects
///
/// ## Interactive Controls
///
/// - **Refresh**: Generate new schedule with current filter settings
/// - **Back**: Return to filter configuration view
/// - **Export PDF**: Download schedule as PDF document
/// - **Selection Mode**: Toggle to select/deselect subjects as fixed classes
/// - **Long Press**: Quick access to selection mode on any subject cell
///
/// ## Selection Mode
///
/// When selection mode is active:
/// - Selected subjects are marked with a check icon
/// - Selected subjects become "fixed" and won't change on refresh
/// - Tap cells to toggle selection
/// - Exit selection mode to clear all fixed selections
class Calendar extends StatefulWidget {
  const Calendar({super.key, this.onNavigateFilters});

  /// Optional callback for navigation back to filters view.
  final VoidCallback? onNavigateFilters;

  @override
  _CalendarState createState() => _CalendarState();
}

/// State management for the Calendar widget.
///
/// Handles schedule rendering, user interactions, selection mode,
/// and communication with the Parse singleton for schedule generation.
class _CalendarState extends State<Calendar> {
  /// 2D grid representing the schedule.
  ///
  /// - Rows: Days of the week (0-5 for Monday-Saturday)
  /// - Columns: Time slots (30 half-hour slots from 7:00 AM to 9:00 PM)
  /// - Values: Subject text or null for empty slots
  late List<List<String?>> cells =
      List.generate(7, (_) => List.filled(30, null));

  /// Singleton instance for schedule generation and management.
  Parse parse = Parse();

  /// Flag indicating whether user filters have been submitted.
  bool? filtersSubmitted = false;

  /// Index of the start hour in the time slot array.
  late int startHourIndex = 0;

  /// Index of the end hour in the time slot array.
  late int endHourIndex = 0;

  /// Map of subject text to color index for visual differentiation.
  late Map<String, int> colorLabels;

  /// List of generated classes in the current schedule.
  List<List<dynamic>> classes = [];

  /// Boolean array indicating preferred days [Mon, Tue, Wed, Thu, Fri, Sat].
  late List<bool> preferedDays;

  /// Flag indicating whether selection mode is active.
  bool selectionMode = false;

  /// List of classes marked as fixed (won't change on refresh).
  final List<List<dynamic>> fixedClasses = [];

  /// Extracts the subject name from a cell's text content.
  ///
  /// The cell text format is typically:
  /// ```
  /// Subject Name
  /// Teacher Name
  /// ```
  ///
  /// Parameters:
  /// - [cellText]: The full text content of a schedule cell
  ///
  /// Returns the subject name (first non-empty line, or last line as fallback).
  String _extractSubjectName(String cellText) {
    final lines =
        cellText.split('\n').where((l) => l.trim().isNotEmpty).toList();
    // Prefer the 2nd line if present, else fallback to the last non-empty line
    return (lines.length >= 2 ? lines[0] : lines.last).trim();
  }

  /// Toggles selection mode on/off.
  ///
  /// When entering selection mode, users can select subjects to mark as fixed.
  /// When exiting selection mode, all fixed selections are cleared.
  ///
  /// This method triggers a UI rebuild to show/hide selection indicators.
  void _toggleSelectionMode() {
    setState(() {
      selectionMode = !selectionMode;
      if (!selectionMode) fixedClasses.clear();
    });
  }

  /// Checks if a given cell is marked as a fixed class.
  ///
  /// Parameters:
  /// - [cell]: The cell text to check
  ///
  /// Returns `true` if the subject is in the fixed classes list, `false` otherwise.
  bool _containsWithKey(String cell) {
    final String subjectName = _extractSubjectName(cell);
    return fixedClasses.any(
      (cls) => cls.length > 1 && (cls[1] as String).trim() == subjectName,
    );
  }

  /// Toggles a subject block between fixed and unfixed state.
  ///
  /// When a subject is toggled to fixed, it will be preserved during
  /// schedule refresh operations. When toggled off, it can be replaced.
  ///
  /// Parameters:
  /// - [cellText]: The text content of the cell to toggle
  ///
  /// Searches for the corresponding class in the schedule and adds/removes
  /// it from the fixed classes list.
  void _toggleBlock(String cellText) {
    setState(() {
      final String subjectName = _extractSubjectName(cellText).trim();
      int idx = -1;

      for (var i = 0; i < classes.length; i++) {
        final classItem = classes[i];
        if (classItem.length > 1 &&
            (classItem[1] as String).trim() == subjectName) {
          idx = i;
          break;
        }
      }

      if (idx == -1) {
        debugPrint('Subject not found in classes: "$subjectName"');
        return;
      }

      final classToFix = classes[idx];
      if (!fixedClasses.remove(classToFix)) {
        fixedClasses.add(classToFix);
      }
    });
  }

  @override
  void initState() {
    super.initState();
    filtersSubmitted = parse.getFiltersSubmitted();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkFilters();
    });
    _refreshCells();
  }

  /// Refreshes the schedule cells and regenerates the schedule.
  ///
  /// This method:
  /// 1. Gets the Parse singleton instance
  /// 2. Passes a copy of fixed classes to avoid mutation
  /// 3. Triggers schedule regeneration via `setCells()`
  /// 4. Updates all schedule-related state variables
  /// 5. Rebuilds the UI with the new schedule
  ///
  /// Called when:
  /// - User presses the refresh button
  /// - Initial schedule load
  /// - After filter changes
  void _refreshCells() {
    parse = Parse(); // singleton instance

    // Pass a COPY to avoid aliasing/mutation from Parse
    parse.setFixedClasses(List<List<dynamic>>.from(fixedClasses));

    // Recompute schedule first
    parse.setCells();

    // Now read everything derived from the recomputation
    startHourIndex = indexOfTime(parse.getStartHour());
    endHourIndex = indexOfTime(parse.getEndHour());

    final newCells = parse.getCells();
    colorLabels = getColorLabels(newCells);
    classes = parse.getClasses();

    setState(() {
      cells = newCells;
      preferedDays = parse.getPreferedDays();
    });
  }

  /// Handles the back button press event.
  ///
  /// Navigates back to the filters view using either:
  /// - The provided `onNavigateFilters` callback, or
  /// - The default navigation to '/filters' route
  void _onBackIconePressed() {
    if (widget.onNavigateFilters != null) {
      widget.onNavigateFilters!();
    } else {
      Navigator.of(context).pushNamed('/filters');
    }
  }

  /// Validates that filters have been submitted before showing the calendar.
  ///
  /// If filters haven't been submitted, automatically navigates to the
  /// filters page. This prevents users from seeing an empty or invalid schedule.
  ///
  /// Called during widget initialization.
  void _checkFilters() {
    if (!filtersSubmitted!) {
      // If filters are not submitted, navigate to filters page
      if (widget.onNavigateFilters != null) {
        widget.onNavigateFilters!();
      } else {
        Navigator.of(context).pushNamed('/filters');
      }
    }
  }

  /// Generates and downloads the schedule as a PDF document.
  ///
  /// This method:
  /// 1. Normalizes the class data structure
  /// 2. Creates a PDF document with the schedule
  /// 3. Converts the PDF to bytes
  /// 4. Triggers a browser download with filename "horario.pdf"
  ///
  /// Uses the browser's download API to save the file locally.
  void _downloadSchedule() async {
    var finalClasses = normalizeClasses(classes);

    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) => pw.Center(
          child: pdfschedule(finalClasses),
        ),
      ),
    );

    // Get the PDF bytes
    Uint8List bytes = await pdf.save();
    // Create a blob and download it
    final blob = html.Blob([bytes], 'application/pdf');
    final url = html.Url.createObjectUrlFromBlob(blob);
    html.AnchorElement(href: url)
      ..setAttribute('download', 'horario.pdf')
      ..click();
    html.Url.revokeObjectUrl(url);
  }

  /// Builds overlay widgets for merged subject cells that span multiple time slots.
  ///
  /// This method creates positioned widgets that overlay the base grid to display
  /// subjects spanning multiple hours as unified blocks. It handles:
  /// - Detection of multi-hour subject blocks
  /// - Single time slot subjects
  /// - Visual styling (colors, borders, shadows)
  /// - Selection mode indicators
  /// - Tap and long-press gesture handling
  ///
  /// Parameters:
  /// - [dias]: List of day names for column calculation
  /// - [horas]: List of time slot strings for row calculation
  ///
  /// Returns a list of positioned widgets to overlay on the schedule grid.
  ///
  /// ## Cell Types
  ///
  /// 1. **Multi-hour blocks**: Subjects spanning multiple time slots
  ///    - Larger containers with gradient backgrounds
  ///    - Centered text with better readability
  ///    - Shadow effects for depth
  ///
  /// 2. **Single-hour cells**: Subjects in one time slot
  ///    - Compact containers
  ///    - Ellipsized text for overflow
  ///    - Simpler styling
  ///
  /// ## Color Coding
  ///
  /// - **Preferred slots**: Uses subject-specific colors from colorLabels
  /// - **Non-preferred slots**: Gray color (#5B5E5F)
  /// - **Selected subjects**: Purple border (#7A038F, 3px width)
  ///
  /// ## Gestures
  ///
  /// - **Tap**: Toggle selection (when in selection mode)
  /// - **Long Press**: Enter selection mode and toggle the tapped subject
  List<Widget> _buildMergedSubjectOverlays(
      List<String> dias, List<String> horas) {
    List<Widget> overlays = [];
    const double rowHeight = 36.0;
    const double hoursWidth = 65.0; // 60 + 5 for spacing

    // Track which cells have been processed to avoid duplicates
    Set<String> processedCells = {};

    for (int dayIndex = 0; dayIndex < dias.length; dayIndex++) {
      for (int hourIndex = 0; hourIndex < horas.length; hourIndex++) {
        final cell = cells[dayIndex][hourIndex];
        final cellKey = '$dayIndex-$hourIndex-$cell';

        if (cell != null &&
            cell.isNotEmpty &&
            !processedCells.contains(cellKey)) {
          bool isStartOfBlock =
              isStartOfSubjectBlock(dayIndex, hourIndex, cell, cells);

          if (isStartOfBlock) {
            int blockHeight =
                calculateSubjectBlockHeight(dayIndex, hourIndex, cell, cells);

            for (int i = 0; i < blockHeight; i++) {
              processedCells.add('$dayIndex-${hourIndex + i}-$cell');
            }

            final bool isSelected = _containsWithKey(cell);

            final double leftPosition = hoursWidth +
                (dayIndex *
                    (MediaQuery.of(context).size.width - hoursWidth - 40) /
                    dias.length);
            final double topPosition = hourIndex * rowHeight;
            final double width =
                (MediaQuery.of(context).size.width - hoursWidth - 40) /
                    dias.length;
            final double height = blockHeight * rowHeight - 4;

            overlays.add(
              Positioned(
                left: leftPosition + 2,
                top: topPosition + 2,
                width: width - 4,
                height: height,
                child: GestureDetector(
                  onTap: () {
                    if (selectionMode) _toggleBlock(cell);
                  },
                  onLongPress: () {
                    // Allow quick selection even if not in selection mode
                    if (!selectionMode) _toggleSelectionMode();
                    _toggleBlock(cell);
                  },
                  child: Stack(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          //
                          //
                          //Constrain to check if this cell alings with the preferences of the user
                          //If so, it will be painted with the color assigned to the subject
                          //Otherwise, it will be painted with a gray color
                          //
                          //
                          color: (hourIndex >= startHourIndex &&
                                  hourIndex <= endHourIndex &&
                                  preferedDays[dayIndex])
                              ? Color(getColor(colorLabels[cell]!))
                              : const Color.fromARGB(208, 91, 94, 95),
                          border: Border.all(
                            color: isSelected
                                ? const Color.fromARGB(255, 122, 3, 143)
                                : Colors.grey[600]!,
                            width: isSelected ? 3 : 1.5,
                          ),
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(38),
                              spreadRadius: 1,
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              (hourIndex >= startHourIndex &&
                                      hourIndex <= endHourIndex &&
                                      preferedDays[dayIndex])
                                  ? Color(getColor(colorLabels[cell]!))
                                  : const Color.fromARGB(208, 91, 94, 95),
                              (hourIndex >= startHourIndex &&
                                      hourIndex <= endHourIndex &&
                                      preferedDays[dayIndex])
                                  ? Color(getColor(colorLabels[cell]!))
                                      .withAlpha(204)
                                  : const Color.fromARGB(180, 70, 73, 74),
                            ],
                          ),
                        ),
                        child: Center(
                          child: Text(
                            cell,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.none,
                              height: 1.3,
                              shadows: [
                                Shadow(
                                  offset: Offset(0, 1),
                                  blurRadius: 2,
                                  color: Colors.black26,
                                ),
                              ],
                            ),
                            maxLines: null,
                            overflow: TextOverflow.visible,
                          ),
                        ),
                      ),
                      if (selectionMode)
                        Positioned(
                          right: 6,
                          top: 4,
                          child: Icon(
                            isSelected
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          } else if (!isPartOfPreviousBlock(dayIndex, hourIndex, cell, cells)) {
            // Single time slot subject
            processedCells.add(cellKey);

            final bool isSelected = _containsWithKey(cell);

            final double leftPosition = hoursWidth +
                (dayIndex *
                    (MediaQuery.of(context).size.width - hoursWidth - 40) /
                    dias.length);
            final double topPosition = hourIndex * rowHeight;
            final double width =
                (MediaQuery.of(context).size.width - hoursWidth - 40) /
                    dias.length;

            overlays.add(
              Positioned(
                left: leftPosition + 2,
                top: topPosition + 2,
                width: width - 4,
                height: rowHeight - 4,
                child: GestureDetector(
                  onTap: () {
                    if (selectionMode) _toggleBlock(cell);
                  },
                  onLongPress: () {
                    if (!selectionMode) _toggleSelectionMode();
                    _toggleBlock(cell);
                  },
                  child: Stack(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: (hourIndex >= startHourIndex &&
                                  hourIndex <= endHourIndex &&
                                  preferedDays[dayIndex])
                              ? Color(getColor(colorLabels[cell]!))
                              : const Color.fromARGB(208, 91, 94, 95),
                          border: Border.all(
                            color: isSelected
                                ? const Color.fromARGB(255, 122, 3, 143)
                                : Colors.grey[500]!,
                            width: isSelected ? 2 : 1,
                          ),
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(26),
                              spreadRadius: 0.5,
                              blurRadius: 2,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            cell,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                              decoration: TextDecoration.none,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      if (selectionMode)
                        Positioned(
                          right: 6,
                          top: 4,
                          child: Icon(
                            isSelected
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          }
        }
      }
    }

    return overlays;
  }

  @override
  Widget build(BuildContext context) {
    final List<String> dias = [
      'Lunes',
      'Martes',
      'Miércoles',
      'Jueves',
      'Viernes',
      'Sábado'
    ];
    final List<String> horas = List.generate(30, (i) {
      final hour = 7 + (i ~/ 2);
      final minute = (i % 2 == 0) ? '00' : '30';
      return '$hour:$minute';
    });

    return SafeArea(
      child: Container(
        color: Colors.grey[200],
        child: Column(
          children: [
            // Custom AppBar substitute
            Container(
              height: kToolbarHeight,
              color: Colors.blueAccent,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Stack(
                children: [
                  const Align(
                    alignment: Alignment.center,
                    child: Text(
                      'Calendario',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.none, // Remove underline
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: _onBackIconePressed,
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Toggle selection mode
                        IconButton(
                          icon: Icon(
                            selectionMode
                                ? Icons.check_box
                                : Icons.check_box_outline_blank,
                            color: Colors.white,
                          ),
                          tooltip: selectionMode
                              ? 'Salir de selección'
                              : 'Seleccionar materias',
                          onPressed: _toggleSelectionMode,
                        ),
                        IconButton(
                          icon: const Icon(Icons.refresh, color: Colors.white),
                          tooltip: 'Refrescar horario',
                          onPressed: _refreshCells,
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.download,
                            color: Colors.white,
                          ),
                          tooltip: "Descargar horario en PDF",
                          onPressed: _downloadSchedule,
                        )
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Main body
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    // Header row for days
                    Row(
                      children: [
                        const SizedBox(width: 60),
                        ...dias.map((dia) => Expanded(
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 2),
                                decoration: BoxDecoration(
                                  color: Colors.blue[100],
                                  border: Border.all(color: Colors.blueAccent),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Center(
                                  child: Text(
                                    dia,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: Colors.blueAccent,
                                      decoration: TextDecoration.none,
                                    ),
                                  ),
                                ),
                              ),
                            )),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Make only the time slot rows scrollable
                    Expanded(
                      child: SingleChildScrollView(
                        child: SizedBox(
                          height: horas.length * 36, // 36 is the row height
                          child: Stack(
                            children: [
                              // Base grid with time slots
                              Column(
                                children:
                                    List.generate(horas.length, (indexHour) {
                                  final hora = horas[indexHour];
                                  return SizedBox(
                                    height: 36,
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // Hours column
                                        Container(
                                          width: 60,
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 4),
                                          margin: const EdgeInsets.symmetric(
                                              vertical: 2),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            border: Border.all(
                                                color: Colors.grey[400]!),
                                            borderRadius:
                                                BorderRadius.circular(4),
                                          ),
                                          child: Center(
                                            child: Text(
                                              hora,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Colors.black87,
                                                decoration: TextDecoration.none,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 5),
                                        // Empty space for event cells (will be overlaid)
                                        Expanded(
                                          child: Row(
                                            children:
                                                List.generate(dias.length, (d) {
                                              return Expanded(
                                                child: Container(
                                                  margin: const EdgeInsets
                                                      .symmetric(
                                                    vertical: 2,
                                                    horizontal: 2,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: Colors.grey[50],
                                                    border: Border.all(
                                                        color:
                                                            Colors.grey[300]!,
                                                        width: 0.5),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            4),
                                                  ),
                                                ),
                                              );
                                            }),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                              ),
                              // Overlay with merged subject cells
                              ..._buildMergedSubjectOverlays(dias, horas),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Calculates how many consecutive time slots a subject occupies
  int calculateSubjectBlockHeight(
      int dayIndex, int startHour, String subject, List<List<String?>> cells) {
    int height = 1;
    int currentHour = startHour + 1;

    while (currentHour < cells[dayIndex].length &&
        cells[dayIndex][currentHour] == subject) {
      height++;
      currentHour++;
    }

    return height;
  }

  /// Checks if the current cell is part of a subject block that started in a previous hour
  bool isPartOfPreviousBlock(
      int dayIndex, int hourIndex, String cell, List<List<String?>> cells) {
    if (hourIndex == 0) return false;
    return cells[dayIndex][hourIndex - 1] == cell;
  }

  /// Checks if the current cell is the start of a subject block (spanning multiple time slots)
  bool isStartOfSubjectBlock(
      int dayIndex, int hourIndex, String cell, List<List<String?>> cells) {
    // Check if previous hour has the same subject
    if (hourIndex > 0 && cells[dayIndex][hourIndex - 1] == cell) {
      return false; // This is a continuation, not the start
    }

    // Check if next hour has the same subject (making this the start of a block)
    if (hourIndex < cells[dayIndex].length - 1 &&
        cells[dayIndex][hourIndex + 1] == cell) {
      return true; // This is the start of a multi-hour block
    }

    return false; // This is a single-hour subject
  }

  // Froms a group selected of classes, use its data to make a understandable format
  // for the final pdf display
  List<List<dynamic>> normalizeClasses(List<List<dynamic>> classes) {
    String classesHours = "";
    List<List<dynamic>> normalizedClasses = [];
    Map<int, String> days = {
      1: "Lunes",
      2: "Martes",
      3: "Miercoles",
      4: "Jueves",
      5: "Viernes",
      6: "Sabado"
    };

    for (var classItem in classes) {
      List<dynamic> classNormalized = [];
      classNormalized.add(classItem[0]); // Semester
      classNormalized.add(classItem[1]); // Subject
      classNormalized.add(classItem[2]); // Teacher

      for (int i = 3; i < classItem.length; i += 3) {
        if (i + 2 < classItem.length) {
          String day = days[classItem[i]] ?? "Unknown";
          String start = classItem[i + 1];
          String end = classItem[i + 2];
          classesHours += "$day de $start a $end \n";
        }
      }
      classNormalized.add(classesHours);
      classesHours = "";
      normalizedClasses.add(classNormalized);
    }
    return normalizedClasses;
  }

  // Set colors according to the index of the subject
// As the max number of colors is 12, there are only aviable 12 colors
  int getColor(int n) {
    const colors = [
      0xFFFF0000, // Red
      0xFF0000FF, // Blue
      0xFF00FF00, // Green
      0xFFFFA500, // Orange
      0xFF800080, // Purple
      0xFFFFFF00, // Yellow
      0xFF00FFFF, // Cyan
      0xFFFF69B4, // Pink
      0xFF008080, // Teal
      0xFF4B0082, // Indigo
      0xFFFFFFFF, // White
      0xFFFFC107, // Amber
    ];

    return colors[n - 1];
  }

  /// Assigns unique integer labels to each distinct color in the schedule cells.
  /// This to set colors to subjects in the schedule
  Map<String, int> getColorLabels(List<List<String?>> cells) {
    Map<String, int> colorLabels = {};
    int label = 1;
    for (var row in cells) {
      for (var cell in row) {
        if (cell != null) {
          if (!colorLabels.containsKey(cell)) {
            colorLabels[cell] = label; // Assign a new label
            label++;
          }
        }
      }
    }
    return colorLabels;
  }
}
