import 'package:flutter/material.dart';
import 'package:schedule_selector/schedule_selector.dart';

void main() {
  runApp(const MyApp());
}

//In order to implement you'll need to pass a list of lists with the following structure:
//The firts element id the semester of the subject [int]
//The second element is the name of the subject [String]
//The third element is the name of the teacher [String]
// and the rest od the elements are the schedule of the subject
// day from 1 to 6 and range of hours in [HH:mm] format
const dataExample = [
  [
    3,
    'PARADIGMAS DE PROGRAMACION I',
    'ING. SEGUNDO ESCOBAR ALMA ROSA',
    1,
    '18:00',
    '20:00',
    3,
    '15:00',
    '17:00'
  ],
  [
    3,
    'PARADIGMAS DE PROGRAMACION I',
    'ING. CHAVEZ CASTAÑEDA FRANCISCO IGNACIO',
    2,
    '07:00',
    '09:00',
    4,
    '07:00',
    '09:00'
  ],
  [
    3,
    'PARADIGMAS DE PROGRAMACION I',
    'ING. ANZALDO BIBIANO JOSE DOMINGO',
    2,
    '07:00',
    '09:00',
    4,
    '07:00',
    '09:00'
  ],
  [
    3,
    'ELECTROMAGNETISMO',
    'DRA. QUINTANA GUERRA MARIA ROSA',
    1,
    '07:00',
    '09:00',
    3,
    '07:00',
    '09:00'
  ],
  [
    3,
    'ELECTROMAGNETISMO',
    'ING. DIAZ ACEVES ERNESTO',
    1,
    '12:00',
    '14:00',
    5,
    '09:00',
    '11:00'
  ],
  [
    3,
    'ELECTROMAGNETISMO',
    'M. EN C. ROSSANO DIAZ IVAN OSVALDO',
    2,
    '13:00',
    '15:00',
    4,
    '13:00',
    '15:00'
  ],
  [
    4,
    'ARQUITECTURA DE COMPUTADORAS',
    'M. EN ED. DIAZGONZALEZ BOYER OMAR',
    1,
    '09:00',
    '11:00',
    3,
    '09:00',
    '11:00'
  ],
  [
    4,
    'ARQUITECTURA DE COMPUTADORAS',
    'M.EN ED. VALENCIA PEREZ PEDRO',
    2,
    '09:00',
    '11:00',
    4,
    '09:00',
    '11:00'
  ],
  [
    4,
    'ARQUITECTURA DE COMPUTADORAS',
    'M. EN M. Y T. RODRIGUEZ CAMACHO GUADALUPE',
    3,
    '07:00',
    '09:00',
    5,
    '07:00',
    '09:00'
  ],
  [
    4,
    'BASES DE DATOS II',
    'ING. SARABIA ORTIZ VICTOR',
    1,
    '07:00',
    '09:00',
    3,
    '07:00',
    '09:00'
  ],
  [4, 'BASES DE DATOS II', 'ING. SALAS CASTILLO PABLO', 6, '09:00', '13:00'],
  [
    4,
    'BASES DE DATOS II',
    'M. EN I. RIVAS ARZALUZ MARIA DE LOURDES',
    1,
    '18:00',
    '20:00',
    3,
    '18:00',
    '20:00'
  ],
  [
    4,
    'METODOS ESTADISTICOS',
    'DR. ROMERO HUERTAS MARCELO',
    1,
    '15:00',
    '17:00',
    3,
    '15:00',
    '17:00'
  ],
  [
    4,
    'METODOS ESTADISTICOS',
    'DRA. JIMENEZ MANCILLA NALLELY PATRICIA',
    1,
    '17:00',
    '19:00',
    3,
    '17:00',
    '19:00'
  ],
  [
    4,
    'PARADIGMAS DE PROGRAMACION II',
    'ING. GUTIERREZ OCAMPO ELFEGO',
    2,
    '07:00',
    '09:00',
    4,
    '07:00',
    '09:00'
  ],
  [
    4,
    'PARADIGMAS DE PROGRAMACION II',
    'M. EN A.T.I. LEDEZMA FUENTES LUIS ENRIQUE',
    2,
    '18:30',
    '20:30',
    4,
    '18:30',
    '20:30'
  ],
  [
    5,
    'CIRCUITOS ELECTRONICOS Y ELECTRICOS',
    'M. EN DOC. PEREZ CLAVEL BENJAMIN',
    1,
    '11:00',
    '13:00',
    3,
    '11:00',
    '13:00',
    5,
    '11:00',
    '13:00'
  ],
  [
    5,
    'CIRCUITOS ELECTRONICOS Y ELECTRICOS',
    'M. EN S.C. GUTIERREZ ALVA JESUS',
    2,
    '07:00',
    '09:00',
    3,
    '07:00',
    '09:00',
    5,
    '07:00',
    '09:00'
  ],
  [
    5,
    'CIRCUITOS ELECTRONICOS Y ELECTRICOS',
    'M. EN C. ROSSANO DIAZ IVAN OSVALDO',
    1,
    '13:00',
    '15:00',
    3,
    '13:00',
    '15:00',
    5,
    '13:00',
    '15:00'
  ],
  [
    5,
    'ENSAMBLADORES',
    'M. EN A.E. Y G. OROZCO GARDUÑO BEATRIZ',
    2,
    '07:00',
    '09:00',
    4,
    '07:00',
    '09:00'
  ],
  [
    5,
    'ENSAMBLADORES',
    'ING. ESPINOSA DE LOS MONTEROS HEREDIA LILIAN KARINA',
    2,
    '13:00',
    '15:00',
    4,
    '13:00',
    '15:00'
  ],
  [
    5,
    'INGENIERIA DE SOFTWARE I',
    'DRA. ALBARRAN TRUJILLO SILVIA EDITH',
    2,
    '09:00',
    '11:00',
    4,
    '09:00',
    '11:00'
  ],
  [
    5,
    'INGENIERIA DE SOFTWARE I',
    'DRA. CHAVEZ SOTO TANIA LILIA',
    4,
    '07:00',
    '09:00',
    6,
    '07:00',
    '09:00'
  ],
  [
    5,
    'INGENIERIA DE SOFTWARE I',
    'DR. ALVAREZ LOBATO JOSE ANTONIO',
    1,
    '07:00',
    '09:00',
    5,
    '07:00',
    '09:00'
  ],
  [
    5,
    'INTELIGENCIA ARTIFICIAL',
    'DR. RAMOS CORCHADO MARCO ANTONIO',
    2,
    '09:00',
    '11:00',
    4,
    '09:00',
    '11:00'
  ],
  [
    5,
    'INTELIGENCIA ARTIFICIAL',
    'M. EN A.T.I. LEDEZMA FUENTES LUIS ENRIQUE',
    1,
    '16:30',
    '18:30',
    3,
    '17:00',
    '19:00'
  ],
  [
    5,
    'INTELIGENCIA ARTIFICIAL',
    'DR. MONTES VENEGAS HECTOR ALEJANDRO',
    1,
    '11:00',
    '13:00',
    5,
    '11:00',
    '13:00'
  ],
  [
    5,
    'INVESTIGACION DE OPERACIONES',
    'DRA. MONDRAGON IXTLAHUAC MONICA MARINA',
    1,
    '11:00',
    '13:00',
    3,
    '11:00',
    '13:00'
  ],
  [
    5,
    'INVESTIGACION DE OPERACIONES',
    'M. EN I.T.D. BLANQUEL MIRANDA ALBERTA',
    2,
    '09:00',
    '11:00',
    4,
    '09:00',
    '11:00'
  ],
  [
    5,
    'INVESTIGACION DE OPERACIONES',
    'DRA. LOZA HERNANDEZ LOURDES',
    2,
    '11:00',
    '13:00',
    4,
    '11:00',
    '13:00'
  ],
  [
    5,
    'TRANSMISION DE DATOS',
    'M. EN C.C. MATADAMAS GOMEZ JUAN CARLOS',
    1,
    '07:00',
    '09:00',
    3,
    '07:00',
    '09:00'
  ],
  [
    5,
    'TRANSMISION DE DATOS',
    'ING. ROSALES BECERRIL SAMUEL',
    2,
    '07:00',
    '09:00',
    4,
    '07:00',
    '09:00'
  ],
  [
    6,
    'ADMINISTRACION DE RECURSOS INFORMATICOS',
    'DRA. ALBARRAN TRUJILLO SILVIA EDITH',
    1,
    '11:00',
    '13:00',
    3,
    '11:00',
    '13:00'
  ],
  [
    6,
    'ADMINISTRACION DE RECURSOS INFORMATICOS',
    'ING. GONZALEZ MIRELES CINTIA',
    2,
    '09:00',
    '11:00',
    4,
    '09:00',
    '11:00'
  ],
  [
    6,
    'ADMINISTRACION DE RECURSOS INFORMATICOS',
    'M. EN A. IBARRA ZIMBRON ARACELI',
    1,
    '19:00',
    '21:00',
    3,
    '19:00',
    '21:00'
  ],
  [
    6,
    'COMPILADORES',
    'ING. TORRES AGUILAR HECTOR',
    2,
    '07:00',
    '09:00',
    5,
    '07:00',
    '09:00'
  ],
  [
    6,
    'COMPILADORES',
    'M. EN C.I. FRANCISCO VALENCIA IVAN',
    3,
    '15:00',
    '17:00',
    5,
    '15:00',
    '17:00'
  ],
  [
    6,
    'COMPILADORES',
    'DR. REBOLLAR CASTELAN FERNANDO',
    3,
    '17:00',
    '19:00',
    5,
    '17:00',
    '19:00'
  ],
  [
    6,
    'INGENIERIA DE SOFTWARE II',
    'ING. CHAVEZ CASTAÑEDA FRANCISCO IGNACIO',
    1,
    '11:00',
    '13:00',
    3,
    '11:00',
    '13:00'
  ],
  [
    6,
    'INGENIERIA DE SOFTWARE II',
    'ING. SARANDINGUA QUINTERO JULIO CESAR',
    3,
    '19:00',
    '21:00',
    6,
    '07:00',
    '09:00'
  ],
  [
    6,
    'INGENIERIA DE SOFTWARE II',
    'ING. RICARDO DANIEL GONZALEZ GOMEZ',
    3,
    '07:00',
    '09:00',
    5,
    '07:00',
    '09:00'
  ],
  [
    6,
    'PROCESAMIENTO DE IMÁGENES DIGITALES',
    'DRA. MUÑOZ JIMENEZ VIANNEY',
    2,
    '09:00',
    '11:00',
    4,
    '09:00',
    '11:00'
  ],
  [
    6,
    'PROCESAMIENTO DE IMÁGENES DIGITALES',
    'M. EN A.T.I. LEDEZMA FUENTES LUIS ENRIQUE',
    2,
    '16:30',
    '18:30',
    4,
    '16:30',
    '18:30'
  ],
  [
    6,
    'PROCESAMIENTO DE IMÁGENES DIGITALES',
    'DR. MONTES VENEGAS HECTOR ALEJANDRO',
    2,
    '11:00',
    '13:00',
    4,
    '11:00',
    '13:00'
  ],
  [
    6,
    'PROTOCOLOS DE COMUNICACIÓN DE DATOS',
    'DR. ROMERO HUERTAS MARCELO',
    4,
    '07:00',
    '09:00',
    6,
    '07:00',
    '09:00'
  ],
  [
    6,
    'PROTOCOLOS DE COMUNICACIÓN DE DATOS',
    'DR. ALVAREZ LOBATO JOSE ANTONIO',
    3,
    '07:00',
    '09:00',
    5,
    '09:00',
    '11:00'
  ],
  [
    6,
    'SISTEMAS ANALOGICOS',
    'ING. VARGAS PEÑA MARCELA MARGARITA',
    2,
    '15:00',
    '17:00',
    6,
    '09:00',
    '11:00'
  ],
  [
    6,
    'SISTEMAS ANALOGICOS',
    'DR. GARCIA BENITEZ GERMAN',
    1,
    '15:00',
    '17:00',
    2,
    '11:00',
    '13:00'
  ],
  [
    7,
    'ADMINISTRACION DE PROYECTOS INFORMATICOS',
    'M. EN S.E. PEREZ MARTINEZ GUILLERMINA',
    2,
    '07:00',
    '09:00',
    4,
    '07:00',
    '09:00'
  ],
  [
    7,
    'ADMINISTRACION DE PROYECTOS INFORMATICOS',
    'DRA. ALBARRAN TRUJILLO SILVIA EDITH',
    1,
    '09:00',
    '11:00',
    3,
    '09:00',
    '11:00'
  ],
  [
    7,
    'ADMINISTRACION DE PROYECTOS INFORMATICOS',
    'DRA. VILCHIS TORRES ROSENDA IVETT',
    1,
    '11:00',
    '13:00',
    3,
    '11:00',
    '13:00'
  ],
  [
    7,
    'ARQUITECTURA DE REDES',
    'ING. REYES PEREZ SERGIO JONATAN',
    3,
    '19:00',
    '21:00',
    6,
    '09:00',
    '11:00'
  ],
  [
    7,
    'ARQUITECTURA DE REDES',
    'ING. LUGO AVILA ALVARO ALFONSO',
    3,
    '19:00',
    '21:00',
    5,
    '17:00',
    '19:00'
  ],
  [
    7,
    'ARQUITECTURA DE REDES',
    'M. EN A. SANCHEZ HERRERA JUAN',
    2,
    '15:00',
    '17:00',
    4,
    '15:00',
    '17:00'
  ],
  [
    7,
    'CIENCIA DE LOS DATOS',
    'M. EN A.T.I. LEDEZMA FUENTES LUIS ENRIQUE',
    1,
    '18:30',
    '20:30',
    6,
    '07:00',
    '09:00'
  ],
  [
    7,
    'CIENCIA DE LOS DATOS',
    'M. EN C.I. FRANCISCO VALENCIA IVAN',
    3,
    '13:00',
    '15:00',
    5,
    '17:00',
    '19:00'
  ],
  [
    7,
    'GRAFICACION COMPUTACIONAL',
    'DR. REBOLLAR CASTELAN FERNANDO',
    3,
    '13:00',
    '15:00',
    5,
    '13:00',
    '15:00'
  ],
  [
    7,
    'GRAFICACION COMPUTACIONAL',
    'DR. HERNANDEZ SERVIN JOSE ANTONIO',
    2,
    '11:00',
    '13:00',
    4,
    '11:00',
    '13:00'
  ],
  [
    7,
    'GRAFICACION COMPUTACIONAL',
    'DR. REBOLLAR CASTELAN FERNANDO',
    3,
    '15:00',
    '17:00',
    5,
    '15:00',
    '17:00'
  ],
  [
    7,
    'ROBOTICA',
    'M. EN C.I. MONTAÑO SERRANO VICTOR MANUEL',
    1,
    '07:00',
    '09:00',
    3,
    '07:00',
    '09:00'
  ],
  [
    7,
    'ROBOTICA',
    'DR. GARCIA GARCIA JAIME',
    2,
    '13:00',
    '15:00',
    4,
    '13:00',
    '15:00'
  ],
  [
    7,
    'SISTEMAS DIGITALES',
    'M. EN C.C. MATADAMAS GOMEZ JUAN CARLOS',
    2,
    '07:00',
    '09:00',
    4,
    '07:00',
    '09:00'
  ],
  [
    7,
    'SISTEMAS DIGITALES',
    'M. EN C.S.E LEBARIO MENCHACA JUAN',
    1,
    '07:00',
    '09:00',
    3,
    '07:00',
    '09:00'
  ],
  [
    7,
    'SISTEMAS OPERATIVOS',
    'ING. TORRES AGUILAR HECTOR',
    2,
    '09:00',
    '11:00',
    5,
    '09:00',
    '11:00'
  ],
  [
    7,
    'SISTEMAS OPERATIVOS',
    'DR. LOPEZ MEDINA MARCO ANTONIO',
    2,
    '07:00',
    '09:00',
    4,
    '07:00',
    '09:00'
  ],
  [
    7,
    'SISTEMAS OPERATIVOS',
    'ING. GRANADOS FLORES EVERARDO',
    3,
    '09:00',
    '11:00',
    6,
    '09:00',
    '11:00'
  ],
  [
    8,
    'SISTEMAS EMBEBIDOS',
    'M. EN DOC. PEREZ CLAVEL BENJAMIN',
    1,
    '13:00',
    '15:00',
    3,
    '13:00',
    '15:00'
  ],
  [
    8,
    'SISTEMAS EMBEBIDOS',
    'DR. GARCIA GARCIA JAIME',
    5,
    '13:00',
    '15:00',
    6,
    '09:00',
    '11:00'
  ],
  [
    8,
    'SEGURIDAD DE LA INFORMACION',
    'ING. HERNANDEZ ARRIAGA ALEJANDRO',
    1,
    '07:00',
    '09:00',
    5,
    '07:00',
    '09:00'
  ],
  [
    8,
    'SEGURIDAD DE LA INFORMACION',
    'M. EN T.I. ESCOBAR GONZALEZ JUAN CARLOS',
    1,
    '18:00',
    '20:00',
    3,
    '18:00',
    '20:00'
  ],
  [
    8,
    'SEGURIDAD DE LA INFORMACION',
    'M. EN S.INF CUELLAR ORDAZ OSCAR EDUARDO',
    5,
    '18:30',
    '20:30',
    6,
    '11:30',
    '13:30'
  ],
  [
    8,
    'GESTION DE PROYECTOS DE INVESTIGACION',
    'M. EN P.E.ED. MUNGUIA CEDILLO NATALIA CECILIA',
    2,
    '13:00',
    '15:00',
    4,
    '13:00',
    '15:00'
  ],
  [
    8,
    'GESTION DE PROYECTOS DE INVESTIGACION',
    'M. EN A. ED. FARFAN BECERRIL LETICIA',
    1,
    '15:00',
    '17:00',
    3,
    '15:00',
    '17:00'
  ],
  [
    8,
    'TECNOLOGIAS COMPUTACIONALES I',
    'DR. HERNANDEZ SERVIN JOSE ANTONIO',
    1,
    '11:00',
    '13:00',
    5,
    '11:00',
    '13:00'
  ],
  [
    8,
    'TECNOLOGIAS COMPUTACIONALES I',
    'M. EN C. VALDOVINOS CHACON GONZALO',
    3,
    '11:00',
    '13:00',
    6,
    '07:00',
    '09:00'
  ],
  [
    8,
    'TECNOLOGIAS COMPUTACIONALES I',
    'ING. SARABIA ORTIZ VICTOR',
    1,
    '09:00',
    '11:00',
    3,
    '09:00',
    '11:00'
  ],
  [
    8,
    'INTEGRATIVA PROFESIONAL',
    'DRA. MONDRAGON IXTLAHUAC MONICA MARINA',
    1,
    '17:00',
    '20:00'
  ],
  [
    8,
    'INTEGRATIVA PROFESIONAL',
    'DRA. VILCHIS TORRES ROSENDA IVETT',
    1,
    '17:00',
    '20:00'
  ],
  [
    8,
    'INTEGRATIVA PROFESIONAL',
    'M. EN A. MEJIA CARBAJAL JOSE FRANCISCO',
    3,
    '07:00',
    '09:00'
  ],
  [
    8,
    'ETICA PROFESIONAL Y SUSTENTABILIDAD',
    'DRA. EN H. E. TOVAR SOTO HEMELINA',
    2,
    '17:00',
    '19:00',
    6,
    '07:00',
    '09:00'
  ],
  [
    8,
    'ETICA PROFESIONAL Y SUSTENTABILIDAD',
    'M. EN ED. RODRIGUEZ MARTINEZ LETICIA PERLA',
    1,
    '09:00',
    '11:00',
    3,
    '09:00',
    '11:00'
  ],
  [
    9,
    'PROYECTO INTEGRAL DE COMUNICACIÓN DE DATOS',
    'M. EN T.I. ESCOBAR GONZALEZ JUAN CARLOS',
    2,
    '18:00',
    '20:00',
    4,
    '18:00',
    '20:00'
  ],
  [
    9,
    'PROYECTO INTEGRAL DE COMUNICACIÓN DE DATOS',
    'ING. HERNANDEZ ARRIAGA ALEJANDRO',
    2,
    '07:00',
    '09:00',
    4,
    '07:00',
    '09:00'
  ],
  [
    9,
    'PROYECTO INTEGRAL DE INGENIERIA DE SOFTWARE',
    'DR. EN ED. MICHEL RODRIGUEZ HUGO HIRAM',
    1,
    '07:00',
    '09:00',
    3,
    '07:00',
    '09:00'
  ],
  [
    9,
    'PROYECTO INTEGRAL DE INGENIERIA DE SOFTWARE',
    'DRA. EN C.ED. CAMACHO MARINO MARIA MANUELA',
    1,
    '18:00',
    '20:00',
    3,
    '18:00',
    '20:00'
  ],
  [
    9,
    'TECNOLOGIAS COMPUTACIONALES II',
    'M. EN A.E. Y G. OROZCO GARDUÑO BEATRIZ',
    3,
    '07:00',
    '09:00',
    5,
    '09:00',
    '11:00'
  ],
  [
    9,
    'TECNOLOGIAS COMPUTACIONALES II',
    'ING. AVILES ZUÑIGA DOLORES MONICA',
    1,
    '07:00',
    '09:00',
    4,
    '07:00',
    '09:00'
  ],
  [10, 'PRACTICA PROFESIONAL', 'ING. LEYVA PELAEZ CAROL', 5, '14:00', '16:00'],
  [
    10,
    'PRACTICA PROFESIONAL',
    'ING. GONZALEZ MIRELES CINTIA',
    3,
    '09:00',
    '11:00'
  ]
];

const d = [
  [1, "M1", "T1", 1, "9:00", "11:00", 3, "9:00", "11:00"],
  [2, "M2", "T2", 3, "9:00", "11:00", 5, "9:00", "11:00"]
];

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const SimplePage(),
      routes: {
        "/filters": (context) => const FiltersView(careerSchedule: dataExample),
        "/calendar": (context) => Calendar(),
      },
      initialRoute: "/filters",
    );
  }
}

class SimplePage extends StatelessWidget {
  const SimplePage({super.key});
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: FiltersView(careerSchedule: dataExample),
    );
  }
}


//Documentation
//Create tests 
//Redo calendar view