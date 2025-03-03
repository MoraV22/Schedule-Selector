import 'package:flutter/material.dart';

class Calendario extends StatefulWidget {
  const Calendario({super.key});

  @override
  _CalendarioState createState() => _CalendarioState();
}

class _CalendarioState extends State<Calendario> {
  // Usaremos una lista de listas para almacenar los eventos en la tabla
  List<List<String?>> eventos =
      List.generate(6, (_) => List.generate(30, (_) => null)); // 6 días, 28 intervalos de media hora

  // Método para agregar un evento
  void agregarEvento(int dia, int hora, String evento) {
    setState(() {
      eventos[dia][hora] = evento;
    });
  }

  // Método para eliminar un evento
  void eliminarEvento(int dia, int hora) {
    setState(() {
      eventos[dia][hora] = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    List<String> dias = [
      'Lunes',
      'Martes',
      'Miércoles',
      'Jueves',
      'Viernes',
      'Sábado'
    ];
    List<String> horas = List.generate(30, (index) {
      int hour = 7 + (index ~/ 2);
      String minute = (index % 2 == 0) ? '00' : '30';
      return '$hour:$minute';
    }); // Horas de 7:00 a 21:30 con intervalos de media hora

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Fila para los encabezados de los días
            Row(
              children: [
                SizedBox(width: 60), // Espacio para alinear la columna de horas
                ...dias.map((dia) {
                  return Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black),
                      ),
                      child: Center(
                          child: Text(dia,
                              style: TextStyle(fontWeight: FontWeight.bold))),
                    ),
                  );
                })
              ],
            ),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: Row(
                  children: [
                    // Columna de horas
                    Column(
                      children: horas.map((hora) {
                        return Container(
                          width: 60,
                          height: 30,
                          decoration: BoxDecoration(
                              border: Border.all(color: Colors.black)),
                          child: Center(child: Text(hora)),
                        );
                      }).toList(),
                    ),
                    Expanded(
                      child: Row(
                        children: dias.asMap().entries.map((entry) {
                          int indexDia = entry.key;
                          return Expanded(
                            child: Column(
                              children: horas.asMap().entries.map((entry) {
                                int indexHora = entry.key;
                                String? evento = eventos[indexDia][indexHora];

                                return Container(
                                  height: 30,
                                  decoration: BoxDecoration(
                                    border: Border(bottom: BorderSide(color: Colors.black)),
                                    color: evento != null
                                        ? Colors.lightBlueAccent
                                        : Colors.white,
                                  ),
                                  child: Center(
                                    //Placeholder in case of null classes in the cell
                                      child: Text(evento ?? '')),
                                );
                              }).toList(),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
