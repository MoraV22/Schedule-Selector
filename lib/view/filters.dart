import 'package:flutter/material.dart';
import 'package:horario/procedure/parse.dart';
import 'package:horario/procedure/utils.dart';

class FiltersView extends StatefulWidget {
  const FiltersView({super.key});

  @override
  State<FiltersView> createState() => _FiltersViewState();
}

class _FiltersViewState extends State<FiltersView> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  int proceed =0; // Changed from bool to int to track two conditions:
                   // 1. Entry period selection (incremented in loadSubjects).
                   // 2. Execution of setFilters (incremented in setFilters).
  RangeValues selectedHourRange = const RangeValues(7, 21);
  // atribbute to store the selected hour range
  int selectedSubjects=6;
  // and number of subjects to take
  String? selectedPeriod;
  // selected entry period
  List<List<dynamic>> subjectsBySemester = [];
  // list to store the possible subjects for user to take
  List<dynamic> careerSubjectsSelsected = [];
  // list to store the subjects selected by the user
  Map<int,bool> expanded={};
  // map to track which semesters are expanded in view
  List<int> semesters=[];
  // list to store the semesters available for the user to see
  
  @override
  void initState() {
    super.initState();
  }

  Future<void> loadSubjects() async {
    //Create an instance of Parse 
    //to set the period and get the subjects
  Parse parse =  Parse();
  
  parse.setPeriod(selectedPeriod!); 
  
  final sems = semesterRange(selectedPeriod!);
  // Get the subjects by semester
  // This function should return a list of subjects for each semester
  final List<List<dynamic>> bySem = await parse.getSubjectsBySemesters();

  // init expansion state, all false at first
  final Map<int,bool> exp = {
    for (var semester in sems) semester: false
  };

    setState(() {
      semesters = sems;
      subjectsBySemester = bySem;
      expanded = exp;
      proceed++; // Increment proceed to confirm the entry period is selected.
    });
  }

  void setFilters() async {
    String starHour = fromDoubleToStringTime(selectedHourRange.start);
    String endHour = fromDoubleToStringTime(selectedHourRange.end);
    final parse = Parse.withParameters(starHour, endHour, selectedSubjects, careerSubjectsSelsected);
    proceed++; // Increment proceed to confirm setFilters has been executed.
    await parse.setEvents();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Filtros'),
        backgroundColor: Colors.blueAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () {
              if (proceed == 2) { // Check if both conditions are satisfied.
                Navigator.pushNamed(context, '/calendario');
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text(
                      'Por favor, confirma tus filtros antes de continuar',
                    ),
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: Colors.redAccent,
                    margin: const EdgeInsets.all(16),
                  ),
                );
              }
            },
          ),
        ],
      ),
      bottomNavigationBar: Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blueAccent,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          onPressed: () {
            if (formKey.currentState!.validate()) {
              // check if the user has selected a consistensy of subjects selected
              if (careerSubjectsSelsected.length > selectedSubjects) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Has seleccionado más materias de las que quieres tomar',
                    ),
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: Colors.redAccent,
                    margin: const EdgeInsets.all(16),
                  ),
                );
                return;
              }
              setFilters();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Filtros seleccionados correctamente'),
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: Colors.blueAccent,
                  margin: const EdgeInsets.all(16),
                ),
              );
            }
          },
          icon: const Icon(Icons.check),
          label: const Text('Confirmar'),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.deepPurple.shade50, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
        child: Form(
          key: formKey,
          child: Card(
            elevation: 8,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: ListView(
                shrinkWrap: true,
                children: [
                  const Text(
                    '¿En qué periodo ingresaste?',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: 'Selecciona tu periodo de ingreso',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                    ),
                    value: selectedPeriod,
                    items: List.generate(
                      30, // Generate items from 2025A to 2010B
                      (index) {
                        int year = 2025 - ((index+1) ~/ 2);
                        String semester = (index % 2 == 0) ? "A" : "B";
                        return DropdownMenuItem(
                          value: "$year$semester",
                          child: Text("$year$semester"),
                        );
                      },
                    ),
                    onChanged: (value) {
                      setState(() {
                        selectedPeriod = value;
                        proceed++;
                        loadSubjects();
                      });
                    },
                    validator: (value) =>
                        value == null ? 'Por favor, selecciona tu periodo de ingreso' : null,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Selecciona tu rango de horario deseado (7:00 a 21:00):',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
                            setStateSB(() {
                              selectedHourRange = values;
                            });
                          },
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  // Subjects Count Dropdown Filter
                  const Text(
                    '¿Cuántas materias quieres tener este semestre?',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: 'Selecciona cuántas materias quieres tomar',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                    ),
                    value: selectedSubjects.toString(),
                    items: ["3", "4", "5", "6", "7", "8", "9", "10", "11", "12"]
                        .map(
                          (subjects) => DropdownMenuItem(
                            value: subjects,
                            child: Text(subjects),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (int.parse(value!) < careerSubjectsSelsected.length) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text(
                              'Has seleccionado más materias de las que quieres tomar',
                            ),
                            behavior: SnackBarBehavior.floating,
                            backgroundColor: Colors.redAccent,
                            margin: const EdgeInsets.all(16),
                          ),
                        );
                      } else {
                        setState(() {
                          selectedSubjects = int.parse(value);
                        });
                      }
                    },
                    validator: (value) =>
                        value == null ? 'Por favor, ingresa un número de materias' : null,
                  ),
                  const SizedBox(height: 24),
                  Text(selectedPeriod == null
                      ? 'Por favor selecciona un periodo de ingreso'
                      : '¿Qué materias quieres tomar?',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  subjectsBySemester.isEmpty && selectedPeriod != null
                      ? const Center(child: CircularProgressIndicator())
                      : Column(
                          children: List.generate(semesters.length, (i) {
                            final sem = semesters[i];
                            final list = subjectsBySemester[i];
                            return ExpansionTile(
                              key: PageStorageKey<int>(sem),
                              title: Text(
                                'Semestre $sem',
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              initiallyExpanded: expanded[sem]!,
                              onExpansionChanged: (open) {
                                setState(() => expanded[sem] = open);
                              },
                              children: list.map((subject) {
                                final isSelected = careerSubjectsSelsected.contains(subject);
                                return CheckboxListTile(
                                  title: Text(subject[1]),
                                  value: isSelected,
                                  activeColor: Colors.blueAccent,
                                  onChanged: (v) {
                                    setState(() {
                                      if (v == true) {
                                        careerSubjectsSelsected.add(subject);
                                      } else {
                                        careerSubjectsSelsected.remove(subject);
                                      }
                                    });
                                  },
                                );
                              }).toList(),
                            );
                          }),
                        ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
