import 'package:flutter/material.dart';
import 'package:horario/procedure/parse.dart';
import 'package:horario/procedure/strong_constraints.dart';

class FiltersView extends StatelessWidget {
  const FiltersView({super.key});

  @override
  Widget build(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    String? selectedCareer;

    // Initialize the ranges with their minimum and maximum limits.
    RangeValues selectedHourRange = const RangeValues(7, 21);
    int selectedSemester = 1;
    int selectedSubjects = 1;

    void setFilters() async {
      // Set the filters
      final parse = Parse();
      parse.setCareer(selectedCareer!);
      parse.setStartHour(fromDoubleToDateTime(selectedHourRange.start));
      parse.setEndHour(fromDoubleToDateTime(selectedHourRange.end));
      parse.setSemester(selectedSemester);
      parse.setSubjectsNumber(selectedSubjects);
      await parse.setEvents();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Filters'),
        backgroundColor: Colors.blueAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () {
              Navigator.pushNamed(context, '/calendario');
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
                    'Select your career:',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: 'Career',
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
                        value == null ? 'Please select a career' : null,
                  ),
                  const SizedBox(height: 24),

                  // Hours Range Slider
                  const Text(
                    'Select your preferred hour range (7:00 to 21:00):',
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
                    'Enter your semester (1 to 9):',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Semester',
                      hintText: 'Enter a number between 1 and 9',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 16),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a semester';
                      }
                      final intValue = int.tryParse(value);
                      if (intValue == null || intValue < 1 || intValue > 9) {
                        return 'Please enter a valid number between 1 and 9';
                      } else {
                        selectedSemester = intValue;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  // Subjects Input Field
                  const Text(
                    'How many subjects do you want to take?',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Subjects',
                      hintText: 'Enter a number between 1 and 12',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 16),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter number of subjects';
                      }
                      final intValue = int.tryParse(value);
                      if (intValue == null || intValue < 1 || intValue > 12) {
                        return 'Please enter a valid number between 1 and 12';
                      } else {
                        selectedSubjects = intValue;
                      }
                      return null;
                    },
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
                                'Career: $selectedCareer, Hours: ${selectedHourRange.start.round()} - ${selectedHourRange.end.round()}, Semester: $selectedSemester, Subjects: $selectedSubjects',
                              ),
                              behavior: SnackBarBehavior.floating,
                              backgroundColor: Colors.blueAccent,
                              margin: const EdgeInsets.all(16),
                            ),
                          );
                        }
                      },
                      child: const Text('Submit', style: TextStyle(color: Colors.white)),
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
