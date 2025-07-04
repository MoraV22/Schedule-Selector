import 'package:flutter/material.dart';
import 'package:schedule_selector/src/procedure/parse.dart';
import 'package:schedule_selector/src/procedure/utils.dart';

/// A refactored FiltersView using only low-to-mid level widgets
class FiltersView extends StatefulWidget {
  const FiltersView({
    super.key,
    required this.careerSchedule,
    this.onNavigateCalendar,
  });

  final List<List<dynamic>> careerSchedule;

  /// Optional callback when the calendar icon is pressed
  final VoidCallback? onNavigateCalendar;

  @override
  State<FiltersView> createState() => _FiltersViewState();
}

class _FiltersViewState extends State<FiltersView> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  bool proceed = false;
  RangeValues selectedHourRange = const RangeValues(7, 21);
  int selectedSubjects = 6;
  String? selectedPeriod;
  List<List<dynamic>> subjectsBySemester = [];
  List<dynamic> careerSubjectsSelected = [];
  Map<int, bool> expanded = {};
  List<int> semesters = [];
  Map<String, List<String>> teachers = {};
  Map<String, List<String>> teachersSelected = {};
  Map<String, List<String>> teachersDeSelected = {};
  List<bool> preferedDays = List.filled(6, true);
  List<dynamic> careerSubjectsDeSelected = [];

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
    final bySem = parse.getSubjectsBySemesters();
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
          parse.getTeachersForSubject(subjectName, widget.careerSchedule);
    }
  }

  void setFilters() {
    if (proceed) return;
    final startHour = fromDoubleToStringTime(selectedHourRange.start);
    final endHour = fromDoubleToStringTime(selectedHourRange.end);
    final parser = Parse.withParameters(
        startHour,
        endHour,
        selectedSubjects,
        careerSubjectsSelected,
        teachersSelected,
        teachersDeSelected,
        preferedDays,
        careerSubjectsDeSelected);
    parser.preBannedSubjects;
    proceed = true;
    parser.setEvents();
  }

  void _onConfirm() {
    if (formKey.currentState!.validate()) {
      if (careerSubjectsSelected.length > selectedSubjects) {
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
    }
  }

  void _onCalendarPressed() {
    if (proceed) {
      if (widget.onNavigateCalendar != null) {
        widget.onNavigateCalendar!();
      } else {
        Navigator.of(context).pushNamed('/calendar');
      }
    } else {
      final messenger = ScaffoldMessenger.of(context);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Por favor, confirma tus filtros antes de continuar'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.redAccent,
            margin: EdgeInsets.all(16),
          ),
        );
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
            const Text(
              'Filtros',
              style: TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                decoration: TextDecoration.none, // Remove underline
              ),
            ),
            IconButton(
              icon: const Icon(Icons.calendar_today, color: Colors.white),
              onPressed: _onCalendarPressed,
            ),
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
                            DropdownButtonFormField<String>(
                              decoration: InputDecoration(
                                labelText: 'Selecciona tu periodo de ingreso',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 16),
                              ),
                              value: selectedPeriod,
                              items: List.generate(
                                30, // Generate items from 2025A to 2010B
                                (index) {
                                  int year = 2025 - ((index + 1) ~/ 2);
                                  String semester =
                                      (index % 2 == 0) ? "A" : "B";
                                  return DropdownMenuItem(
                                    value:
                                        "$year$semester", // Ensure this is a String
                                    child: Text("$year$semester"),
                                  );
                                },
                              ),
                              onChanged: (value) {
                                setState(() {
                                  selectedPeriod =
                                      value; // Ensure this is a String
                                  loadSubjects();
                                });
                              },
                              validator: (value) => value == null
                                  ? 'Por favor, selecciona tu periodo de ingreso'
                                  : null,
                            ),
                            const SizedBox(height: 24),
                            const Text(
                              'Selecciona tu rango de horario deseado (7:00 a 21:00):',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 12),
                            StatefulBuilder(
                              builder: (context, setStateSB) {
                                String formatTime(double value) {
                                  int hour = value.floor();
                                  int minute = ((value - hour) * 60).round();
                                  return '$hour:${minute.toString().padLeft(2, '0')}';
                                }

                                return SliderTheme(
                                    data: SliderTheme.of(context).copyWith(
                                      activeTrackColor: Colors.blueAccent,
                                      inactiveTrackColor:
                                          Colors.blueAccent.shade100,
                                      thumbColor: Colors.blueAccent,
                                      overlayColor:
                                          Colors.blueAccent.withAlpha(32),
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
                                        setStateSB(() {
                                          selectedHourRange = values;
                                        });
                                      },
                                    ));
                              },
                            ),
                            const SizedBox(height: 24),
                            const Text(
                              'Selecciona los días de la semana que prefieres:',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 12),
                            Row(children: [
                              Expanded(
                                  child: SingleChildScrollView(
                                child: Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: List.generate(6, (index) {
                                    return ChoiceChip(
                                      selectedColor:
                                          Colors.blueAccent.withOpacity(0.1),
                                      label: Text(
                                        [
                                          'Lunes',
                                          'Martes',
                                          'Miércoles',
                                          'Jueves',
                                          'Viernes',
                                          'Sábado'
                                        ][index],
                                      ),
                                      selected: preferedDays[index],
                                      onSelected: (selected) {
                                        setState(() {
                                          preferedDays[index] = selected;
                                        });
                                      },
                                    );
                                  }),
                                ),
                              ))
                            ]),
                            const SizedBox(height: 24),
                            // Subjects Count Dropdown Filter
                            const Text(
                              '¿Cuántas materias quieres tener este semestre?',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 12),
                            Container(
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
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 2),
                              margin: const EdgeInsets.symmetric(
                                  vertical: 4, horizontal: 8),
                              child: DropdownButtonFormField<String>(
                                decoration: InputDecoration(
                                  labelText:
                                      'Selecciona cuántas materias quieres tomar',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 16),
                                ),
                                value: selectedSubjects.toString(),
                                items: [
                                  "3",
                                  "4",
                                  "5",
                                  "6",
                                  "7",
                                  "8",
                                  "9",
                                  "10",
                                  "11",
                                  "12"
                                ]
                                    .map(
                                      (subjects) => DropdownMenuItem(
                                        value: subjects,
                                        child: Text(subjects),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) {
                                  if (int.parse(value!) <
                                      careerSubjectsSelected.length) {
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
                                    setState(() {
                                      selectedSubjects = int.parse(value);
                                    });
                                  }
                                },
                                validator: (value) => value == null
                                    ? 'Por favor, ingresa un número de materias'
                                    : null,
                                dropdownColor: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 24),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.04),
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
                                                          .withOpacity(0.03),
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
                                                                        .withOpacity(
                                                                            0.15),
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
                                                                      Row(
                                                                        children: [
                                                                          Expanded(
                                                                            child:
                                                                                Container(
                                                                              decoration: BoxDecoration(
                                                                                borderRadius: BorderRadius.circular(8),
                                                                                border: Border.all(
                                                                                  color: Colors.blueAccent.withOpacity(0.10),
                                                                                ),
                                                                              ),
                                                                              margin: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
                                                                              child: CheckboxListTile(
                                                                                title: const Text("Incluir"),
                                                                                value: findListfromLIST(careerSubjectsSelected, subject),
                                                                                activeColor: Colors.blueAccent,
                                                                                onChanged: (v) {
                                                                                  setState(() {
                                                                                    if (v == true) {
                                                                                      careerSubjectsSelected.add(subject);
                                                                                      findTeachers(subjectName);
                                                                                      removeListFromList(careerSubjectsDeSelected, subject);
                                                                                    } else {
                                                                                      removeListFromList(careerSubjectsSelected, subject);
                                                                                      if (teachersDeSelected.containsKey(subjectName)) {
                                                                                        teachersDeSelected.remove(subjectName);
                                                                                      }
                                                                                      if (teachersSelected.containsKey(subjectName)) {
                                                                                        teachersSelected.remove(subjectName);
                                                                                      }
                                                                                    }
                                                                                  });
                                                                                },
                                                                                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                                                                                shape: RoundedRectangleBorder(
                                                                                  borderRadius: BorderRadius.circular(8),
                                                                                ),
                                                                              ),
                                                                            ),
                                                                          ),
                                                                          Expanded(
                                                                            child:
                                                                                Container(
                                                                              decoration: BoxDecoration(
                                                                                borderRadius: BorderRadius.circular(8),
                                                                                border: Border.all(
                                                                                  color: Colors.blueAccent.withOpacity(0.10),
                                                                                ),
                                                                              ),
                                                                              margin: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
                                                                              child: CheckboxListTile(
                                                                                title: const Text("No incluir"),
                                                                                value: findListfromLIST(careerSubjectsDeSelected, subject),
                                                                                activeColor: Colors.blueAccent,
                                                                                onChanged: (v) {
                                                                                  setState(() {
                                                                                    if (v == true) {
                                                                                      careerSubjectsDeSelected.add(subject);
                                                                                      removeListFromList(careerSubjectsSelected, subject);
                                                                                      if (teachersDeSelected.containsKey(subjectName)) {
                                                                                        teachersDeSelected.remove(subjectName);
                                                                                      }
                                                                                    } else {
                                                                                      removeListFromList(careerSubjectsDeSelected, subject);
                                                                                    }
                                                                                  });
                                                                                },
                                                                                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                                                                                shape: RoundedRectangleBorder(
                                                                                  borderRadius: BorderRadius.circular(8),
                                                                                ),
                                                                              ),
                                                                            ),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                      // Show teacher preferences only if subject is included
                                                                      if (findListfromLIST(
                                                                          careerSubjectsSelected,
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
                                                                                Colors.blueAccent.withOpacity(0.07),
                                                                            borderRadius:
                                                                                BorderRadius.circular(8),
                                                                            border:
                                                                                Border.all(
                                                                              color: Colors.blueAccent.withOpacity(0.10),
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
                                                                                  Wrap(
                                                                                    spacing: 0,
                                                                                    runSpacing: 0,
                                                                                    children: List.generate(
                                                                                      teachers[subjectName]!.length,
                                                                                      (idx) {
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
                                                                                                  margin: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
                                                                                                  child: CheckboxListTile(
                                                                                                    title: Text(teacher),
                                                                                                    value: teachersSelected[subjectName]!.contains(teacher),
                                                                                                    activeColor: Colors.blueAccent,
                                                                                                    onChanged: (checked) {
                                                                                                      setState(() {
                                                                                                        if (checked!) {
                                                                                                          teachersSelected[subjectName]!.add(teacher);
                                                                                                          teachersDeSelected[subjectName]!.remove(teacher);
                                                                                                        } else {
                                                                                                          teachersSelected[subjectName]!.remove(teacher);
                                                                                                        }
                                                                                                      });
                                                                                                    },
                                                                                                    contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                                                                                                    dense: true,
                                                                                                    controlAffinity: ListTileControlAffinity.leading,
                                                                                                    subtitle: const Text('Preferente', style: TextStyle(fontSize: 12)),
                                                                                                    shape: RoundedRectangleBorder(
                                                                                                      borderRadius: BorderRadius.circular(8),
                                                                                                    ),
                                                                                                  ),
                                                                                                ),
                                                                                              ),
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
                                                                                                    value: teachersDeSelected[subjectName]!.contains(teacher),
                                                                                                    activeColor: Colors.blueAccent,
                                                                                                    onChanged: (checked) {
                                                                                                      setState(() {
                                                                                                        if (checked!) {
                                                                                                          teachersDeSelected[subjectName]!.add(teacher);
                                                                                                          teachersSelected[subjectName]!.remove(teacher);
                                                                                                        } else {
                                                                                                          teachersDeSelected[subjectName]!.remove(teacher);
                                                                                                        }
                                                                                                      });
                                                                                                    },
                                                                                                    contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                                                                                                    dense: true,
                                                                                                    controlAffinity: ListTileControlAffinity.leading,
                                                                                                    subtitle: const Text('No preferente', style: TextStyle(fontSize: 12)),
                                                                                                    shape: RoundedRectangleBorder(
                                                                                                      borderRadius: BorderRadius.circular(8),
                                                                                                    ),
                                                                                                  ),
                                                                                                ),
                                                                                              ),
                                                                                            ],
                                                                                          ),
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
                            Container(
                              color: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blueAccent,
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 16, horizontal: 15),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  textStyle: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                onPressed: _onConfirm,
                                icon: const Icon(
                                  Icons.check,
                                  color: Colors.black,
                                ),
                                label: const Text(
                                  'Confirmar',
                                  style: TextStyle(color: Colors.black),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )))))
    ]));
  }
}
