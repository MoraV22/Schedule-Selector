import 'package:flutter/material.dart';
import 'package:schedule_selector/src/procedure/parse.dart';
import 'package:schedule_selector/src/procedure/utils.dart';
import 'package:schedule_selector/src/view/components/filters_component.dart';

/// A comprehensive view for setting up schedule preferences and constraints.
///
/// The `FiltersView` widget provides a user-friendly interface for configuring
/// schedule generation parameters including:
/// - Entry period selection
/// - Preferred time ranges
/// - Number of subjects to take
/// - Specific subject preferences
///
/// ## Usage
///
/// ```dart
/// FiltersView(
///   careerSchedule: careerScheduleData,
///   onNavigateCalendar: () {
///     // Handle navigation to calendar
///   },
/// )
/// ```
///
/// ## Parameters
///
/// - `careerSchedule`: List of subjects with their schedule information
/// - `onNavigateCalendar`: Optional callback for navigation to calendar view
///
/// ## Features
///
/// - **Period Selection**: Choose entry semester/year
/// - **Time Preferences**: Set preferred study hours using range slider
/// - **Subject Count**: Specify number of subjects to take per semester
/// - **Subject Selection**: Choose specific subjects by semester
/// - **Form Validation**: Ensures all required fields are completed
/// - **Real-time Feedback**: Provides immediate validation and error messages
class FiltersView extends StatefulWidget {
  const FiltersView({
    super.key,
    required this.careerSchedule,
    this.onNavigateCalendar,
    this.onNavigateTutorInterface,
  });

  /// List of academic subjects with their schedule information.
  /// Each subject should follow the format:
  /// [semester, subject_name, teacher, day1, start1, end1, day2, start2, end2]
  final List<List<dynamic>> careerSchedule;

  /// Optional callback when the calendar icon is pressed
  final VoidCallback? onNavigateCalendar;

  /// Optional callback when the back icon is pressed
  final VoidCallback? onNavigateTutorInterface;

  @override
  State<FiltersView> createState() => _FiltersViewState();
}

