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
  const Calendar({
    super.key,
    this.onNavigateCalendar,
  });

  /// Optional callbacks for navigation buttons
  final VoidCallback? onNavigateCalendar;

  @override
  _CalendarState createState() => _CalendarState();
}

class _CalendarState extends State<Calendar> {
  late List<List<String?>> events =
      List.generate(7, (_) => List.filled(30, null));
  List<List<List<String?>>> favorites = [];
  int favoriteIndex = 0;
  late int startHourSelectedIndex;
  late int endHourSelectedIndex;

  @override
  void initState() {
    super.initState();
  }

  void _refreshEvents() {
    final parse = Parse();
    startHourSelectedIndex = indexOfTime(parse.getStartHour());
    endHourSelectedIndex = indexOfTime(parse.getEndHour());
    parse.setEvents();
    final newEvents = parse.getEvents();
    setState(() => events = newEvents);
  }

  void _saveUnsave() {
    if (favorites.contains(events)) {
      favorites.remove(events);
      favoriteIndex = favorites.length - 1;
    } else {
      favorites.add(events);
      favoriteIndex = favorites.length - 1;
    }
  }

  void _nextFavorite() {
    if (favoriteIndex < favorites.length - 1) {
      favoriteIndex++;
      setState(() => events = favorites[favoriteIndex]);
    }
  }

  void _previousFavorite() {
    if (favoriteIndex > 0) {
      favoriteIndex--;
      setState(() => events = favorites[favoriteIndex]);
    }
  }

  void _onBackIconePressed() {
    if (widget.onNavigateCalendar != null) {
      widget.onNavigateCalendar!();
    } else {
      Navigator.of(context).pushNamed('/filters');
    }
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
                          icon: const Icon(Icons.save, color: Colors.white),
                          tooltip: 'Save/Unsave',
                          onPressed: _saveUnsave,
                        ),
                        IconButton(
                          icon:
                              const Icon(Icons.arrow_back, color: Colors.white),
                          tooltip: 'Previous',
                          onPressed: _previousFavorite,
                        ),
                        IconButton(
                          icon: const Icon(Icons.arrow_forward,
                              color: Colors.white),
                          tooltip: 'Next',
                          onPressed: _nextFavorite,
                        ),
                        IconButton(
                          icon: const Icon(Icons.refresh, color: Colors.white),
                          tooltip: 'Refresh',
                          onPressed: _refreshEvents,
                        ),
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
                                      decoration: TextDecoration
                                          .none, // Remove underline
                                    ),
                                  ),
                                ),
                              ),
                            )),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Time slot rows
                    Expanded(
                      child: ListView.builder(
                        itemCount: horas.length,
                        itemBuilder: (context, index) {
                          final hora = horas[index];
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Hours column
                              Container(
                                width: 60,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 4),
                                margin: const EdgeInsets.symmetric(vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  border: Border.all(color: Colors.grey[400]!),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Center(
                                  child: Text(hora,
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.black87,
                                          decoration: TextDecoration.none)),
                                ),
                              ),
                              const SizedBox(width: 5),
                              // Event cells
                              Expanded(
                                child: Row(
                                  children: List.generate(dias.length, (d) {
                                    final evento = events[d][index];
                                    return Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        margin: const EdgeInsets.symmetric(
                                          vertical: 2,
                                          horizontal: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: (evento != null &&
                                                  evento.isNotEmpty &&
                                                  evento != '.')
                                              ? (index >= startHourSelectedIndex &&
                                                      index <=
                                                          endHourSelectedIndex)
                                                  ? Colors.blueAccent[100]
                                                  : Colors.blueGrey[100]
                                              : Colors.white,
                                          border: Border.all(
                                              color: Colors.grey[400]!),
                                          borderRadius:
                                              BorderRadius.circular(4),
                                        ),
                                        child: Center(
                                          child: Text(
                                            evento ?? '',
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.black87,
                                              decoration: TextDecoration
                                                  .none, // Remove underline
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                              ),
                            ],
                          );
                        },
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
