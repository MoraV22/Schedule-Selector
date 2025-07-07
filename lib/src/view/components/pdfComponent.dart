import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

pw.Widget pdfschedule(List<List<dynamic>> finalClasses) {
  // Add header row
  final List<List<dynamic>> tableData = [
    ["Semestre", "Materia", "Maestro", "Horario"],
    ...finalClasses
  ];

  return pw.Table(
    border: pw.TableBorder.all(),
    children: tableData.map((row) {
      return pw.TableRow(
        children: row.map<pw.Widget>((cell) {
          return pw.Padding(
              padding: const pw.EdgeInsets.all(8.0),
              child: pw.Text(
                cell.toString(),
                style: const pw.TextStyle(
                  fontSize: 10,
                  color: PdfColor.fromInt(
                    (0xFF000000), // Black color)
                  ),
                ),
              ));
        }).toList(),
      );
    }).toList(),
  );
}
