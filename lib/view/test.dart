import 'package:flutter/material.dart';
import 'package:horario/procedure/parse.dart';

class TestView extends StatelessWidget {
  
  final List<List<String>> data = [
    ['Lunes', 'Matemáticas', 'Español', 'Historia'],
    ['Martes', 'Ciencias', 'Inglés', 'Geografía'],
    ['Miércoles', 'Arte', 'Educación Física', 'Música'],
    // Agrega más listas según sea necesario
  ];
  //final List<List<String>> data2=fromScheduletoEvents();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Horario'),
      ),
      body: ListView.builder(
        itemCount: data.length,
        itemBuilder: (context, index) {
          return Card(
            child: ListTile(
              title: Text(data[index][0]),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: data[index].sublist(1).map((item) => Text(item)).toList(),
              ),
            ),
          );
        },
      ),
    );
  }
}