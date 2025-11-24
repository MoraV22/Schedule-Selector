import 'package:flutter/material.dart';
import 'package:schedule_selector/src/procedure/parse.dart';
import 'package:schedule_selector/src/procedure/utils.dart';
import 'package:schedule_selector/src/components/filters_component.dart';
import 'package:schedule_selector/src/data/join.dart';

/// A comprehensive view for setting up schedule preferences and constraints.
///
/// The `FiltersView` widget provides a user-friendly interface for configuring
/// schedule generation parameters including time preferences, subject selection,
/// teacher preferences, and semester constraints.
///
/// ## Features
///
/// - **Career Selection**: Choose from available academic programs
/// - **Dynamic Data Loading**: Fetches schedule data from API based on career
/// - **Entry Period Selection**: Choose semester/year of entry
/// - **Time Range Configuration**: Set preferred daily study hours (7:00 AM - 9:00 PM)
/// - **Day Preferences**: Select preferred days of the week for classes
/// - **Subject Count Control**: Specify number of subjects per semester
/// - **Semester Filtering**: Choose which semesters to include
/// - **Subject Management**: Include/exclude specific subjects
/// - **Teacher Preferences**: Select preferred or non-preferred teachers per subject
/// - **Form Validation**: Comprehensive validation with user-friendly error messages
/// - **Real-time Updates**: Immediate UI feedback for user actions
/// ## Workflow
///
/// 1. **Select Career**: User chooses their academic program
/// 2. **Load Data**: System fetches available subjects from API
/// 3. **Configure Period**: User selects entry semester/year
/// 4. **Set Preferences**: Configure time ranges, days, and subject count
/// 5. **Filter Semesters**: Select which semesters to include
/// 6. **Manage Subjects**: Include/exclude specific subjects and teachers
/// 7. **Validate & Submit**: System validates and generates schedule
///
/// ## Validation Rules
///
/// - Career must be selected
/// - Entry period must be specified
/// - At least one semester must be selected
/// - Selected subjects cannot exceed the specified subject count
/// - All required fields must be completed before submission
///
/// ## State Management
///
/// The widget maintains complex state including:
/// - Filter settings (time range, days, subject count)
/// - Subject selections and exclusions
/// - Teacher preferences per subject
/// - Semester availability and selection
/// - Form validation status
class FiltersView extends StatefulWidget {
  const FiltersView({
    super.key,
    this.onNavigateCalendar,
    this.onNavigateTutorInterface,
  });

  /// Optional callback invoked when navigating to the calendar view.
  ///
  /// If not provided, the widget will use `Navigator.pushNamed('/calendar')`.
  final VoidCallback? onNavigateCalendar;

  /// Optional callback invoked when navigating back to the tutor interface.
  ///
  final VoidCallback? onNavigateTutorInterface;

  @override
  State<FiltersView> createState() => _FiltersViewState();
}

/// State management for the FiltersView widget.
///
/// Handles all user interactions, data loading, validation, and
/// communication with the Parse singleton for schedule generation.
class _FiltersViewState extends State<FiltersView> {
  /// Form key for validation and form state management.
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  /// Flag indicating whether filters have been successfully submitted.
  bool filtersSubmitted = false;

  /// Selected time range for daily classes (in hours, 24-hour format).
  ///
  /// Default: 7:00 AM to 9:00 PM
  RangeValues selectedHoursRange = const RangeValues(7, 21);

  /// Maximum number of subjects to include in the schedule.
  ///
  /// Default: 6 subjects
  int numSelectedSubjects = 6;

  /// Day preferences for classes [Mon, Tue, Wed, Thu, Fri, Sat].
  ///
  /// `true` indicates the day is preferred. Default: all days preferred.
  List<bool> preferedDays = List.filled(6, true);

  /// Selected entry period (e.g., "2024-1", "2024-2").
  String? selectedPeriod;

  /// Subjects organized by semester based on selected period.
  ///
  /// Each entry contains [semester, subject_name] pairs.
  List<List<dynamic>> subjectsBySemester = [];

