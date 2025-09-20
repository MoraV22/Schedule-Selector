import 'package:flutter/material.dart';
import 'package:schedule_selector/src/procedure/utils.dart';

class PeriodDropdown extends StatelessWidget {
  final String? selectedPeriod;
  final ValueChanged<String?> onChanged;

  const PeriodDropdown({
    super.key,
    required this.selectedPeriod,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        labelText: 'Selecciona tu periodo de ingreso',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      ),
      initialValue: selectedPeriod,
      items: List.generate(30, (index) {
        int year = 2025 - ((index) ~/ 2);
        String semester = (index % 2 == 0) ? "B" : "A";
        return DropdownMenuItem(
          value: "$year$semester", // Ensure this is a String
          child: Text("$year$semester"),
        );
      }),
      onChanged: onChanged,
    );
  }
}

class HoursSlideBar extends StatelessWidget {
  final BuildContext context;
  final ValueChanged<RangeValues> onChange;
  final RangeValues selectedHourRange;
  final Function(double) formatTime;
  const HoursSlideBar({
    super.key,
    required this.context,
    required this.onChange,
    required this.selectedHourRange,
    required this.formatTime,
  });

  @override
  Widget build(BuildContext context) {
    return StatefulBuilder(builder: (context, setState) {
      return SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: Colors.blueAccent,
            inactiveTrackColor: Colors.blueAccent.shade100,
            thumbColor: Colors.blueAccent,
            overlayColor: Colors.blueAccent.withAlpha(32),
            valueIndicatorColor: Colors.blueAccent,
          ),
          child: RangeSlider(
            values: selectedHourRange,
            min: 7,
            max: 21,
            divisions: 28,
            labels: RangeLabels(
              formatTime(selectedHourRange.start),
              formatTime(selectedHourRange.end),
            ),
            onChanged: (RangeValues values) {
              onChange(values);
            },
          ));
    });
  }
}

class DaysChip extends StatelessWidget {
  final List<bool> preferedDays;
  final void Function(bool selected, int index) onChanged;
  const DaysChip({
    super.key,
    required this.preferedDays,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
            child: SingleChildScrollView(
          child: Wrap(
            spacing: 8.0,
            runSpacing: 8.0,
            children: List.generate(6, (index) {
              String day = [
                'Lunes',
                'Martes',
                'Miércoles',
                'Jueves',
                'Viernes',
                'Sábado'
              ][index];
              return ChoiceChip(
                  label: Text(day),
                  selected: preferedDays[index],
                  onSelected: (selected) {
                    onChanged(selected, index);
                  });
            }),
          ),
        ))
      ],
    );
  }
}

class SubjectsQuantityDropdown extends StatelessWidget {
  final int numSelectedSubjects;
  final List<dynamic> subjectsSelected;
  final void Function(String?) onChanged;
  const SubjectsQuantityDropdown({
    super.key,
    required this.numSelectedSubjects,
    required this.subjectsSelected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(
          labelText: 'Selecciona cuántas materias quieres tomar',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        ),
        initialValue: numSelectedSubjects.toString(),
        items: ["3", "4", "5", "6", "7", "8", "9", "10", "11", "12"]
            .map(
              (subjects) => DropdownMenuItem(
                value: subjects,
                child: Text(subjects),
              ),
            )
            .toList(),
        onChanged: (value) {
          if (int.parse(value!) < subjectsSelected.length) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Has seleccionado más materias de las que quieres tomar',
                ),
                behavior: SnackBarBehavior.floating,
                backgroundColor: Colors.redAccent,
                margin: EdgeInsets.all(16),
              ),
            );
          } else {
            onChanged(value);
          }
        },
        validator: (value) =>
            value == null ? 'Por favor, ingresa un número de materias' : null,
        dropdownColor: Colors.white,
      ),
    );
  }
}