class _FiltersViewState extends State<FiltersView> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  bool filtersSubmitted = false;
  RangeValues selectedHoursRange = const RangeValues(7, 21);
  int numSelectedSubjects = 6;
  List<bool> preferedDays = List.filled(6, true);
  String? selectedPeriod;
  List<List<dynamic>> subjectsBySemester = [];
  List<dynamic> subjectsSelected = [];
  List<dynamic> subjectsBanned = [];
  List<bool> semestersChecked = List.filled(10, false);
  Map<int, bool> semesterExpanded = {};
  List<int> semesters = [];
  Map<String, List<String>> teachers = {};
  Map<String, List<String>> teachersSelected = {};
  Map<String, List<String>> teachersDeSelected = {};

  @override
  void initState() {
    super.initState();
  }

  void loadSubjects() {
    final parse = Parse();
    if (selectedPeriod == null) return;
    parse.setPeriod(selectedPeriod!);
    parse.setCareerSchedule(widget.careerSchedule);
    final sems = semesterRange(selectedPeriod!);
    final bySem = parse.getSubjectsXSemesters();
    setState(() {
      semesters = sems;
      semestersChecked = checkSemesters(semesters);
      subjectsBySemester = bySem;
      semesterExpanded = {for (var sem in sems) sem: false};
    });
  }

  void findTeachers(String subjectName) {
    if (teachers.containsKey(subjectName)) {
      return;
    } else {
      final parse = Parse();
      teachers[subjectName] =
          parse.getTeachersXSubject(subjectName, widget.careerSchedule);
    }
  }

  void setFilters() {
    final startHour = fromDoubleToStringTime(selectedHoursRange.start);
    final endHour = fromDoubleToStringTime(selectedHoursRange.end);
    filtersSubmitted = true;
    for (var subjectDetails in widget.careerSchedule) {
      int semester = subjectDetails[0];
      if (semestersChecked[semester - 1] == false) {
        var subject = [subjectDetails[0], subjectDetails[1]];
        removeListFromList(subjectsSelected, subject);
        subjectsBanned.add(subject);
      }
    }
    final parser = Parse.withParameters(
        startHour,
        endHour,
        numSelectedSubjects,
        subjectsSelected,
        teachersSelected,
        teachersDeSelected,
        preferedDays,
        subjectsBanned,
        filtersSubmitted);
    parser.setCells();
  }

  void _onConfirm() {
    if (formKey.currentState!.validate()) {
      if (selectedPeriod == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Debes seleccionar un periodo de ingreso',
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.redAccent,
            margin: EdgeInsets.all(16),
          ),
        );
        return;
      } else if (!semestersChecked.any((bool checked) => checked) == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Debes seleccionar al menos un semestre admisible',
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.redAccent,
            margin: EdgeInsets.all(16),
          ),
        );
        return;
      } else if (subjectsSelected.length > numSelectedSubjects) {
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
        return;
      }
      setFilters();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Filtros seleccionados correctamente'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.blueAccent,
          margin: EdgeInsets.all(16),
        ),
      );
      goCalendar();
    }
  }

  void goCalendar() {
    if (filtersSubmitted) {
      if (widget.onNavigateCalendar != null) {
        widget.onNavigateCalendar!();
      } else {
        Navigator.of(context).pushNamed('/calendar');
      }
    }
  }

  void goTutorInterface() {
    if (widget.onNavigateTutorInterface != null) {
      widget.onNavigateTutorInterface!();
    } else {
      Navigator.of(context).pushNamed('/tutor');
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Column(children: [
      const CustomAppBar(title: 'Configuración de Filtros'),
      // Body with gradient and form
      Expanded(
          child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.deepPurple.shade50, Colors.white],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                  child: Form(
                      key: formKey,
                      child: Card(
                          elevation: 12,
                          shadowColor: Colors.blueAccent.withOpacity(0.2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SectionTitle(
                                    text: '¿En qué periodo ingresaste?'),
                                const SizedBox(height: 12),
                                PeriodDropdown(
                                  selectedPeriod: selectedPeriod,
                                  onChanged: (value) {
                                    setState(() {
                                      selectedPeriod = value;
                                      loadSubjects();
                                    });
                                  },
                                ),
                                const SizedBox(height: 32),
                                const SectionTitle(
                                  text:
                                      'Selecciona tu rango de horario deseado (7:00 a 21:00):',
                                ),
                                const SizedBox(height: 12),
                                HoursSlideBar(
                                    context: context,
                                    selectedHourRange: selectedHoursRange,
                                    formatTime: formatTime,
                                    onChange: (RangeValues values) {
                                      setState(() {
                                        selectedHoursRange = values;
                                      });
                                    }),
                                const SizedBox(height: 32),
                                const SectionTitle(
                                  text:
                                      'Selecciona los días de la semana que prefieres:',
                                ),
                                const SizedBox(height: 12),
                                ListChips(
                                    checkList: preferedDays,
                                    labels: const [
                                      "Lunes",
                                      "Martes",
                                      "Miércoles",
                                      "Jueves",
                                      "Viernes",
                                      "Sábado"
                                    ],
                                    onChanged: (selected, index) {
                                      setState(() {
                                        preferedDays[index] = selected;
                                      });
                                    }),
                                const SizedBox(height: 32),
                                const SectionTitle(
                                  text:
                                      '¿Cuántas materias quieres tener este semestre?',
                                ),
                                const SizedBox(height: 12),
                                SubjectsQuantityDropdown(
                                    numSelectedSubjects: numSelectedSubjects,
                                    subjectsSelected: subjectsSelected,
                                    onChanged: (value) {
                                      setState(() {
                                        numSelectedSubjects = int.parse(value!);
                                      });
                                    }),
                                const SizedBox(height: 32),
                                const SectionTitle(
                                    text:
                                        "¿De qué semestres quieres seleccionar materias?"),
                                const SizedBox(height: 12),
                                ListChips(
                                    checkList: semestersChecked,
                                    onChanged: (selected, index) {
                                      setState(() {
                                        if (!semesters.contains(index + 1)) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'El semestre ${index + 1} no es admisible para el periodo seleccionado.',
                                              ),
                                              behavior:
                                                  SnackBarBehavior.floating,
                                              backgroundColor: Colors.redAccent,
                                              margin: const EdgeInsets.all(16),
                                            ),
                                          );
                                          return;
                                        }
                                        semestersChecked[index] = selected;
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
                                const SizedBox(height: 32),
                                SubjectsMenuSection(
                                  selectedPeriod: selectedPeriod,
                                  subjectsBySemester: subjectsBySemester,
                                  semesters: semesters,
                                  semestersChecked: semestersChecked,
                                  semesterExpanded: semesterExpanded,
                                  subjectsSelected: subjectsSelected,
                                  subjectsBanned: subjectsBanned,
                                  teachers: teachers,
                                  teachersSelected: teachersSelected,
                                  teachersDeSelected: teachersDeSelected,
                                  onSemesterExpansionChanged: (sem, open) {
                                    setState(
                                        () => semesterExpanded[sem] = open);
                                  },
                                  onSubjectInclude:
                                      (subject, subjectName, include) {
                                    setState(() {
                                      if (include) {
                                        subjectsSelected.add(subject);
                                        findTeachers(subjectName);
                                        removeListFromList(
                                            subjectsBanned, subject);
                                      } else {
                                        removeListFromList(
                                            subjectsSelected, subject);
                                        teachersDeSelected.remove(subjectName);
                                        teachersSelected.remove(subjectName);
                                      }
                                    });
                                  },
                                  onSubjectBan: (subject, subjectName, ban) {
                                    setState(() {
                                      if (ban) {
                                        subjectsBanned.add(subject);
                                        removeListFromList(
                                            subjectsSelected, subject);
                                        teachersDeSelected.remove(subjectName);
                                      } else {
                                        removeListFromList(
                                            subjectsBanned, subject);
                                      }
                                    });
                                  },
                                  onTeacherPrefer:
                                      (subjectName, teacher, prefer) {
                                    setState(() {
                                      if (prefer) {
                                        teachersSelected[subjectName]!
                                            .add(teacher);
                                        teachersDeSelected[subjectName]!
                                            .remove(teacher);
                                      } else {
                                        teachersSelected[subjectName]!
                                            .remove(teacher);
                                      }
                                    });
                                  },
                                  onTeacherUnprefer:
                                      (subjectName, teacher, unprefer) {
                                    setState(() {
                                      if (unprefer) {
                                        teachersDeSelected[subjectName]!
                                            .add(teacher);
                                        teachersSelected[subjectName]!
                                            .remove(teacher);
                                      } else {
                                        teachersDeSelected[subjectName]!
                                            .remove(teacher);
                                      }
                                    });
                                  },
                                ),
                                const SizedBox(height: 32),
                                ConfirmButtom(onPressed: _onConfirm)
                              ],
                            ),
                          ))))))
    ]));
  }
}
