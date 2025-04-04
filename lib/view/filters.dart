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
  
  List<dynamic> careerSubjects = [];
  List<dynamic> careerSubjectsSelsected = [];
  
  @override
  void initState() {
    super.initState();
    loadSubjects();
  }

  Future<void> loadSubjects() async {
    Parse parse = Parse();
    var r = await parse.getSubjects();
    setState(() {
      careerSubjects = r;
    });
  }

  void setFilters() async {
    final parse = Parse();
    proceed = true;
    parse.setStartHour(fromDoubleToDateTime(selectedHourRange.start));
    parse.setEndHour(fromDoubleToDateTime(selectedHourRange.end));
    parse.setSubjectsNumber(selectedSubjects);
    parse.setPreSelectedSubjects(careerSubjectsSelsected);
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
              // Validate that the number of selected subjects is equal to the desired number.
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
                      if (int.parse(value!) > careerSubjects.length) {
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

                  // Subjects Selection "Cart" View
                  const Text(
                    '¿Qué materias quieres tomar?',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  careerSubjects.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: careerSubjects.length,
                          itemBuilder: (context, index) {
                            var subject = careerSubjects[index];
                            bool isSelected = careerSubjectsSelsected.contains(subject);
                            return Card(
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              elevation: 3,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                title: Text(
                                  subject[1],
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                                trailing: Checkbox(
                                  activeColor: Colors.blueAccent,
                                  value: isSelected,
                                  onChanged: (bool? value) {
                                    setState(() {
                                      if (value == true) {
                                        careerSubjectsSelsected.add(subject);
                                      } else {
                                        careerSubjectsSelsected.remove(subject);
                                      }
                                    });
                                  },
                                ),
                              ),
                            );
                          },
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