class ConfirmButtom extends StatelessWidget {
  final void Function() onPressed;
  const ConfirmButtom({
    super.key,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blueAccent,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        onPressed: onPressed,
        icon: const Icon(Icons.check, color: Colors.black),
        label: const Text(
          'Confirmar',
          style: TextStyle(color: Colors.black),
        ),
      ),
    );
  }
}

class TeachersSelection extends StatelessWidget {
  final Map<String, List<String>> teachers;
  final String subjectName;
  final Map<String, List<String>> teachersSelected;
  final Map<String, List<String>> teachersDeSelected;
  final void Function(bool?, String) onChangedPreference;
  final BuildContext context;
  final void Function(bool?, String) onChangedUnpreference;
  const TeachersSelection(
      {super.key,
      required this.teachers,
      required this.subjectName,
      required this.teachersSelected,
      required this.teachersDeSelected,
      required this.onChangedPreference,
      required this.context,
      required this.onChangedUnpreference});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 0,
      runSpacing: 0,
      children: List.generate(teachers[subjectName]!.length, (idx) {
        final teacher = teachers[subjectName]![idx];
        return SizedBox(
          width: MediaQuery.of(context).size.width,
          child: Row(
            children: [
              Expanded(
                  child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Colors.blueAccent.withOpacity(0.10),
                        ),
                      ),
                      margin: const EdgeInsets.symmetric(
                          vertical: 2, horizontal: 2),
                      child: CheckboxListTile(
                          title: Text(teacher),
                          value:
                              teachersSelected[subjectName]!.contains(teacher),
                          activeColor: Colors.blueAccent,
                          onChanged: (bool? checked) {
                            onChangedPreference(checked, teacher);
                          },
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 8),
                          dense: true,
                          controlAffinity: ListTileControlAffinity.leading,
                          subtitle: const Text('Preferente',
                              style: TextStyle(fontSize: 12)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          )))),
              Expanded(
                  child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Colors.blueAccent.withOpacity(0.10),
                        ),
                      ),
                      margin: const EdgeInsets.symmetric(
                          vertical: 2, horizontal: 2),
                      child: CheckboxListTile(
                          title: Text(teacher),
                          value: teachersDeSelected[subjectName]!
                              .contains(teacher),
                          activeColor: Colors.blueAccent,
                          onChanged: (bool? checked) {
                            onChangedUnpreference(checked, teacher);
                          },
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 8),
                          dense: true,
                          controlAffinity: ListTileControlAffinity.leading,
                          subtitle: const Text('No preferente',
                              style: TextStyle(fontSize: 12)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ))))
            ],
          ),
        );
      }),
    );
  }
}

class SubjectSelection extends StatelessWidget {
  final List<dynamic> subjectsSelected;
  final List<dynamic> subjectsBanned;
  final dynamic subject;
  final String subjectName;
  final Map<String, List<String>> teachersSelected;
  final Map<String, List<String>> teachersDeSelected;
  final void Function(bool?) onInclude;
  final void Function(bool?) onNoInclude;
  const SubjectSelection({
    super.key,
    required this.subjectsSelected,
    required this.subjectsBanned,
    required this.subject,
    required this.subjectName,
    required this.teachersSelected,
    required this.teachersDeSelected,
    required this.onInclude,
    required this.onNoInclude,
  });

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(
          child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Colors.blueAccent.withOpacity(0.10),
                ),
              ),
              margin: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
              child: CheckboxListTile(
                title: const Text("Incluir"),
                value: findListfromLIST(subjectsSelected, subject),
                activeColor: Colors.blueAccent,
                onChanged: (bool? checked) {
                  onInclude(checked);
                },
                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ))),
      Expanded(
          child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Colors.blueAccent.withOpacity(0.10),
                ),
              ),
              margin: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
              child: CheckboxListTile(
                  title: const Text("No incluir"),
                  value: findListfromLIST(subjectsBanned, subject),
                  activeColor: Colors.blueAccent,
                  onChanged: (bool? checked) {
                    onNoInclude(checked);
                  },
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ))))
    ]);
  }
}
