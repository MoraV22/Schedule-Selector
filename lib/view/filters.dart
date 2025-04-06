import 'package:flutter/material.dart';
import 'package:horario/procedure/parse.dart';
import 'package:horario/procedure/strong_constraints.dart';

class FiltersView extends StatefulWidget {
  const FiltersView({super.key});

  @override
  State<FiltersView> createState() => _FiltersViewState();
}

class _FiltersViewState extends State<FiltersView> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  bool proceed = false;
  RangeValues selectedHourRange = const RangeValues(7, 21);
  int selectedSubjects = 1;
  String? selectedPeriod; // Initialize as null
  List<List<dynamic>> subjectsBySemester = [];
  List<dynamic> careerSubjectsSelsected = [];
  Map<int,bool> expanded={};
  List<int> semesters=[];
  
  @override
  void initState() {
    super.initState();
  }

  Future<void> loadSubjects() async {
  // compute your semester range in the same way your Parse does:
  final parse =  Parse()
    ..setPeriod(selectedPeriod!)
    ; 
    final sems = parse.semesterRange(); // e.g. [1,2,3,4,...]

  final List<List<dynamic>> bySem = await parse.getSubjectsBySemesters();

  // init expansion state:
  final Map<int,bool> exp = {
    for (var s in sems) s: false
  };

  setState(() {
    semesters = sems;
    subjectsBySemester = bySem;
    expanded = exp;
  });
}


  void setFilters() async {
    final parse = Parse();
    proceed = true;
    parse.setStartHour(fromDoubleToDateTime(selectedHourRange.start));
    parse.setEndHour(fromDoubleToDateTime(selectedHourRange.end));
    parse.setSubjectsNumber(selectedSubjects);
    parse.setPreSelectedSubjects(careerSubjectsSelsected);
    // Optionally, you can pass the selectedPeriod to Parse if needed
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
              if (proceed) {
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
                  // Dropdown for "En qué periodo ingresaste"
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
                    value: selectedPeriod, // Explicitly set the value to selectedPeriod
                    items: List.generate(
                      21, // Generate items from 2015A to 2025A
                      (index) {
                        int year = 2015 + (index ~/ 2);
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
                        loadSubjects();
                      });
                    },
                    validator: (value) =>
                        value == null ? 'Por favor, selecciona tu periodo de ingreso' : null,
                  ),
                  const SizedBox(height: 24),

                  // Time Range Filter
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
const Text(
  '¿Qué materias quieres tomar?',
  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
            // subject is [clave, nombre, periodo]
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