  /// List of subjects explicitly included by the user.
  ///
  /// Format: [[semester, subject_name], ...]
  List<dynamic> subjectsSelected = [];

  /// List of subjects explicitly excluded by the user.
  ///
  /// Format: [[semester, subject_name], ...]
  List<dynamic> subjectsBanned = [];

  /// Boolean array indicating which semesters are selected (1-10).
  List<bool> semestersChecked = List.filled(10, false);

  /// Map tracking expansion state of semester sections in the UI.
  Map<int, bool> semesterExpanded = {};

  /// List of available semester numbers based on entry period.
  List<int> semesters = [];

  /// Map of subject names to their available teachers.
  ///
  /// Populated dynamically when a subject is selected.
  Map<String, List<String>> teachers = {};

  /// Map of subject names to lists of preferred teachers.
  ///
  /// Example: `{"Mathematics": ["Dr. Smith", "Prof. Jones"]}`
  Map<String, List<String>> teachersSelected = {};

  /// Map of subject names to lists of non-preferred teachers.
  ///
  /// Example: `{"Physics": ["Dr. Brown"]}`
  Map<String, List<String>> teachersDeSelected = {};

  /// Complete career schedule data loaded from API.
  ///
  /// Format: [semester, subject, teacher, day1, start1, end1, ...]
  List<List<dynamic>> careerSchedule = [];

  /// Map of career abbreviations to their database IDs.
  ///
  /// Example: `{"ICO": 6, "IEL": 7}`
  Map<String, int> careerId = {"ICO": 6, "IEL": 7};

  /// Currently selected career ID, or null if none selected.
  int? career;

  /// Flag indicating whether career data is being loaded from API.
  bool isLoadingCareer = false;

  @override
  void initState() {
    super.initState();
  }

  /// Loads and organizes subjects based on the selected entry period.
  ///
  /// This method:
  /// 1. Validates that a period has been selected
  /// 2. Sets the period in the Parse singleton
  /// 3. Calculates available semesters based on entry period
  /// 4. Retrieves and organizes subjects by semester
  /// 5. Updates UI state with the new data
  ///
  /// Called when:
  /// - User selects an entry period from the dropdown
  void loadSubjects() {
    final parse = Parse();
    if (selectedPeriod == null) return;
    parse.setPeriod(selectedPeriod!);
    parse.setCareerSchedule(careerSchedule);
    final sems = semesterRange(selectedPeriod!);
    final bySem = parse.getSubjectsXSemesters();
    setState(() {
      semesters = sems;
      semestersChecked = checkSemesters(semesters);
      subjectsBySemester = bySem;
      semesterExpanded = {for (var sem in sems) sem: false};
    });
  }

  /// Finds and caches all teachers for a specific subject.
  ///
  /// Searches through the career schedule to find all teachers who teach
  /// the given subject. Results are cached to avoid redundant lookups.
  ///
  /// Parameters:
  /// - [subjectName]: The name of the subject to search for
  ///
  /// Side effects:
  /// - Initializes empty teacher preference lists for the subject
  /// - Caches teacher list in the [teachers] map
  void findTeachers(String subjectName) {
    if (teachers.containsKey(subjectName)) {
      return;
    } else {
      final parse = Parse();
      teachers[subjectName] =
          parse.getTeachersXSubject(subjectName, careerSchedule);
    }
  }

