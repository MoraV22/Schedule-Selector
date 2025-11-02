import 'package:flutter/material.dart';
import 'package:schedule_selector/src/view/components/filters_component.dart';

class SubjectsView extends StatefulWidget {
  const SubjectsView({
    super.key,
    required this.semesters,
    this.onNavigateCalendar,
    this.onNavigateFilters,
  });
  final VoidCallback? onNavigateCalendar;
  final VoidCallback? onNavigateFilters;
  final List<bool> semesters;
  @override
  _SubjectsViewState createState() => _SubjectsViewState();
}

class _SubjectsViewState extends State<SubjectsView> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Column(
      children: [
        const Text('Semestres'),
        const SizedBox(height: 10),
        ListChips(
            checkList: widget.semesters,
            onChanged: (selected, index) {
              setState(() {
                widget.semesters[index] = selected;
              });
            },
            labels: const [
              "1°",
              "2°",
              "3°",
              "4°",
              "5°",
              "6°",
              "7°",
              "8°",
              "9°",
              "10°"
            ]),
        const SizedBox(height: 10),
      ],
    ));
  }
}
