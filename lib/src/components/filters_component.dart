import 'package:flutter/material.dart';
import 'package:schedule_selector/src/procedure/utils.dart';

/// Custom UI Components for Filters View
/// -------------------------------------------------------
/// Here are some custom widgets used in the FiltersView
/// As a result of modularizing the code, these components
/// were moved to this separate file for better organization.
/// Each component is designed to be used within the FiltersView
/// and encapsulates specific UI functionality.
/// Soon to be refactored into more reusable components.
/// -------------------------------------------------------

class CustomAppBar extends StatelessWidget {
  final String title;
  final VoidCallback? goBackwards;
  final VoidCallback? goForwards;

  const CustomAppBar({
    super.key,
    required this.title,
    this.goBackwards,
    this.goForwards,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: kToolbarHeight + 4,
      decoration: BoxDecoration(
        color: Colors.blueAccent,
        boxShadow: [
          BoxShadow(
            color: Colors.blueAccent.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (goBackwards != null)
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: goBackwards,
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                splashRadius: 24,
              ),
            ),
          Center(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.bold,
                decoration: TextDecoration.none,
                letterSpacing: 0.5,
              ),
            ),
          ),
          if (goForwards != null)
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                onPressed: goForwards,
                icon: const Icon(Icons.arrow_forward, color: Colors.white),
                splashRadius: 24,
              ),
            ),
        ],
      ),
    );
  }
}

class PeriodDropdown extends StatelessWidget {
  final String? selectedPeriod;
  final ValueChanged<String?> onChanged;
  final String placeholder;

  const PeriodDropdown({
    super.key,
    required this.selectedPeriod,
    required this.onChanged,
    required this.placeholder,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.blueAccent.withOpacity(0.08),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(
          labelText: placeholder,
          labelStyle: const TextStyle(color: Color(0xFF1565C0)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.blueAccent.withOpacity(0.3)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.blueAccent.withOpacity(0.3)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.blueAccent, width: 2),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          filled: true,
          fillColor: Colors.white,
        ),
        initialValue: selectedPeriod,
        items: List.generate(30, (index) {
          int year = 2025 - ((index) ~/ 2);
          String semester = (index % 2 == 0) ? "B" : "A";
          return DropdownMenuItem(
            value: "$year$semester",
            child: Text("$year$semester"),
          );
        }),
        onChanged: onChanged,
        dropdownColor: Colors.white,
      ),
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blueAccent.withOpacity(0.2)),
      ),
      child: SliderTheme(
        data: SliderTheme.of(context).copyWith(
          activeTrackColor: Colors.blueAccent,
          inactiveTrackColor: Colors.blueAccent.shade100,
          thumbColor: Colors.blueAccent,
          overlayColor: Colors.blueAccent.withOpacity(0.2),
          valueIndicatorColor: Colors.blueAccent,
          valueIndicatorTextStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
          trackHeight: 4,
          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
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
          onChanged: onChange,
        ),
      ),
    );
  }
}

