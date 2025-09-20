import 'package:schedule_selector/src/procedure/parse.dart';
import 'package:schedule_selector/src/procedure/utils.dart';
import 'package:flutter/material.dart';
import 'dart:html' as html;
import 'package:pdf/widgets.dart' as pw;
import 'dart:typed_data';
import 'package:schedule_selector/src/view/components/pdf_component.dart';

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
///
/// ## Usage
///
/// ```dart
/// Calendar(
///   onNavigateCalendar: () {
///     // Handle navigation back to filters
///   },
/// )
/// ```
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
class Calendar extends StatefulWidget {
  const Calendar({super.key, this.onNavigateCalendar});

  /// Optional callback for navigation back to filters view
  final VoidCallback? onNavigateCalendar;

  @override
  _CalendarState createState() => _CalendarState();
}

class _CalendarState extends State<Calendar> {
  late List<List<String?>> cells =
      List.generate(7, (_) => List.filled(30, null));
  List<List<List<String?>>> favorites = [];
  int favoriteIndex = 0;
  Parse parse = Parse();
  bool? filtersSubmitted = false;
  late int startHourIndex = 0;
  late int endHourIndex = 0;
  late Map<String, int> colorLabels;
  late List<bool> preferedDays;

  @override
  void initState() {
    super.initState();
    filtersSubmitted = parse.getFiltersSubmitted();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkFilters();
    });
    _refreshCells();
  }

  void _refreshCells() {
    final parse = Parse();
    startHourIndex = indexOfTime(parse.getStartHour());
    endHourIndex = indexOfTime(parse.getEndHour());
    preferedDays = parse.getPreferedDays();
    final newCells = parse.getCells();
    colorLabels = getColorLabels(newCells);
    setState(() => cells = newCells);
    parse.setCells();
  }

  void _onBackIconePressed() {
    if (widget.onNavigateCalendar != null) {
      widget.onNavigateCalendar!();
    } else {
      Navigator.of(context).pushNamed('/filters');
    }
  }

  void _checkFilters() {
    if (!filtersSubmitted!) {
      // If filters are not submitted, navigate to filters page
      if (widget.onNavigateCalendar != null) {
        widget.onNavigateCalendar!();
      } else {
        Navigator.of(context).pushNamed('/filters');
      }
    }
  }

  void _downloadSchedule() async {
    final classes = parse.getClasses();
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

  /// Builds overlay widgets for merged subject cells that span multiple time slots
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
          // Check if this is the start of a subject block
          bool isStartOfBlock =
              isStartOfSubjectBlock(dayIndex, hourIndex, cell, cells);

          if (isStartOfBlock) {
            // Calculate the height of this subject block
            int blockHeight =
                calculateSubjectBlockHeight(dayIndex, hourIndex, cell, cells);

            // Mark all cells in this block as processed
            for (int i = 0; i < blockHeight; i++) {
              processedCells.add('$dayIndex-${hourIndex + i}-$cell');
            }

            // Calculate position
            final double leftPosition = hoursWidth +
                (dayIndex *
                    (MediaQuery.of(context).size.width - hoursWidth - 40) /
                    dias.length);
            final double topPosition = hourIndex * rowHeight;
            final double width =
                (MediaQuery.of(context).size.width - hoursWidth - 40) /
                    dias.length;
            final double height =
                blockHeight * rowHeight - 4; // Subtract margin

            overlays.add(
              Positioned(
                left: leftPosition + 2, // Add margin
                top: topPosition + 2,
                width: width - 4, // Subtract margins
                height: height,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: (hourIndex >= startHourIndex &&
                            hourIndex <= endHourIndex &&
                            preferedDays[dayIndex])
                        ? Color(getColor(colorLabels[cell]!))
                        : const Color.fromARGB(208, 91, 94, 95),
                    border: Border.all(color: Colors.grey[600]!, width: 1.5),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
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
                                .withOpacity(0.8)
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
              ),
            );
          } else if (!isPartOfPreviousBlock(dayIndex, hourIndex, cell, cells)) {
            // Single time slot subject - add as overlay too for consistency
            processedCells.add(cellKey);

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
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: (hourIndex >= startHourIndex &&
                            hourIndex <= endHourIndex &&
                            preferedDays[dayIndex])
                        ? Color(getColor(colorLabels[cell]!))
                        : const Color.fromARGB(208, 91, 94, 95),
                    border: Border.all(color: Colors.grey[500]!, width: 1),
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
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
                        IconButton(
                          icon: const Icon(Icons.refresh, color: Colors.white),
                          tooltip: 'Refresh',
                          onPressed: _refreshCells,
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.download,
                            color: Colors.white,
                          ),
                          tooltip: "Download",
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
}
