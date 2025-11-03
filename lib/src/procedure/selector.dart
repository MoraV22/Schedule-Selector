// ignore_for_file: avoid_print
import 'utils.dart';
import 'weights.dart';

/// Schedule selection algorithms and conflict detection utilities.
///
/// This module provides the core algorithms for intelligent subject selection,
/// including weighted random selection, conflict validation, and constraint
/// checking for academic schedule generation.

/// Diagnostic function to check and report schedule conflicts.
///
/// Analyzes a complete schedule to identify and report:
/// - Duplicate subjects (same subject with different teachers)
/// - Time conflicts (overlapping schedules)
///
/// This function is primarily used for debugging and validation during
/// development and testing phases.
///
/// ## Parameters
/// - `schedule`: List of selected subjects to analyze
///
/// ## Output
/// Prints conflict reports to console for debugging purposes.
///
/// ## Example
/// ```dart
/// var schedule = [
///   [1, "Math", "Prof. A", 2, "9:00", "11:00"],
///   [1, "Math", "Prof. B", 2, "10:00", "12:00"]
/// ];
/// checkMethods(schedule); // Prints overlap and duplicate warnings
/// ```
void checkMethods(List<List<dynamic>> schedule) {
  for (var subject1 in schedule) {
    for (var subject2 in schedule) {
      // Skip if the subjects are the same
      if (subject1 == subject2) {
        continue;
      }

      // Check if it's the same subject
      if (sameSubjectCheck(subject1, subject2)) {
        print(
            "La materia ${subject1[1]} la imparten:\n${subject1[2]}\n${subject2[2]}\n");
      }

      // Check if the subjects overlap
      if (overlappingCheck(subject1, subject2)) {
        print(
            "La materia: ${subject1[1]} con ${subject1[2]} se traslapa con\nla materia ${subject2[1]} con ${subject2[2]}\n");
      }
    }
  }
}

List<List<dynamic>> weightedRandomSelection(
  List<List<dynamic>> careerSchedule,
  int numSelectedSubjects,
  List<int> weights,
  List<dynamic> subjectsSelected,
  List<int> semesters,
  List<dynamic> subjectsBanned,
  List<List<dynamic>> fixedClasses,
) {
  List<List<dynamic>> classes = fixedClasses;
  // Using a Set for faster "contains" checks.
  Set<dynamic> bannsContainer = {};
  const int maxAttempts = 1000; // Limit to prevent infinite loops.

  // Process preselected classes first.
  for (var subject in subjectsSelected) {
    int attempts = 0;
    bool found = false;
    // Loop until we find a valid candidate for the preselected subject.
    while (!found && attempts < maxAttempts) {
      attempts++;
      int index = maxWeightSubject(weights, careerSchedule, subject[1]);
      List<dynamic> candidate = careerSchedule[index];
      // Check if candidate is valid and not already banned or is not selectable
      if (checkSubject(classes, candidate, semesters) &&
          !bannsContainer.contains(candidate)) {
        classes.add(candidate);
        bannsContainer.add(candidate);
        found = true;
        weights[index] = -1;
        // Mark this every candidate as checked
      } else {
        bannsContainer.add(candidate);
        weights[index] = -1;
      }
    }
    // If no valid candidate was found, consider how to handle it:
    if (!found) {
      print(
          "Warning: Unable to select a valid preselected subject for ${subject[1]} after many attempts.");
      // Optionally, you can decide to break out or continue.
      //
      //
    }
  }

  // Reset attempts for the random selection loop.
  int attempts = 0;
  while (classes.length < numSelectedSubjects && attempts < maxAttempts) {
    attempts++;
    int index = randomWeightedSelection(weights);

    if (index == -1) {
      return classes; // No more valid candidates available.
    }
    var subject = careerSchedule[index];

    if (checkIfBanned(subjectsBanned, subject)) {
      weights[index] = -1; // Mark as checked
      continue; // Skip to the next iteration if banned
    }

    bool isBanned = false;
    for (var bannedSubject in bannsContainer) {
      if (bannedSubject[1] == subject[1]) {
        isBanned = true;
        break;
      }
    }
    if (isBanned) {
      weights[index] = -1; // Mark as checked
      continue; // Skip to the next iteration if banned
    }

    if (checkSubject(classes, subject, semesters) &&
        !bannsContainer.contains(subject)) {
      classes.add(subject);
    }
    bannsContainer.add(subject);
    weights[index] = -1;
  }

  // Optionally, if attempts reached maxAttempts and size wasn't reached,
  // you could either return what you've got or throw an error.
  //
  //
  if (classes.length < numSelectedSubjects) {
    print(
        "Warning: Could only select ${classes.length} classes out of $numSelectedSubjects.");
  }

  return classes;
}

List<List<dynamic>> tabuSelector(
  List<List<dynamic>> careerSchedule,
  int numSelectedSubjects,
  List<int> weights,
  List<dynamic> subjectsSelected,
  List<int> semesters,
) {
  List<List<dynamic>> classes = [];
  // Implement tabu search logic here
  return classes;
}

void main() {
  const careerSchedule = [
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
    [
      10,
      'PRACTICA PROFESIONAL',
      'ING. LEYVA PELAEZ CAROL',
      5,
      '14:00',
      '16:00'
    ],
    [
      10,
      'PRACTICA PROFESIONAL',
      'ING. GONZALEZ MIRELES CINTIA',
      3,
      '09:00',
      '11:00'
    ]
  ];

  const semesters = [3, 4, 5, 6, 7, 8, 9, 10];
  Map<String, List<String>> teachersSelected = {};
  Map<String, List<String>> teachersDeSelected = {};
  var preferedDays = List.filled(6, true);
  const startHour = "11:00";
  const endHour = "17:00";

  var weights = calculateWeights(careerSchedule, startHour, endHour, semesters,
      teachersSelected, teachersDeSelected, preferedDays);
  print("Weights");
  List<dynamic> subjectsSelected = [
    [3, "PARADIGMAS DE PROGRAMACION I"],
    [4, "BASES DE DATOS II"],
    [5, "CIRCUITOS ELECTRONICOS Y ELECTRICOS"],
    [6, "COMPILADORES"],
  ];

  List<dynamic> subjectsBanned = [
    [4, "ARQUITECTURA DE COMPUTADORAS"],
    [5, "INGENIERIA DE SOFTWARE I"],
    [6, "PROCESAMIENTO DE IMÁGENES DIGITALES"],
    [7, "SISTEMAS ANALOGICOS"],
    [8, "SISTEMAS EMBEBIDOS"],
  ];
  var weight2 = weights.toList();
  //var classes = firtsNeighbor(careerSchedule, 8, semesters, subjectsSelected);
  //print("Classes");
  //var finalClasses = fromArrayToList(classes, careerSchedule);

  var finalClasses = weightedRandomSelection(careerSchedule, 8, weights,
      subjectsSelected, semesters, subjectsBanned, []);
  print("Selected classes:");
  for (var subject in finalClasses) {
    print("${subject[1]} with ${subject[2]}");
  }
  var note = fitness(finalClasses, weight2, careerSchedule);
  print("\nThe note for this schedule is: $note");
}

//final max note =143