class ListChips extends StatelessWidget {
  final List<bool> checkList;
  final void Function(bool selected, int index) onChanged;
  final List<String> labels;
  const ListChips({
    super.key,
    required this.checkList,
    required this.onChanged,
    required this.labels,
  }) : assert(checkList.length == labels.length);

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10.0,
      runSpacing: 10.0,
      children: List.generate(checkList.length, (index) {
        String label = labels[index];
        final isSelected = checkList[index];
        return ChoiceChip(
          label: Text(
            label,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? Colors.white : Colors.blueAccent,
            ),
          ),
          selected: isSelected,
          onSelected: (selected) => onChanged(selected, index),
          selectedColor: Colors.blueAccent,
          backgroundColor: Colors.white,
          side: BorderSide(
            color: isSelected
                ? Colors.blueAccent
                : Colors.blueAccent.withOpacity(0.3),
            width: 1.5,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          elevation: isSelected ? 4 : 0,
          shadowColor: Colors.blueAccent.withOpacity(0.3),
        );
      }),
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
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.blueAccent.withOpacity(0.08),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(
          labelText: 'Selecciona cuántas materias quieres tomar',
          labelStyle: const TextStyle(color: Color(0xFF1565C0)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.blueAccent.withOpacity(0.3)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.blueAccent.withOpacity(0.3)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.blueAccent, width: 2),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          filled: true,
          fillColor: Colors.white,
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
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blueAccent,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 6,
          shadowColor: Colors.blueAccent.withOpacity(0.4),
          textStyle: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        onPressed: onPressed,
        icon: const Icon(Icons.check_circle, size: 24),
        label: const Text('Confirmar'),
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
    return Column(
      children: List.generate(teachers[subjectName]!.length, (idx) {
        final teacher = teachers[subjectName]![idx];
        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: teachersSelected[subjectName]!.contains(teacher)
                        ? Colors.green.shade50
                        : Colors.white,
                    border: Border.all(
                      color: teachersSelected[subjectName]!.contains(teacher)
                          ? Colors.green.withOpacity(0.4)
                          : Colors.blueAccent.withOpacity(0.15),
                      width: 1.5,
                    ),
                  ),
                  child: CheckboxListTile(
                    title: Text(
                      teacher,
                      style: const TextStyle(fontSize: 13),
                    ),
                    value: teachersSelected[subjectName]!.contains(teacher),
                    activeColor: Colors.green,
                    onChanged: (bool? checked) =>
                        onChangedPreference(checked, teacher),
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    dense: true,
                    controlAffinity: ListTileControlAffinity.leading,
                    subtitle: const Text(
                      'Preferente',
                      style: TextStyle(fontSize: 11, color: Colors.green),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: teachersDeSelected[subjectName]!.contains(teacher)
                        ? Colors.red.shade50
                        : Colors.white,
                    border: Border.all(
                      color: teachersDeSelected[subjectName]!.contains(teacher)
                          ? Colors.red.withOpacity(0.4)
                          : Colors.blueAccent.withOpacity(0.15),
                      width: 1.5,
                    ),
                  ),
                  child: CheckboxListTile(
                    title: Text(
                      teacher,
                      style: const TextStyle(fontSize: 13),
                    ),
                    value: teachersDeSelected[subjectName]!.contains(teacher),
                    activeColor: Colors.red,
                    onChanged: (bool? checked) =>
                        onChangedUnpreference(checked, teacher),
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    dense: true,
                    controlAffinity: ListTileControlAffinity.leading,
                    subtitle: const Text(
                      'No preferente',
                      style: TextStyle(fontSize: 11, color: Colors.red),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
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
    final isIncluded = findListfromLIST(subjectsSelected, subject);
    final isBanned = findListfromLIST(subjectsBanned, subject);

    return Row(
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: isIncluded ? Colors.green.shade50 : Colors.white,
              border: Border.all(
                color: isIncluded
                    ? Colors.green.withOpacity(0.5)
                    : Colors.blueAccent.withOpacity(0.2),
                width: 1.5,
              ),
            ),
            child: CheckboxListTile(
              title: const Text(
                "Incluir",
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              value: isIncluded,
              activeColor: Colors.green,
              onChanged: onInclude,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
              dense: true,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: isBanned ? Colors.red.shade50 : Colors.white,
              border: Border.all(
                color: isBanned
                    ? Colors.red.withOpacity(0.5)
                    : Colors.blueAccent.withOpacity(0.2),
                width: 1.5,
              ),
            ),
            child: CheckboxListTile(
              title: const Text(
                "No incluir",
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              value: isBanned,
              activeColor: Colors.red,
              onChanged: onNoInclude,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
              dense: true,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;

  const SectionTitle({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Color(0xFF1A237E),
        letterSpacing: 0.2,
      ),
    );
  }
}

class SubjectsMenuSection extends StatelessWidget {
  final String? selectedPeriod;
  final List<List<dynamic>> subjectsBySemester;
  final List<int> semesters;
  final List<bool> semestersChecked;
  final Map<int, bool> semesterExpanded;
  final List<dynamic> subjectsSelected;
  final List<dynamic> subjectsBanned;
  final Map<String, List<String>> teachers;
  final Map<String, List<String>> teachersSelected;
  final Map<String, List<String>> teachersDeSelected;
  final Function(int, bool) onSemesterExpansionChanged;
  final Function(dynamic, String, bool) onSubjectInclude;
  final Function(dynamic, String, bool) onSubjectBan;
  final Function(String, String, bool) onTeacherPrefer;
  final Function(String, String, bool) onTeacherUnprefer;

  const SubjectsMenuSection({
    super.key,
    required this.selectedPeriod,
    required this.subjectsBySemester,
    required this.semesters,
    required this.semestersChecked,
    required this.semesterExpanded,
    required this.subjectsSelected,
    required this.subjectsBanned,
    required this.teachers,
    required this.teachersSelected,
    required this.teachersDeSelected,
    required this.onSemesterExpansionChanged,
    required this.onSubjectInclude,
    required this.onSubjectBan,
    required this.onTeacherPrefer,
    required this.onTeacherUnprefer,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.blueAccent.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            selectedPeriod == null
                ? 'Por favor selecciona un periodo de ingreso'
                : 'Menú de materias',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A237E),
            ),
          ),
          const SizedBox(height: 16),
          if (subjectsBySemester.isEmpty && selectedPeriod != null)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24.0),
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.blueAccent),
                ),
              ),
            )
          else
            ...List.generate(semesters.length, (i) {
              if (!semestersChecked[i]) {
                return const SizedBox.shrink();
              }
              final sem = semesters[i];
              final list = subjectsBySemester[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: SemesterCard(
                  semester: sem,
                  subjects: list,
                  isExpanded: semesterExpanded[sem] ?? false,
                  subjectsSelected: subjectsSelected,
                  subjectsBanned: subjectsBanned,
                  teachers: teachers,
                  teachersSelected: teachersSelected,
                  teachersDeSelected: teachersDeSelected,
                  onExpansionChanged: (open) =>
                      onSemesterExpansionChanged(sem, open),
                  onSubjectInclude: onSubjectInclude,
                  onSubjectBan: onSubjectBan,
                  onTeacherPrefer: onTeacherPrefer,
                  onTeacherUnprefer: onTeacherUnprefer,
                ),
              );
            }),
        ],
      ),
    );
  }
}

