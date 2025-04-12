import 'package:flutter/material.dart';
import 'package:horario/procedure/parse.dart';
import 'package:horario/procedure/utils.dart';
class Calendario extends StatefulWidget {
  const Calendario({super.key});

  @override
  _CalendarioState createState() => _CalendarioState();
}

class _CalendarioState extends State<Calendario> {
  // List of lists to store schedule events
  late List<List<String?>> events = List.generate(7, (_) => List.filled(30, null));
  late List<List<List<String?>>> favorites=[];
  int favoriteIndex=0;
  late int startHourSelectedIndex;
  late int endHourSelectedIndex;

  @override
  void initState() {
    super.initState();
  }

  // Function to refresh events
  void _refreshEvents() async {
    // Perform asynchronous work first
    Parse parse = Parse();
    // set hours to show in the calendar
    // which subjects are not in the range
    startHourSelectedIndex = indexOfTime(parse.getStartHour());
    endHourSelectedIndex = indexOfTime(parse.getEndHour());
    if(events==parse.getEvents()){
      await parse.setEvents();
    }
    // Get the updated list of events
    var newEventos = parse.getEvents();

    // Update the state synchronously
    setState(() {
      events = newEventos;
    });
  }

  void _saveUnsave() {
    if(favorites.contains(events)){
      favorites.remove(events);
    }else{
      favorites.add(events);
    }
      favoriteIndex=favorites.length-2;
  }

  void _nextFavorite(){
    if(favoriteIndex<favorites.length-1){
      favoriteIndex++;
      setState(() {
        events=favorites[favoriteIndex];
      });
    }
  }
  
  void _previousFavorite(){
    if(favoriteIndex>0){
      favoriteIndex--;
      setState(() {
        events=favorites[favoriteIndex];
      });
    }
  }
  

  @override
  Widget build(BuildContext context) {
    final List<String> dias = [
      'Lunes',
      'Martes',
      'Miércoles',
      'Jueves',
      'Viernes',
      'Sábado'
    ];
    final List<String> horas = List.generate(30, (index) {
      int hour = 7 + (index ~/ 2);
      String minute = (index % 2 == 0) ? '00' : '30';
      return '$hour:$minute';
    }); // Hours from 7:00 to 21:30 in 30-minute intervals

    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        title: const Text('Calendario'),
        backgroundColor: Colors.blueAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            tooltip: 'Save/Unsave',
            onPressed: () {
              _saveUnsave();
              // Placeholder for save functionality
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Save button pressed')),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.arrow_back), // Left arrow
            tooltip: 'Previous',
            onPressed: () {
              // Add functionality for the left arrow button
              _previousFavorite();
            },
          ),
          IconButton(
            icon: const Icon(Icons.arrow_forward), // Right arrow
            tooltip: 'Next',
            onPressed: () {
              _nextFavorite();
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh Calendar',
            onPressed: _refreshEvents,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Header row for days
            Row(
              children: [
                const SizedBox(width: 60), // Space for the hours column header
                ...dias.map((dia) {
                  return Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      margin: const EdgeInsets.symmetric(horizontal: 2.0),
                      decoration: BoxDecoration(
                        color: Colors.blue[100],
                        border: Border.all(color: Colors.blueAccent),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          dia,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.blueAccent,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
            const SizedBox(height: 10),
            // Build each row (time slot) so the hours cell aligns with event cells
            Expanded(
              child: ListView.builder(
                itemCount: horas.length,
                itemBuilder: (context, index) {
                  final hora = horas[index];
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Hours column cell
                      Container(
                        width: 60,
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        margin: const EdgeInsets.symmetric(vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: Colors.grey[400]!),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Center(
                          child: Text(
                            hora,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      // Event cells for each day in this time slot
                      Expanded(
                        child: Row(
                          children: List.generate(dias.length, (diaIndex) {
                            String? evento = events[diaIndex][index];
                            return Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                margin: const EdgeInsets.symmetric(
                                    vertical: 2, horizontal: 2),
                                decoration: BoxDecoration(
                                  color: (evento != null &&
                                          evento.isNotEmpty &&
                                          evento != '.')
                                      ? (index >= startHourSelectedIndex &&
                                              index <= endHourSelectedIndex)
                                          ? Colors.blueAccent[100]
                                          : Colors.blueGrey[100]
                                      : Colors.white,
                                  border: Border.all(color: Colors.grey[400]!),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Center(
                                  child: Text(
                                    evento ?? '',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
