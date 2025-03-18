import 'package:flutter/material.dart';
import 'package:horario/procedure/parse.dart';
import 'package:horario/procedure/strong_constraints.dart';

class FiltersView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final _formKey = GlobalKey<FormState>();
    String? selectedCareer;

    // Initialize the ranges with their minimum and maximum limits.
    RangeValues selectedHourRange = RangeValues(7, 21);
    int selectedSemester =1;

    void setFilters() async{
      // Set the filters
      Parse parse = Parse();
      parse.setCareer(selectedCareer!);
      parse.setStartHour(fromDoubleToDateTime(selectedHourRange.start));
      parse.setEndHour(fromDoubleToDateTime(selectedHourRange.end));
      parse.setSemester(selectedSemester);
      await parse.setEvents();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Filters'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Career Dropdown
              Text('Select your career:'),
              DropdownButtonFormField<String>(
                items: ['ICO', 'IEL', 'IIA', 'IME', 'ICI', 'ISES']
                    .map((career) => DropdownMenuItem(
                          value: career,
                          child: Text(career),
                        ))
                    .toList(),
                onChanged: (value) {
                  selectedCareer = value;
                },
                validator: (value) =>
                    value == null ? 'Please select a career' : null,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 16),

              // Hours Range Slider
              Text('Select your preferred hour range (7:00 to 21:00):'),
StatefulBuilder(
  builder: (context, setState) {
    // Helper function to format a double value into HH:mm format
    String formatTime(double value) {
      int hour = value.floor();
      int minute = ((value - hour) * 60).round();
      return '$hour:${minute.toString().padLeft(2, '0')}';
    }

    return RangeSlider(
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
    );
  },
),
SizedBox(height: 16),

              // Semester Range Slider
              Text('Enter your semester (1 to 9):'),
              TextFormField(
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Enter a number between 1 and 9',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a semester';
                  }
                  final intValue = int.tryParse(value);
                  if (intValue == null || intValue < 1 || intValue > 9) {
                    return 'Please enter a valid number between 1 and 9';
                  }else{
                    selectedSemester = intValue;
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),

              // Submit Button
              Center(
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      setFilters();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                              'Career: $selectedCareer, Hours: ${selectedHourRange.start.round()} - ${selectedHourRange.end.round()}, Semester: $selectedSemester'),
                        ),
                      );
                    }
                  },
                  child: Text('Submit'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