class SemesterCard extends StatelessWidget {
  final int semester;
  final List<dynamic> subjects;
  final bool isExpanded;
  final List<dynamic> subjectsSelected;
  final List<dynamic> subjectsBanned;
  final Map<String, List<String>> teachers;
  final Map<String, List<String>> teachersSelected;
  final Map<String, List<String>> teachersDeSelected;
  final Function(bool) onExpansionChanged;
  final Function(dynamic, String, bool) onSubjectInclude;
  final Function(dynamic, String, bool) onSubjectBan;
  final Function(String, String, bool) onTeacherPrefer;
  final Function(String, String, bool) onTeacherUnprefer;

  const SemesterCard({
    super.key,
    required this.semester,
    required this.subjects,
    required this.isExpanded,
    required this.subjectsSelected,
    required this.subjectsBanned,
    required this.teachers,
    required this.teachersSelected,
    required this.teachersDeSelected,
    required this.onExpansionChanged,
    required this.onSubjectInclude,
    required this.onSubjectBan,
    required this.onTeacherPrefer,
    required this.onTeacherUnprefer,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: Colors.blueAccent.withOpacity(0.2), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.blueAccent.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
        ),
        child: ExpansionTile(
          key: PageStorageKey<int>(semester),
          title: Text(
            'Semestre $semester',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1565C0),
            ),
          ),
          initiallyExpanded: isExpanded,
          onExpansionChanged: onExpansionChanged,
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: EdgeInsets.zero,
          children: [
            const Divider(height: 1, thickness: 1, color: Color(0xFFE3F2FD)),
            ...subjects.map((subject) {
              String subjectName = subject[1];
              teachersSelected.putIfAbsent(subjectName, () => []);
              teachersDeSelected.putIfAbsent(subjectName, () => []);
              return SubjectItem(
                subject: subject,
                subjectName: subjectName,
                subjectsSelected: subjectsSelected,
                subjectsBanned: subjectsBanned,
                teachers: teachers,
                teachersSelected: teachersSelected,
                teachersDeSelected: teachersDeSelected,
                onSubjectInclude: (include) =>
                    onSubjectInclude(subject, subjectName, include),
                onSubjectBan: (ban) => onSubjectBan(subject, subjectName, ban),
                onTeacherPrefer: (teacher, prefer) =>
                    onTeacherPrefer(subjectName, teacher, prefer),
                onTeacherUnprefer: (teacher, unprefer) =>
                    onTeacherUnprefer(subjectName, teacher, unprefer),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class SubjectItem extends StatelessWidget {
  final dynamic subject;
  final String subjectName;
  final List<dynamic> subjectsSelected;
  final List<dynamic> subjectsBanned;
  final Map<String, List<String>> teachers;
  final Map<String, List<String>> teachersSelected;
  final Map<String, List<String>> teachersDeSelected;
  final Function(bool) onSubjectInclude;
  final Function(bool) onSubjectBan;
  final Function(String, bool) onTeacherPrefer;
  final Function(String, bool) onTeacherUnprefer;

  const SubjectItem({
    super.key,
    required this.subject,
    required this.subjectName,
    required this.subjectsSelected,
    required this.subjectsBanned,
    required this.teachers,
    required this.teachersSelected,
    required this.teachersDeSelected,
    required this.onSubjectInclude,
    required this.onSubjectBan,
    required this.onTeacherPrefer,
    required this.onTeacherUnprefer,
  });

  @override
  Widget build(BuildContext context) {
    final isIncluded = findListfromLIST(subjectsSelected, subject);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: isIncluded ? Colors.blue.shade50 : Colors.grey.shade50,
        border: Border.all(
          color: isIncluded
              ? Colors.blueAccent.withOpacity(0.3)
              : Colors.grey.withOpacity(0.2),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subjectName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Color(0xFF1A237E),
                  ),
                ),
                const SizedBox(height: 10),
                SubjectSelection(
                  subjectsSelected: subjectsSelected,
                  subjectsBanned: subjectsBanned,
                  subject: subject,
                  subjectName: subjectName,
                  teachersSelected: teachersSelected,
                  teachersDeSelected: teachersDeSelected,
                  onInclude: (v) => onSubjectInclude(v!),
                  onNoInclude: (v) => onSubjectBan(v!),
                ),
              ],
            ),
          ),
          if (isIncluded && teachers[subjectName] != null)
            Container(
              margin: const EdgeInsets.only(
                  left: 12, right: 12, bottom: 12, top: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: Colors.blueAccent.withOpacity(0.2),
                  width: 1,
                ),
              ),
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Preferencias de profesor:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Color(0xFF1565C0),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TeachersSelection(
                    teachers: teachers,
                    subjectName: subjectName,
                    teachersSelected: teachersSelected,
                    teachersDeSelected: teachersDeSelected,
                    onChangedPreference: (checked, teacher) =>
                        onTeacherPrefer(teacher, checked!),
                    context: context,
                    onChangedUnpreference: (checked, teacher) =>
                        onTeacherUnprefer(teacher, checked!),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
