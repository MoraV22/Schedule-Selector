import 'package:flutter/material.dart';
import 'package:horario/view/calendario.dart';
import 'package:horario/view/filters.dart';

//tablas colapsadas de tu semestre +2
// semestre de ingreso
// fuera de horario gris
void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SimplePage(),
      routes: {
        "/filters": (context) => FiltersView(),
        "/calendario": (context) => Calendario(),
      },
    );
  }
}

class SimplePage extends StatelessWidget {
  const SimplePage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FiltersView(),
    );
  }
}