  /// Applies all filter settings and prepares for schedule generation.
  ///
  /// This method:
  /// 1. Converts time range to string format ("HH:MM")
  /// 2. Marks filters as submitted
  /// 3. Adds subjects from unselected semesters to banned list
  /// 4. Initializes Parse singleton with all filter parameters
  /// 5. Triggers initial schedule generation
  ///
  /// Called when:
  /// - User clicks the confirm button and validation passes
  ///
  /// Updates the Parse singleton with:
  /// - Time range preferences
  /// - Subject count limit
  /// - Selected and banned subjects
  /// - Teacher preferences
  /// - Day preferences
  void setFilters() {
    final startHour = fromDoubleToStringTime(selectedHoursRange.start);
    final endHour = fromDoubleToStringTime(selectedHoursRange.end);
    filtersSubmitted = true;
    for (var subjectDetails in careerSchedule) {
      int semester = subjectDetails[0];
      if (semestersChecked[semester - 1] == false) {
        var subject = [subjectDetails[0], subjectDetails[1]];
        removeListFromList(subjectsSelected, subject);
        subjectsBanned.add(subject);
      }
    }
    final parser = Parse.withParameters(
        startHour,
        endHour,
        numSelectedSubjects,
        subjectsSelected,
        teachersSelected,
        teachersDeSelected,
        preferedDays,
        subjectsBanned,
        filtersSubmitted);
    parser.setCells();
  }

