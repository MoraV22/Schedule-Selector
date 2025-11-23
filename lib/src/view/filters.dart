import 'package:flutter/material.dart';
import 'package:schedule_selector/src/procedure/parse.dart';
import 'package:schedule_selector/src/procedure/utils.dart';
import 'package:schedule_selector/src/components/filters_component.dart';
import 'package:schedule_selector/src/data/join.dart';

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
    //required this.careerSchedule,
    this.onNavigateCalendar,
    this.onNavigateTutorInterface,
  });

  /// List of academic subjects with their schedule information.
  /// Each subject should follow the format:
  /// [semester, subject_name, teacher, day1, start1, end1, day2, start2, end2]
//  final List<List<dynamic>> careerSchedule = [];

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
  List<List<dynamic>> careerSchedule = [];

  Map<String, int> careerId = {"ICO": 6, "IEL": 7}; // Example career IDs
  int? career;
  bool isLoadingCareer = false;

  @override
  void initState() {
    super.initState();
  }

  void loadSubjects() {
    final parse = Parse();
    if (selectedPeriod == null) return;
    parse.setPeriod(selectedPeriod!);
    parse.setCareerSchedule(careerSchedule);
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
          parse.getTeachersXSubject(subjectName, careerSchedule);
    }
  }

  void setFilters() {
    final startHour = fromDoubleToStringTime(selectedHoursRange.start);
    final endHour = fromDoubleToStringTime(selectedHoursRange.end);
    filtersSubmitted = true;
    for (var subjectDetails in careerSchedule) {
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

  Future<void> loadCareerSchedule(int careerId) async {
    setState(() => isLoadingCareer = true);
    try {
      final schedule = await getSchedule(careerId.toString());
      if (mounted) {
        setState(() {
          careerSchedule = schedule;
          isLoadingCareer = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => isLoadingCareer = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al cargar horarios: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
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
                  colors: [Colors.blueAccent.withOpacity(0.3), Colors.white],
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
                                    text: '¿En qué carrera estás?'),
                                const SizedBox(height: 16),
                                if (isLoadingCareer)
                                  Center(
                                    child: Container(
                                      margin: const EdgeInsets.symmetric(
                                          vertical: 24),
                                      padding: const EdgeInsets.all(32),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(16),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.deepPurple
                                                .withOpacity(0.1),
                                            blurRadius: 20,
                                            offset: const Offset(0, 10),
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          SizedBox(
                                            width: 60,
                                            height: 60,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 5,
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                Colors.deepPurple.shade400,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 20),
                                          Text(
                                            'Cargando materias...',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.deepPurple.shade700,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            'Esto puede tardar unos momentos',
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: Colors.grey.shade600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                else
                                  Wrap(
                                    spacing: 16,
                                    runSpacing: 16,
                                    alignment: WrapAlignment.center,
                                    children: careerId.entries.map((entry) {
                                      final isSelected = career == entry.value;
                                      return AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 300),
                                        curve: Curves.easeInOut,
                                        child: Material(
                                          elevation: isSelected ? 8 : 2,
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          shadowColor: isSelected
                                              ? Colors.deepPurple
                                                  .withOpacity(0.4)
                                              : Colors.black.withOpacity(0.1),
                                          child: InkWell(
                                            onTap: () {
                                              if (career != entry.value) {
                                                setState(() {
                                                  career = entry.value;
                                                });
                                                loadCareerSchedule(entry.value);
                                              }
                                            },
                                            borderRadius:
                                                BorderRadius.circular(16),
                                            splashColor: Colors.deepPurple
                                                .withOpacity(0.2),
                                            highlightColor: Colors.deepPurple
                                                .withOpacity(0.1),
                                            child: Container(
                                              constraints: const BoxConstraints(
                                                minWidth: 160,
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 28,
                                                vertical: 20,
                                              ),
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(16),
                                                gradient: isSelected
                                                    ? LinearGradient(
                                                        colors: [
                                                          Colors.deepPurple
                                                              .shade400,
                                                          Colors.deepPurple
                                                              .shade700,
                                                        ],
                                                        begin:
                                                            Alignment.topLeft,
                                                        end: Alignment
                                                            .bottomRight,
                                                      )
                                                    : LinearGradient(
                                                        colors: [
                                                          Colors.white,
                                                          Colors.grey.shade50,
                                                        ],
                                                        begin:
                                                            Alignment.topLeft,
                                                        end: Alignment
                                                            .bottomRight,
                                                      ),
                                                border: Border.all(
                                                  color: isSelected
                                                      ? Colors
                                                          .deepPurple.shade800
                                                      : Colors.grey.shade300,
                                                  width: isSelected ? 2.5 : 1.5,
                                                ),
                                              ),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.all(
                                                            12),
                                                    decoration: BoxDecoration(
                                                      color: isSelected
                                                          ? Colors.white
                                                              .withOpacity(0.2)
                                                          : Colors.deepPurple
                                                              .withOpacity(0.1),
                                                      shape: BoxShape.circle,
                                                    ),
                                                    child: Icon(
                                                      Icons.school_rounded,
                                                      color: isSelected
                                                          ? Colors.white
                                                          : Colors.deepPurple
                                                              .shade700,
                                                      size: 32,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 12),
                                                  Text(
                                                    entry.key,
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                      fontSize: 18,
                                                      fontWeight: isSelected
                                                          ? FontWeight.bold
                                                          : FontWeight.w600,
                                                      color: isSelected
                                                          ? Colors.white
                                                          : Colors.black87,
                                                      letterSpacing: 0.5,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    isSelected
                                                        ? 'Seleccionado'
                                                        : 'Toca para seleccionar',
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                      color: isSelected
                                                          ? Colors.white
                                                              .withOpacity(0.9)
                                                          : Colors
                                                              .grey.shade600,
                                                    ),
                                                  ),
                                                  if (isSelected) ...[
                                                    const SizedBox(height: 8),
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 8,
                                                        vertical: 4,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: Colors.white
                                                            .withOpacity(0.2),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(12),
                                                      ),
                                                      child: const Row(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        children: [
                                                          Icon(
                                                            Icons
                                                                .check_circle_rounded,
                                                            color: Colors.white,
                                                            size: 16,
                                                          ),
                                                          SizedBox(width: 4),
                                                          Text(
                                                            'Activo',
                                                            style: TextStyle(
                                                              color:
                                                                  Colors.white,
                                                              fontSize: 11,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                career == null
                                    ? const Padding(
                                        padding: EdgeInsets.only(top: 16.0),
                                        child: Text(
                                          'Selecciona una carrera para cargar las materias disponibles.',
                                          style: TextStyle(
                                            color: Colors.redAccent,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      )
                                    : Column(
                                        children: [
                                          const SizedBox(height: 32),
                                          const SectionTitle(
                                              text:
                                                  '¿En qué periodo ingresaste?'),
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
                                              selectedHourRange:
                                                  selectedHoursRange,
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
                                                  preferedDays[index] =
                                                      selected;
                                                });
                                              }),
                                          const SizedBox(height: 32),
                                          const SectionTitle(
                                            text:
                                                '¿Cuántas materias quieres tener este semestre?',
                                          ),
                                          const SizedBox(height: 12),
                                          SubjectsQuantityDropdown(
                                              numSelectedSubjects:
                                                  numSelectedSubjects,
                                              subjectsSelected:
                                                  subjectsSelected,
                                              onChanged: (value) {
                                                setState(() {
                                                  numSelectedSubjects =
                                                      int.parse(value!);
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
                                                  if (!semesters
                                                      .contains(index + 1)) {
                                                    ScaffoldMessenger.of(
                                                            context)
                                                        .showSnackBar(
                                                      SnackBar(
                                                        content: Text(
                                                          'El semestre ${index + 1} no es admisible para el periodo seleccionado.',
                                                        ),
                                                        behavior:
                                                            SnackBarBehavior
                                                                .floating,
                                                        backgroundColor:
                                                            Colors.redAccent,
                                                        margin: const EdgeInsets
                                                            .all(16),
                                                      ),
                                                    );
                                                    return;
                                                  }
                                                  semestersChecked[index] =
                                                      selected;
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
                                            subjectsBySemester:
                                                subjectsBySemester,
                                            semesters: semesters,
                                            semestersChecked: semestersChecked,
                                            semesterExpanded: semesterExpanded,
                                            subjectsSelected: subjectsSelected,
                                            subjectsBanned: subjectsBanned,
                                            teachers: teachers,
                                            teachersSelected: teachersSelected,
                                            teachersDeSelected:
                                                teachersDeSelected,
                                            onSemesterExpansionChanged:
                                                (sem, open) {
                                              setState(() =>
                                                  semesterExpanded[sem] = open);
                                            },
                                            onSubjectInclude: (subject,
                                                subjectName, include) {
                                              setState(() {
                                                if (include) {
                                                  subjectsSelected.add(subject);
                                                  findTeachers(subjectName);
                                                  removeListFromList(
                                                      subjectsBanned, subject);
                                                } else {
                                                  removeListFromList(
                                                      subjectsSelected,
                                                      subject);
                                                  teachersDeSelected
                                                      .remove(subjectName);
                                                  teachersSelected
                                                      .remove(subjectName);
                                                }
                                              });
                                            },
                                            onSubjectBan:
                                                (subject, subjectName, ban) {
                                              setState(() {
                                                if (ban) {
                                                  subjectsBanned.add(subject);
                                                  removeListFromList(
                                                      subjectsSelected,
                                                      subject);
                                                  teachersDeSelected
                                                      .remove(subjectName);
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
                                                  teachersDeSelected[
                                                          subjectName]!
                                                      .remove(teacher);
                                                } else {
                                                  teachersSelected[subjectName]!
                                                      .remove(teacher);
                                                }
                                              });
                                            },
                                            onTeacherUnprefer: (subjectName,
                                                teacher, unprefer) {
                                              setState(() {
                                                if (unprefer) {
                                                  teachersDeSelected[
                                                          subjectName]!
                                                      .add(teacher);
                                                  teachersSelected[subjectName]!
                                                      .remove(teacher);
                                                } else {
                                                  teachersDeSelected[
                                                          subjectName]!
                                                      .remove(teacher);
                                                }
                                              });
                                            },
                                          ),
                                          const SizedBox(height: 32),
                                          ConfirmButtom(onPressed: _onConfirm)
                                        ],
                                      ),
                              ],
                            ),
                          ))))))
    ]));
  }
}
