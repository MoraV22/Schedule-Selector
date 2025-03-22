import 'package:flutter/material.dart';
import 'package:horario/procedure/parse.dart';
import 'package:horario/procedure/strong_constraints.dart';

class FiltersView extends StatelessWidget {
  const FiltersView({super.key});

  @override
  Widget build(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    String? selectedCareer;
    bool proceed=false;
    // Initialize the ranges with their minimum and maximum limits.
    RangeValues selectedHourRange = const RangeValues(7, 21);
    int selectedSemester = 1;
    int selectedSubjects = 1;
    String? selectedStudyPlan="";

    void setFilters() async {
      // Set the filters
      final parse = Parse();
      proceed=true;
      parse.setCareer(selectedCareer!);
      parse.setStartHour(fromDoubleToDateTime(selectedHourRange.start));
      parse.setEndHour(fromDoubleToDateTime(selectedHourRange.end));
      parse.setSemester(selectedSemester);
      parse.setSubjectsNumber(selectedSubjects);
      parse.setStudyPlan(selectedStudyPlan!);
      await parse.setEvents();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Filtros'),
        backgroundColor: Colors.blueAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () {
              if(proceed){
                Navigator.pushNamed(context, '/calendario');
              }else{
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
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
                  // Career Dropdown
                  const Text(
                    'Selecciona tu carrera:',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: 'Carrera',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 16),
                    ),
                    items: ['ICO', 'IEL', 'IIA', 'IME', 'ICI', 'ISES']
                        .map(
                          (career) => DropdownMenuItem(
                            value: career,
                            child: Text(career),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      selectedCareer = value;
                    },
                    validator: (value) =>
                        value == null ? 'Por favor, selecciona tu carrera' : null,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Selecciona tu plan de estudios:',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: 'Plan de estudios',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 16),
                    ),
                    items: ['F3',"F19","F24"]
                        .map(
                          (plan) => DropdownMenuItem(
                            value: plan,
                            child: Text(plan),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      selectedStudyPlan = value;
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'Por favor, selecciona un plan de estudios';
                      }else if(value=="F3" &&(selectedCareer=="IIA"||selectedCareer=="ISES")){
                        return 'El plan de estudios $value no esta disponible para la carrera seleccionada';
                      }else if(value=="F19" &&(selectedCareer=="IIA")){
                        return 'El plan de estudios $value no esta disponible para la carrera seleccionada';
                      }else if(value=="F24" &&(selectedCareer=="ICO"||selectedCareer=="IEL"||selectedCareer=="IME"||selectedCareer=="ICI")){
                        return 'El plan de estudios $value no esta disponible para la carrera seleccionada';
                      }
                      return null;
                    }
                  ),

                  // Hours Range Slider
                  const Text(
                    'Selecciona tu rango de horario deseado (7:00 a 21:00):',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  StatefulBuilder(
                    builder: (context, setState) {
                      // Helper function to format a double value into HH:mm format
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
                          divisions: 28, // 28 divisions for 30-minute steps
                          labels: RangeLabels(
                            formatTime(selectedHourRange.start),
                            formatTime(selectedHourRange.end),
                          ),
                          onChanged: (RangeValues values) {
                            setState(() {
                              selectedHourRange = values;
                            });
                          },
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  // Semester Input Field
                  const Text(
                    'Ingresa tu semestre:',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Semestre',
                      hintText: 'Ingresa un semestre válido',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 16),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor, selecciona un semestre';
                      }
                      final intValue = int.tryParse(value);
                      if (intValue == null || intValue < 1 || intValue > 9) {
                        return 'Por favor, selecciona un semestre válido';
                      } else {
                        selectedSemester = intValue;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  // Subjects Input Field
                  const Text(
                    '¿Cuántas materias quires tener este semestre?',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),

                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: 'Selecciona cuantas materias quieres tomar',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 16),
                    ),
                        items: ["3", "4", "5", "6", "7", "8", "9", "10", "11", "12"]
                        .map(
                          (subjects) => DropdownMenuItem(
                            value: subjects,
                            child: Text(subjects),
                          ),
                        ).toList(),
                    onChanged: (value) {
                      selectedSubjects = int.parse(value!);
                    },
                    validator: (value) =>
                        value == null ? 'Por favor, un número de materias' : null,
                  ),
                  const SizedBox(height: 24),

                  // Submit Button
                  Center(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 32, vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        textStyle: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      onPressed: () {
                        if (formKey.currentState!.validate()) {
                          setFilters();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Carrera: $selectedCareer, Horas: ${selectedHourRange.start.round()} - ${selectedHourRange.end.round()}, Semestre: $selectedSemester, Materias: $selectedSubjects, Plan de estudios: $selectedStudyPlan',
                              ),
                              behavior: SnackBarBehavior.floating,
                              backgroundColor: Colors.blueAccent,
                              margin: const EdgeInsets.all(16),
                            ),
                          );
                        }
                      },
                      child: const Text('Confirmar', style: TextStyle(color: Colors.white)),
                    ),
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