  /// Validates form data and navigates to calendar on success.
  ///
  /// This method performs comprehensive validation:
  /// 1. **Form Validation**: Checks all form fields are valid
  /// 2. **Period Check**: Ensures entry period is selected
  /// 3. **Semester Check**: Verifies at least one semester is selected
  /// 4. **Subject Count Check**: Confirms selected subjects don't exceed limit
  ///
  /// On validation success:
  /// - Applies all filter settings via `setFilters()`
  /// - Shows success message
  /// - Navigates to calendar view
  ///
  /// On validation failure:
  /// - Shows specific error message via SnackBar
  /// - Prevents navigation
  ///
  /// Error messages:
  /// - "Debes seleccionar un periodo de ingreso" - No period selected
  /// - "Debes seleccionar al menos un semestre admisible" - No semesters selected
  /// - "Has seleccionado más materias de las que quieres tomar" - Too many subjects
  void _onConfirm() {
    if (formKey.currentState!.validate()) {
      if (selectedPeriod == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Debes seleccionar un periodo de ingreso',
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.redAccent,
            margin: EdgeInsets.all(16),
          ),
        );
        return;
      } else if (!semestersChecked.any((bool checked) => checked) == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Debes seleccionar al menos un semestre admisible',
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.redAccent,
            margin: EdgeInsets.all(16),
          ),
        );
        return;
      } else if (subjectsSelected.length > numSelectedSubjects) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Has seleccionado más materias de las que quieres tomar',
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.redAccent,
            margin: EdgeInsets.all(16),
          ),
        );
        return;
      }
      setFilters();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Filtros seleccionados correctamente'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.blueAccent,
          margin: EdgeInsets.all(16),
        ),
      );
      goCalendar();
    }
  }

  /// Navigates to the calendar view if filters have been submitted.
  ///
  /// Uses the provided callback if available, otherwise uses named routing.
  ///
  /// Precondition: [filtersSubmitted] must be true
  void goCalendar() {
    if (filtersSubmitted) {
      if (widget.onNavigateCalendar != null) {
        widget.onNavigateCalendar!();
      } else {
        Navigator.of(context).pushNamed('/calendar');
      }
    }
  }

  /// Navigates back to the tutor interface view.
  ///
  /// Uses the provided callback if available, otherwise uses named routing.
  void goTutorInterface() {
    if (widget.onNavigateTutorInterface != null) {
      widget.onNavigateTutorInterface!();
    } else {
      Navigator.of(context).pushNamed('/tutor');
    }
  }

  /// Asynchronously loads career schedule data from the API.
  ///
  /// This method:
  /// 1. Sets loading state to true
  /// 2. Fetches schedule data using the provided career ID
  /// 3. Updates [careerSchedule] with the fetched data
  /// 4. Handles errors with user-friendly messages
  /// 5. Sets loading state to false
  ///
  /// Parameters:
  /// - [careerId]: The database ID of the career to load
  ///
  /// Side effects:
  /// - Updates [isLoadingCareer] during operation
  /// - Shows error SnackBar on failure
  /// - Updates [careerSchedule] on success
  ///
  /// Error handling:
  /// - Catches and displays API errors
  /// - Safely handles widget disposal during async operation
  Future<void> loadCareerSchedule(int careerId) async {
    setState(() => isLoadingCareer = true);
    try {
      final schedule = await getSchedule(careerId.toString());
      if (mounted) {
        setState(() {
          careerSchedule = schedule;
          isLoadingCareer = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => isLoadingCareer = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al cargar horarios: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Column(children: [
      const CustomAppBar(title: 'Configuración de Filtros'),
      // Body with gradient and form
      Expanded(
          child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blueAccent.withOpacity(0.3), Colors.white],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                  child: Form(
                      key: formKey,
                      child: Card(
                          elevation: 12,
                          shadowColor: Colors.blueAccent.withOpacity(0.2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SectionTitle(
                                    text: '¿En qué carrera estás?'),
                                const SizedBox(height: 16),
                                if (isLoadingCareer)
                                  Center(
                                    child: Container(
                                      margin: const EdgeInsets.symmetric(
                                          vertical: 24),
                                      padding: const EdgeInsets.all(32),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(16),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.deepPurple
                                                .withOpacity(0.1),
                                            blurRadius: 20,
                                            offset: const Offset(0, 10),
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          SizedBox(
                                            width: 60,
                                            height: 60,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 5,
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                Colors.deepPurple.shade400,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 20),
                                          Text(
                                            'Cargando materias...',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.deepPurple.shade700,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            'Esto puede tardar unos momentos',
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: Colors.grey.shade600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                else
                                  Wrap(
                                    spacing: 16,
                                    runSpacing: 16,
                                    alignment: WrapAlignment.center,
                                    children: careerId.entries.map((entry) {
                                      final isSelected = career == entry.value;
                                      return AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 300),
                                        curve: Curves.easeInOut,
                                        child: Material(
                                          elevation: isSelected ? 8 : 2,
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          shadowColor: isSelected
                                              ? Colors.deepPurple
                                                  .withOpacity(0.4)
                                              : Colors.black.withOpacity(0.1),
                                          child: InkWell(
                                            onTap: () {
                                              if (career != entry.value) {
                                                setState(() {
                                                  career = entry.value;
                                                });
                                                loadCareerSchedule(entry.value);
                                              }
                                            },
                                            borderRadius:
                                                BorderRadius.circular(16),
                                            splashColor: Colors.deepPurple
                                                .withOpacity(0.2),
                                            highlightColor: Colors.deepPurple
                                                .withOpacity(0.1),
                                            child: Container(
                                              constraints: const BoxConstraints(
                                                minWidth: 160,
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 28,
                                                vertical: 20,
                                              ),
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(16),
                                                gradient: isSelected
                                                    ? LinearGradient(
                                                        colors: [
                                                          Colors.deepPurple
                                                              .shade400,
                                                          Colors.deepPurple
                                                              .shade700,
                                                        ],
                                                        begin:
                                                            Alignment.topLeft,
                                                        end: Alignment
                                                            .bottomRight,
                                                      )
                                                    : LinearGradient(
                                                        colors: [
                                                          Colors.white,
                                                          Colors.grey.shade50,
                                                        ],
                                                        begin:
                                                            Alignment.topLeft,
                                                        end: Alignment
                                                            .bottomRight,
                                                      ),
                                                border: Border.all(
                                                  color: isSelected
                                                      ? Colors
                                                          .deepPurple.shade800
                                                      : Colors.grey.shade300,
                                                  width: isSelected ? 2.5 : 1.5,
                                                ),
                                              ),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.all(
                                                            12),
                                                    decoration: BoxDecoration(
                                                      color: isSelected
                                                          ? Colors.white
                                                              .withOpacity(0.2)
                                                          : Colors.deepPurple
                                                              .withOpacity(0.1),
                                                      shape: BoxShape.circle,
                                                    ),
                                                    child: Icon(
                                                      Icons.school_rounded,
                                                      color: isSelected
                                                          ? Colors.white
                                                          : Colors.deepPurple
                                                              .shade700,
                                                      size: 32,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 12),
                                                  Text(
                                                    entry.key,
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                      fontSize: 18,
                                                      fontWeight: isSelected
                                                          ? FontWeight.bold
                                                          : FontWeight.w600,
                                                      color: isSelected
                                                          ? Colors.white
                                                          : Colors.black87,
                                                      letterSpacing: 0.5,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    isSelected
                                                        ? 'Seleccionado'
                                                        : 'Toca para seleccionar',
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                      color: isSelected
                                                          ? Colors.white
                                                              .withOpacity(0.9)
                                                          : Colors
                                                              .grey.shade600,
                                                    ),
                                                  ),
                                                  if (isSelected) ...[
                                                    const SizedBox(height: 8),
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 8,
                                                        vertical: 4,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: Colors.white
                                                            .withOpacity(0.2),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(12),
                                                      ),
                                                      child: const Row(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        children: [
                                                          Icon(
                                                            Icons
                                                                .check_circle_rounded,
                                                            color: Colors.white,
                                                            size: 16,
                                                          ),
                                                          SizedBox(width: 4),
                                                          Text(
                                                            'Activo',
                                                            style: TextStyle(
                                                              color:
                                                                  Colors.white,
                                                              fontSize: 11,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                career == null
                                    ? const Padding(
                                        padding: EdgeInsets.only(top: 16.0),
                                        child: Text(
                                          'Selecciona una carrera para cargar las materias disponibles.',
                                          style: TextStyle(
                                            color: Colors.redAccent,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      )
                                    : Column(
                                        children: [
                                          const SizedBox(height: 32),
                                          const SectionTitle(
                                              text:
                                                  '¿En qué periodo ingresaste?'),
                                          const SizedBox(height: 12),
                                          PeriodDropdown(
                                            selectedPeriod: selectedPeriod,
                                            placeholder:
                                                'Selecciona tu periodo de ingreso',
                                            onChanged: (value) {
                                              setState(() {
                                                selectedPeriod = value;
                                                loadSubjects();
                                              });
                                            },
                                          ),
                                          const SizedBox(height: 32),
                                          const SectionTitle(
                                            text:
                                                'Selecciona tu rango de horario deseado (7:00 a 21:00):',
                                          ),
                                          const SizedBox(height: 12),
                                          HoursSlideBar(
                                              context: context,
                                              selectedHourRange:
                                                  selectedHoursRange,
                                              formatTime: formatTime,
                                              onChange: (RangeValues values) {
                                                setState(() {
                                                  selectedHoursRange = values;
                                                });
                                              }),
                                          const SizedBox(height: 32),
                                          const SectionTitle(
                                            text:
                                                'Selecciona los días de la semana que prefieres:',
                                          ),
                                          const SizedBox(height: 12),
                                          ListChips(
                                              checkList: preferedDays,
                                              labels: const [
                                                "Lunes",
                                                "Martes",
                                                "Miércoles",
                                                "Jueves",
                                                "Viernes",
                                                "Sábado"
                                              ],
                                              onChanged: (selected, index) {
                                                setState(() {
                                                  preferedDays[index] =
                                                      selected;
                                                });
                                              }),
                                          const SizedBox(height: 32),
                                          const SectionTitle(
                                            text:
                                                '¿Cuántas materias quieres tener este semestre?',
                                          ),
                                          const SizedBox(height: 12),
                                          SubjectsQuantityDropdown(
                                              numSelectedSubjects:
                                                  numSelectedSubjects,
                                              subjectsSelected:
                                                  subjectsSelected,
                                              onChanged: (value) {
                                                setState(() {
                                                  numSelectedSubjects =
                                                      int.parse(value!);
                                                });
                                              }),
                                          const SizedBox(height: 32),
                                          const SectionTitle(
                                              text:
                                                  "¿De qué semestres quieres seleccionar materias?"),
                                          const SizedBox(height: 12),
                                          ListChips(
                                              checkList: semestersChecked,
                                              onChanged: (selected, index) {
                                                setState(() {
                                                  if (!semesters
                                                      .contains(index + 1)) {
                                                    ScaffoldMessenger.of(
                                                            context)
                                                        .showSnackBar(
                                                      SnackBar(
                                                        content: Text(
                                                          'El semestre ${index + 1} no es admisible para el periodo seleccionado.',
                                                        ),
                                                        behavior:
                                                            SnackBarBehavior
                                                                .floating,
                                                        backgroundColor:
                                                            Colors.redAccent,
                                                        margin: const EdgeInsets
                                                            .all(16),
                                                      ),
                                                    );
                                                    return;
                                                  }
                                                  semestersChecked[index] =
                                                      selected;
                                                });
                                              },
                                              labels: const [
                                                "1°",
                                                "2°",
                                                "3°",
                                                "4°",
                                                "5°",
                                                "6°",
                                                "7°",
                                                "8°",
                                                "9°",
                                                "10°"
                                              ]),
                                          const SizedBox(height: 32),
                                          SubjectsMenuSection(
                                            selectedPeriod: selectedPeriod,
                                            subjectsBySemester:
                                                subjectsBySemester,
                                            semesters: semesters,
                                            semestersChecked: semestersChecked,
                                            semesterExpanded: semesterExpanded,
                                            subjectsSelected: subjectsSelected,
                                            subjectsBanned: subjectsBanned,
                                            teachers: teachers,
                                            teachersSelected: teachersSelected,
                                            teachersDeSelected:
                                                teachersDeSelected,
                                            onSemesterExpansionChanged:
                                                (sem, open) {
                                              setState(() =>
                                                  semesterExpanded[sem] = open);
                                            },
                                            onSubjectInclude: (subject,
                                                subjectName, include) {
                                              setState(() {
                                                if (include) {
                                                  subjectsSelected.add(subject);
                                                  findTeachers(subjectName);
                                                  removeListFromList(
                                                      subjectsBanned, subject);
                                                } else {
                                                  removeListFromList(
                                                      subjectsSelected,
                                                      subject);
                                                  teachersDeSelected
                                                      .remove(subjectName);
                                                  teachersSelected
                                                      .remove(subjectName);
                                                }
                                              });
                                            },
                                            onSubjectBan:
                                                (subject, subjectName, ban) {
                                              setState(() {
                                                if (ban) {
                                                  subjectsBanned.add(subject);
                                                  removeListFromList(
                                                      subjectsSelected,
                                                      subject);
                                                  teachersDeSelected
                                                      .remove(subjectName);
                                                } else {
                                                  removeListFromList(
                                                      subjectsBanned, subject);
                                                }
                                              });
                                            },
                                            onTeacherPrefer:
                                                (subjectName, teacher, prefer) {
                                              setState(() {
                                                if (prefer) {
                                                  teachersSelected[subjectName]!
                                                      .add(teacher);
                                                  teachersDeSelected[
                                                          subjectName]!
                                                      .remove(teacher);
                                                } else {
                                                  teachersSelected[subjectName]!
                                                      .remove(teacher);
                                                }
                                              });
                                            },
                                            onTeacherUnprefer: (subjectName,
                                                teacher, unprefer) {
                                              setState(() {
                                                if (unprefer) {
                                                  teachersDeSelected[
                                                          subjectName]!
                                                      .add(teacher);
                                                  teachersSelected[subjectName]!
                                                      .remove(teacher);
                                                } else {
                                                  teachersDeSelected[
                                                          subjectName]!
                                                      .remove(teacher);
                                                }
                                              });
                                            },
                                          ),
                                          const SizedBox(height: 32),
                                          ConfirmButtom(onPressed: _onConfirm)
                                        ],
                                      ),
                              ],
                            ),
                          ))))))
    ]));
  }
}
