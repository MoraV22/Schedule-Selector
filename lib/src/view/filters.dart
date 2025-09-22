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
  String? selectedPeriod;
  List<List<dynamic>> subjectsBySemester = [];
  List<dynamic> subjectsSelected = [];
  List<dynamic> subjectsBanned = [];
  Map<int, bool> expanded = {};
  List<int> semesters = [];
  Map<String, List<String>> teachers = {};
  Map<String, List<String>> teachersSelected = {};
  Map<String, List<String>> teachersDeSelected = {};
  List<bool> preferedDays = List.filled(6, true);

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
      subjectsBySemester = bySem;
      expanded = {for (var sem in sems) sem: false};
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
    if (filtersSubmitted) return;
    final startHour = fromDoubleToStringTime(selectedHoursRange.start);
    final endHour = fromDoubleToStringTime(selectedHoursRange.end);
    filtersSubmitted = true;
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
      if (subjectsSelected.length > numSelectedSubjects) {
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
      // Custom AppBar substitute
      Container(
        height: kToolbarHeight,
        color: Colors.blueAccent,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
                onPressed: goTutorInterface,
                icon: const Icon(Icons.arrow_back)),
            const Center(
              child: Padding(
                padding: EdgeInsets.only(right: 480.0),
                child: Text(
                  'Filtros',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    decoration: TextDecoration.none, // Remove underline
                  ),
                ),
              ),
            )
          ],
        ),
      ),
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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: Form(
                  key: formKey,
                  child: Card(
                      elevation: 8,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: ListView(
                          shrinkWrap: true,
                          children: [
                            const Text(
                              '¿En qué periodo ingresaste?',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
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
                            const SizedBox(height: 24),
                            const Text(
                              'Selecciona tu rango de horario deseado (7:00 a 21:00):',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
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
                            const SizedBox(height: 24),
                            const Text(
                              'Selecciona los días de la semana que prefieres:',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 12),
                            DaysChip(
                                preferedDays: preferedDays,
                                onChanged: (selected, index) {
                                  setState(() {
                                    preferedDays[index] = selected;
                                  });
                                }),
                            const SizedBox(height: 24),
                            // Subjects Count Dropdown Filter
                            const Text(
                              '¿Cuántas materias quieres tener este semestre?',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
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
                            const SizedBox(height: 24),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black
                                        .withAlpha(10), // 0.04 -> 10
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 10),
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    selectedPeriod == null
                                        ? 'Por favor selecciona un periodo de ingreso'
                                        : '¿Qué materias quieres tomar?(Opcional)',
                                    style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 8),
                                  subjectsBySemester.isEmpty &&
                                          selectedPeriod != null
                                      ? const Center(
                                          child: CircularProgressIndicator())
                                      : Column(
                                          children: List.generate(
                                              semesters.length, (i) {
                                            final sem = semesters[i];
                                            final list = subjectsBySemester[i];
                                            return Padding(
                                              padding: const EdgeInsets.only(
                                                  bottom: 12.0),
                                              child: Container(
                                                decoration: BoxDecoration(
                                                  color: Colors.white,
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: Colors.black
                                                          .withAlpha(
                                                              8), // 0.03 -> 8
                                                      blurRadius: 2,
                                                      offset:
                                                          const Offset(0, 1),
                                                    ),
                                                  ],
                                                ),
                                                child: Theme(
                                                  data: Theme.of(context)
                                                      .copyWith(
                                                    dividerColor:
                                                        Colors.transparent,
                                                  ),
                                                  child: ExpansionTile(
                                                    key: PageStorageKey<int>(
                                                        sem),
                                                    title: Text(
                                                      'Semestre $sem',
                                                      style: const TextStyle(
                                                          fontSize: 16,
                                                          fontWeight:
                                                              FontWeight.bold),
                                                    ),
                                                    initiallyExpanded:
                                                        expanded[sem]!
                                                            ? true
                                                            : false,
                                                    onExpansionChanged: (open) {
                                                      setState(() =>
                                                          expanded[sem] = open);
                                                    },
                                                    children: [
                                                      const Divider(
                                                          height: 1,
                                                          thickness: 1),
                                                      ...list.map((subject) {
                                                        String subjectName =
                                                            subject[1];
                                                        teachersSelected
                                                            .putIfAbsent(
                                                                subjectName,
                                                                () => []);
                                                        teachersDeSelected
                                                            .putIfAbsent(
                                                                subjectName,
                                                                () => []);
                                                        return Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                  horizontal:
                                                                      8.0,
                                                                  vertical: 2),
                                                          child: Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              Container(
                                                                decoration:
                                                                    BoxDecoration(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              8),
                                                                  border: Border
                                                                      .all(
                                                                    color: Colors
                                                                        .blueAccent
                                                                        .withAlpha(
                                                                            38), // 0.15 -> 38
                                                                  ),
                                                                ),
                                                                child: Padding(
                                                                  padding: const EdgeInsets
                                                                      .symmetric(
                                                                      vertical:
                                                                          8.0,
                                                                      horizontal:
                                                                          8.0),
                                                                  child: Column(
                                                                    crossAxisAlignment:
                                                                        CrossAxisAlignment
                                                                            .start,
                                                                    children: [
                                                                      Padding(
                                                                          padding: const EdgeInsets
                                                                              .only(
                                                                              left:
                                                                                  4.0,
                                                                              bottom:
                                                                                  4.0),
                                                                          child:
                                                                              Text(
                                                                            subjectName,
                                                                            style:
                                                                                const TextStyle(fontWeight: FontWeight.bold),
                                                                          )),
                                                                      const SizedBox(
                                                                        height:
                                                                            4,
                                                                      ),

                                                                      SubjectSelection(
                                                                          subjectsSelected:
                                                                              subjectsSelected,
                                                                          subjectsBanned:
                                                                              subjectsBanned,
                                                                          subject:
                                                                              subject,
                                                                          subjectName:
                                                                              subjectName,
                                                                          teachersSelected:
                                                                              teachersSelected,
                                                                          teachersDeSelected:
                                                                              teachersDeSelected,
                                                                          onInclude:
                                                                              (v) {
                                                                            setState(() {
                                                                              if (v == true) {
                                                                                subjectsSelected.add(subject);
                                                                                findTeachers(subjectName);
                                                                                removeListFromList(subjectsBanned, subject);
                                                                              } else {
                                                                                removeListFromList(subjectsSelected, subject);
                                                                                if (teachersDeSelected.containsKey(subjectName)) {
                                                                                  teachersDeSelected.remove(subjectName);
                                                                                }
                                                                                if (teachersSelected.containsKey(subjectName)) {
                                                                                  teachersSelected.remove(subjectName);
                                                                                }
                                                                              }
                                                                            });
                                                                          },
                                                                          onNoInclude:
                                                                              (v) {
                                                                            setState(() {
                                                                              if (v == true) {
                                                                                subjectsBanned.add(subject);
                                                                                removeListFromList(subjectsSelected, subject);
                                                                                if (teachersDeSelected.containsKey(subjectName)) {
                                                                                  teachersDeSelected.remove(subjectName);
                                                                                }
                                                                              } else {
                                                                                removeListFromList(subjectsBanned, subject);
                                                                              }
                                                                            });
                                                                          }),
                                                                      // Show teacher preferences only if subject is included
                                                                      if (findListfromLIST(
                                                                          subjectsSelected,
                                                                          subject))
                                                                        Container(
                                                                          margin: const EdgeInsets
                                                                              .only(
                                                                              left: 32,
                                                                              bottom: 8,
                                                                              top: 2),
                                                                          decoration:
                                                                              BoxDecoration(
                                                                            color:
                                                                                Colors.blueAccent.withAlpha(18), // 0.07 -> 18
                                                                            borderRadius:
                                                                                BorderRadius.circular(8),
                                                                            border:
                                                                                Border.all(
                                                                              color: Colors.blueAccent.withAlpha(26), // 0.10 -> 26
                                                                            ),
                                                                          ),
                                                                          child:
                                                                              Padding(
                                                                            padding:
                                                                                const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
                                                                            child:
                                                                                Column(
                                                                              crossAxisAlignment: CrossAxisAlignment.start,
                                                                              children: [
                                                                                const Padding(
                                                                                  padding: EdgeInsets.only(left: 4.0, bottom: 4.0),
                                                                                  child: Text(
                                                                                    'Preferencias de profesor:',
                                                                                    style: TextStyle(fontWeight: FontWeight.bold),
                                                                                  ),
                                                                                ),
                                                                                const SizedBox(height: 4),
                                                                                if (teachers[subjectName] != null)
                                                                                  TeachersSelection(
                                                                                      teachers: teachers,
                                                                                      subjectName: subjectName,
                                                                                      teachersSelected: teachersSelected,
                                                                                      teachersDeSelected: teachersDeSelected,
                                                                                      onChangedPreference: (checked, teacher) {
                                                                                        setState(() {
                                                                                          if (checked!) {
                                                                                            teachersSelected[subjectName]!.add(teacher);
                                                                                            teachersDeSelected[subjectName]!.remove(teacher);
                                                                                          } else {
                                                                                            teachersSelected[subjectName]!.remove(teacher);
                                                                                          }
                                                                                        });
                                                                                      },
                                                                                      context: context,
                                                                                      onChangedUnpreference: (checked, teacher) {
                                                                                        setState(() {
                                                                                          if (checked!) {
                                                                                            teachersDeSelected[subjectName]!.add(teacher);
                                                                                            teachersSelected[subjectName]!.remove(teacher);
                                                                                          } else {
                                                                                            teachersDeSelected[subjectName]!.remove(teacher);
                                                                                          }
                                                                                        });
                                                                                      })
                                                                              ],
                                                                            ),
                                                                          ),
                                                                        ),
                                                                    ],
                                                                  ),
                                                                ),
                                                              ),
                                                              const Divider(
                                                                height: 1,
                                                                thickness: 0.5,
                                                                color: Color(
                                                                    0xFFE0E0E0),
                                                              ),
                                                            ],
                                                          ),
                                                        );
                                                      }),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            );
                                          }),
                                        ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            ConfirmButtom(onPressed: _onConfirm)
                          ],
                        ),
                      )))))
    ]));
  }
}
