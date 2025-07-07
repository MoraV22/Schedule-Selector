import 'package:schedule_selector/src/procedure/parse.dart';
import 'package:schedule_selector/src/procedure/utils.dart';
import 'package:flutter/material.dart';
import 'dart:html' as html;
import 'package:pdf/widgets.dart' as pw;
import 'dart:typed_data';
import 'package:schedule_selector/src/view/components/pdfComponent.dart';

/// A refactored Calendario view using only low-to-mid level widgets

class Calendar extends StatefulWidget {
  Calendar({super.key, this.onNavigateCalendar});

  /// Optional callbacks for navigation buttons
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
    final anchor = html.AnchorElement(href: url)
      ..setAttribute('download', 'horario.pdf')
      ..click();
    html.Url.revokeObjectUrl(url);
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
                                    final cell = cells[d][index];
                                    return Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        margin: const EdgeInsets.symmetric(
                                          vertical: 2,
                                          horizontal: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: (cell != null)
                                              ? (index >= startHourIndex &&
                                                      index <= endHourIndex)
                                                  ? Color(getColor(
                                                      colorLabels[cell]!))
                                                  : const Color.fromARGB(
                                                      208, 91, 94, 95)
                                              : Colors.white,
                                          border: Border.all(
                                              color: Colors.grey[400]!),
                                          borderRadius:
                                              BorderRadius.circular(4),
                                        ),
                                        child: Center(
                                          child: Text(
                                            cell ?? '',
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
