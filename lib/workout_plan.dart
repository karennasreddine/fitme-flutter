import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'completion.dart';
import 'exercise_details.dart';
import 'exercise_session.dart';

class WorkoutPlanScreen extends StatefulWidget {
  final String selectedGoal;
  final List<String> selectedAreas;
  final String fitnessLevel;

  const WorkoutPlanScreen({
    super.key,
    required this.selectedGoal,
    required this.selectedAreas,
    required this.fitnessLevel,
  });

  @override
  State<WorkoutPlanScreen> createState() =>
      _WorkoutPlanScreenState();
}

class _WorkoutPlanScreenState extends State<WorkoutPlanScreen> {

  // ==========================================
  // DARK & LIGHT MODE COLORS
  // ==========================================

  bool get isDark =>
      Theme.of(context).brightness == Brightness.dark;

  Color get accent => isDark
      ? Colors.purpleAccent
      : const Color(0xFF8B28D1);

  Color get background => isDark
      ? Colors.black
      : const Color(0xFFF8F5FC);

  Color get textColor => isDark
      ? Colors.white
      : const Color(0xFF21152D);

  Color get secondaryText => isDark
      ? Colors.white60
      : const Color(0xFF65566F);

  Color get panel => isDark
      ? const Color(0xFF19131E)
      : Colors.white;

  Color get borderColor => isDark
      ? Colors.white24
      : const Color(0xFFDCC6ED);

  Color get iconBackground => isDark
      ? const Color(0xFF321446)
      : const Color(0xFFF0E2FC);

  Color get progressBackground => isDark
      ? Colors.white12
      : const Color(0xFFE5D9EF);

  Color get navigationBackground => isDark
      ? const Color(0xFF100B17)
      : Colors.white;

  Color get successColor => isDark
      ? const Color(0xFF4ADE80)
      : const Color(0xFF15803D);

  Color get completedBackground => isDark
      ? const Color(0xFF143322)
      : const Color(0xFFE8F8ED);

  // ==========================================
  // WORKOUT DATA
  // ==========================================

  List<Map<String, String>> exercises = [];

  final Set<int> completedExercises = {};

  bool isLoading = true;
  bool isBusy = false;

  @override
  void initState() {
    super.initState();
    loadWorkout();
  }

  // ==========================================
  // WORKOUT SIGNATURE
  // ==========================================

  String get workoutSignature {
    final areas = widget.selectedAreas.toSet().toList()
      ..sort();

    return jsonEncode([
      widget.selectedGoal,
      widget.fitnessLevel,
      areas,
    ]);
  }

  // ==========================================
  // LOAD SAVED WORKOUT
  // ==========================================

  Future<void> loadWorkout() async {
    try {
      final prefs =
          await SharedPreferences.getInstance();

      final savedSignature =
          prefs.getString('workoutSignature');

      final savedWorkout =
          prefs.getString('savedWorkout');

      if (savedSignature == workoutSignature &&
          savedWorkout != null) {

        final decoded = jsonDecode(savedWorkout) as List;

        exercises = decoded
            .map<Map<String, String>>(
              (item) => Map<String, String>.from(item),
            )
            .toList();

        final savedCompleted =
            prefs.getStringList('completedExercises') ?? [];

        completedExercises.clear();

        for (final item in savedCompleted) {
          final index = int.tryParse(item);

          if (index != null &&
              index >= 0 &&
              index < exercises.length) {
            completedExercises.add(index);
          }
        }

      } else {
        exercises = generateWorkout();

        completedExercises.clear();

        await saveWorkout();
      }

    } catch (e) {
      exercises = generateWorkout();

      completedExercises.clear();

      if (mounted) {
        showMessage(
          'Unable to restore saved workout.',
        );
      }

    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // ==========================================
  // SAVE WORKOUT
  // ==========================================

  Future<void> saveWorkout() async {
    final prefs =
        await SharedPreferences.getInstance();

    final saved = await prefs.setString(
      'savedWorkout',
      jsonEncode(exercises),
    );

    if (!saved) {
      throw Exception(
        'Unable to save workout',
      );
    }

    await prefs.setString(
      'workoutGoal',
      widget.selectedGoal,
    );

    await prefs.setString(
      'workoutLevel',
      widget.fitnessLevel,
    );

    await prefs.setStringList(
      'workoutAreas',
      widget.selectedAreas,
    );

    await saveProgress();

    await prefs.setString(
      'workoutSignature',
      workoutSignature,
    );
  }

  // ==========================================
  // SAVE WORKOUT PROGRESS
  // ==========================================

  Future<void> saveProgress() async {
    final prefs =
        await SharedPreferences.getInstance();

    final saved = await prefs.setStringList(
      'completedExercises',

      completedExercises
          .map((index) => index.toString())
          .toList(),
    );

    if (!saved) {
      throw Exception(
        'Unable to save progress',
      );
    }

    await prefs.setInt(
      'totalWorkoutExercises',
      exercises.length,
    );

    await prefs.setInt(
      'completedWorkoutExercises',
      completedExercises.length,
    );
  }

  // ==========================================
  // SHOW MESSAGE
  // ==========================================

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,

          style: const TextStyle(
            color: Colors.white,
          ),
        ),

        backgroundColor: Colors.deepPurple,

        behavior: SnackBarBehavior.floating,

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  // ==========================================
  // GENERATE PERSONALIZED WORKOUT
  // ==========================================

  List<Map<String, String>> generateWorkout() {

    final Map<String, List<String>> exerciseLibrary = {

      'Full Body': [
        'Jumping Jacks',
        'Squats',
        'Push-ups',
      ],

      'Chest': [
        'Push-ups',
        'Chest Press',
        'Chest Fly',
      ],

      'Back': [
        'Bent-over Rows',
        'Superman',
        'Reverse Fly',
      ],

      'Arms': [
        'Bicep Curls',
        'Tricep Dips',
        'Hammer Curls',
      ],

      'Shoulders': [
        'Shoulder Press',
        'Lateral Raises',
        'Front Raises',
      ],

      'Abs': [
        'Crunches',
        'Plank',
        'Leg Raises',
      ],

      'Legs': [
        'Squats',
        'Lunges',
        'Calf Raises',
      ],

      'Glutes': [
        'Glute Bridges',
        'Donkey Kicks',
        'Hip Thrusts',
      ],
    };

    final List<Map<String, String>> workout = [];

    final Set<String> addedExercises = {};

    for (final area in widget.selectedAreas) {

      final areaExercises =
          exerciseLibrary[area] ?? [];

      for (final exercise in areaExercises) {

        if (addedExercises.contains(exercise)) {
          continue;
        }

        addedExercises.add(exercise);

        String sets;
        String reps;

        // BEGINNER

        if (widget.fitnessLevel == 'Beginner') {
          sets = '2';

          if (widget.selectedGoal == 'Weight Loss') {
            reps = '12';

          } else if (
              widget.selectedGoal == 'Muscle Gain') {
            reps = '8';

          } else {
            reps = '10';
          }
        }

        // INTERMEDIATE

        else if (
            widget.fitnessLevel == 'Intermediate') {
          sets = '3';

          if (widget.selectedGoal == 'Weight Loss') {
            reps = '15';

          } else if (
              widget.selectedGoal == 'Muscle Gain') {
            reps = '10';

          } else {
            reps = '12';
          }
        }

        // ADVANCED

        else {
          sets = '4';

          if (widget.selectedGoal == 'Weight Loss') {
            reps = '20';

          } else if (
              widget.selectedGoal == 'Muscle Gain') {
            reps = '12';

          } else {
            reps = '15';
          }
        }

        // PLANK DURATION

        if (exercise == 'Plank') {

          if (widget.fitnessLevel == 'Beginner') {
            reps = '20';

          } else if (
              widget.fitnessLevel == 'Intermediate') {
            reps = '30';

          } else {
            reps = '45';
          }
        }

        workout.add({
          'name': exercise,
          'sets': sets,
          'reps': reps,
          'area': area,
        });
      }
    }

    return workout;
  }

  // ==========================================
  // EXERCISE IMAGES
  // ==========================================

  String exerciseImage(
    Map<String, String> exercise,
  ) {
    const originals = {
      'Push-ups': 'push_ups.png',
      'Bicep Curls': 'bicep_curls.png',
      'Plank': 'plank.png',
    };

    final image =
        originals[exercise['name']];

    if (image != null) {
      return 'assets/images/workout/$image';
    }

    final area = exercise['area']!
        .toLowerCase()
        .replaceAll(' ', '_');

    return 'assets/images/focus/$area.png';
  }

  // ==========================================
  // OPEN EXERCISE DETAILS
  // ==========================================

  void openExerciseDetails(
    Map<String, String> exercise,
  ) {
    if (isBusy) return;

    Navigator.push(
      context,

      MaterialPageRoute(
        builder: (context) => ExerciseDetails(
          exerciseName: exercise['name']!,
          muscleGroup: exercise['area']!,
          sets: exercise['sets']!,
          reps: exercise['reps']!,
        ),
      ),
    );
  }

  // ==========================================
  // START EXERCISE SESSION
  // ==========================================

  Future<void> startExerciseSession(
    int index,
    Map<String, String> exercise,
  ) async {

    if (isBusy ||
        completedExercises.contains(index)) {
      return;
    }

    setState(() {
      isBusy = true;
    });

    try {
      final bool? finished =
          await Navigator.push<bool>(
        context,

        MaterialPageRoute(
          builder: (context) => ExerciseSession(
            exerciseName: exercise['name']!,

            totalSets:
                int.parse(exercise['sets']!),

            reps: exercise['reps']!,

            fitnessLevel: widget.fitnessLevel,
          ),
        ),
      );

      if (!mounted) return;

      if (finished == true) {

        setState(() {
          completedExercises.add(index);
        });

        await saveProgress();

        showMessage(
          'Exercise completed!',
        );
      }

    } catch (e) {

      showMessage(
        'Unable to complete or save exercise.',
      );

    } finally {
      if (mounted) {
        setState(() {
          isBusy = false;
        });
      }
    }
  }

  // ==========================================
  // CONTINUE WORKOUT
  // ==========================================

  void continueWorkout() {
    if (isBusy || exercises.isEmpty) return;

    for (int i = 0; i < exercises.length; i++) {

      if (!completedExercises.contains(i)) {
        startExerciseSession(
          i,
          exercises[i],
        );

        return;
      }
    }

    finishWorkout();
  }

  // ==========================================
  // FINISH WORKOUT
  // ==========================================

  Future<void> finishWorkout() async {
    if (isBusy) return;

    final int total = exercises.length;

    final int completed =
        completedExercises.length;

    if (total == 0 || completed != total) {

      showMessage(
        'Complete all exercises before finishing!',
      );

      return;
    }

    setState(() {
      isBusy = true;
    });

    try {

      await saveProgress();

      if (!mounted) return;

      await Navigator.push(
        context,

        MaterialPageRoute(
          builder: (context) => CompletionScreen(
            totalExercises: total,
          ),
        ),
      );

    } catch (e) {

      showMessage(
        'Unable to finish workout.',
      );

    } finally {
      if (mounted) {
        setState(() {
          isBusy = false;
        });
      }
    }
  }

  // ==========================================
  // RESET WORKOUT PROGRESS
  // ==========================================

  Future<void> resetProgress() async {
    if (isBusy) return;

    final confirmed = await showDialog<bool>(
      context: context,

      builder: (dialogContext) => AlertDialog(
        backgroundColor: panel,

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),

        title: Text(
          'Reset Progress?',

          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
          ),
        ),

        content: Text(
          'Your completed exercises will be cleared. '
          'You can start your workout again.',

          style: TextStyle(
            color: secondaryText,
            height: 1.5,
          ),
        ),

        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(
                dialogContext,
                false,
              );
            },

            child: Text(
              'CANCEL',

              style: TextStyle(
                color: secondaryText,
              ),
            ),
          ),

          TextButton(
            onPressed: () {
              Navigator.pop(
                dialogContext,
                true,
              );
            },

            child: Text(
              'RESET',

              style: TextStyle(
                color: accent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true || isBusy) {
      return;
    }

    final previousProgress =
        Set<int>.from(completedExercises);

    setState(() {
      completedExercises.clear();
      isBusy = true;
    });

    try {

      await saveProgress();

      showMessage(
        'Workout progress has been reset.',
      );

    } catch (e) {

      if (!mounted) return;

      setState(() {
        completedExercises.addAll(
          previousProgress,
        );
      });

      showMessage(
        'Unable to reset workout progress.',
      );

    } finally {
      if (mounted) {
        setState(() {
          isBusy = false;
        });
      }
    }
  }

  // ==========================================
  // MAIN SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {

    if (isLoading) {
      return Scaffold(
        backgroundColor: background,

        body: Center(
          child: CircularProgressIndicator(
            color: accent,
          ),
        ),
      );
    }

    final int completed =
        completedExercises.length;

    final int total =
        exercises.length;

    final double progress =
        total == 0 ? 0.0 : completed / total;

    final bool allDone =
        total > 0 && completed == total;

    return Scaffold(
      backgroundColor: background,

      // ==================================
      // APP BAR
      // ==================================

      appBar: AppBar(
        backgroundColor: background,

        elevation: 0,

        iconTheme: IconThemeData(
          color: textColor,
        ),

        centerTitle: true,

        title: isDark

            ? Image.asset(
                'assets/images/workout/logo.png',

                height: 45,

                fit: BoxFit.contain,

                errorBuilder:
                    (context, error, stackTrace) {
                  return Text(
                    'FITME',

                    style: TextStyle(
                      color: accent,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3,
                    ),
                  );
                },
              )

            : Text(
                'FITME',

                style: TextStyle(
                  color: accent,
                  fontSize: 27,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 3,
                ),
              ),
      ),

      // ==================================
      // BODY
      // ==================================

      body: Container(
        width: double.infinity,

        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,

            end: Alignment.bottomLeft,

            colors: isDark

                ? [
                    const Color(0xFF210C31),
                    Colors.black,
                    const Color(0xFF170824),
                  ]

                : [
                    const Color(0xFFF0E3FC),
                    const Color(0xFFFDFBFF),
                    const Color(0xFFEFE2FA),
                  ],
          ),
        ),

        child: SafeArea(
          bottom: false,

          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 450,
              ),

              child: ListView(
                padding: const EdgeInsets.all(20),

                children: [

                  // ==================================
                  // STEP PROGRESS
                  // ==================================

                  Text(
                    'STEP 4 OF 5',

                    style: TextStyle(
                      color: accent,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),

                  const SizedBox(height: 12),

                  ClipRRect(
                    borderRadius:
                        BorderRadius.circular(10),

                    child: LinearProgressIndicator(
                      value: 0.8,

                      minHeight: 7,

                      color: accent,

                      backgroundColor:
                          progressBackground,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ==================================
                  // WORKOUT TITLE
                  // ==================================

                  Row(
                    children: [
                      Container(
                        width: 58,
                        height: 58,

                        decoration: BoxDecoration(
                          color: iconBackground,

                          borderRadius:
                              BorderRadius.circular(17),

                          border: Border.all(
                            color: accent.withValues(
                              alpha: 0.4,
                            ),
                          ),
                        ),

                        child: Icon(
                          Icons.assignment_turned_in_outlined,

                          color: accent,

                          size: 33,
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: Text(
                          'Your Workout Plan',

                          style: TextStyle(
                            color: textColor,

                            fontSize: 27,

                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'A plan made for your goals.',

                    style: TextStyle(
                      color: secondaryText,

                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ==================================
                  // WELCOME BACK BANNER
                  // ==================================

                  if (completed > 0 && !allDone) ...[

                    welcomeBackCard(
                      completed,
                      total,
                    ),

                    const SizedBox(height: 18),
                  ],

                  // ==================================
                  // ALL EXERCISES COMPLETED
                  // ==================================

                  if (allDone) ...[

                    Container(
                      padding: const EdgeInsets.all(15),

                      decoration: BoxDecoration(
                        color: completedBackground,

                        borderRadius:
                            BorderRadius.circular(16),

                        border: Border.all(
                          color: successColor,
                        ),
                      ),

                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle_rounded,

                            color: successColor,

                            size: 35,
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,

                              children: [
                                Text(
                                  'Amazing Work!',

                                  style: TextStyle(
                                    color: successColor,

                                    fontSize: 17,

                                    fontWeight:
                                        FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 5),

                                Text(
                                  'All exercises completed. '
                                  'You can now finish your workout.',

                                  style: TextStyle(
                                    color: secondaryText,

                                    fontSize: 12,

                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),
                  ],

                  // ==================================
                  // WORKOUT INFORMATION
                  // ==================================

                  panelBox(
                    Column(
                      children: [
                        summaryLine(
                          Icons.track_changes,
                          'Goal',
                          widget.selectedGoal,
                        ),

                        Divider(
                          color: progressBackground,
                        ),

                        summaryLine(
                          Icons.fitness_center,

                          'Focus Area',

                          widget.selectedAreas.join(', '),
                        ),

                        Divider(
                          color: progressBackground,
                        ),

                        summaryLine(
                          Icons.bar_chart,

                          'Level',

                          widget.fitnessLevel,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ==================================
                  // WORKOUT PROGRESS
                  // ==================================

                  workoutProgressCard(
                    completed,

                    total,

                    progress,

                    allDone,
                  ),

                  const SizedBox(height: 24),

                  // ==================================
                  // EXERCISES TITLE
                  // ==================================

                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Your Exercises',

                          style: TextStyle(
                            color: textColor,

                            fontSize: 21,

                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                      ),

                      Container(
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 12,

                          vertical: 6,
                        ),

                        decoration: BoxDecoration(
                          color: iconBackground,

                          borderRadius:
                              BorderRadius.circular(20),
                        ),

                        child: Text(
                          '$total Exercises',

                          style: TextStyle(
                            color: accent,

                            fontSize: 11,

                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  if (total == 0)

                    Text(
                      'No exercises available. '
                      'Go back and choose a focus area.',

                      style: TextStyle(
                        color: secondaryText,
                      ),
                    ),

                  // ==================================
                  // EXERCISE CARDS
                  // ==================================

                  ...List.generate(
                    total,

                    (index) => exerciseCard(
                      index,

                      exercises[index],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // ==================================
                  // RESET PROGRESS
                  // ==================================

                  OutlinedButton.icon(
                    onPressed: isBusy || total == 0

                        ? null

                        : resetProgress,

                    icon: const Icon(
                      Icons.refresh_rounded,
                    ),

                    label: const Text(
                      'RESET PROGRESS',
                    ),

                    style: OutlinedButton.styleFrom(
                      foregroundColor: accent,

                      side: BorderSide(
                        color: accent,
                      ),

                      padding:
                          const EdgeInsets.symmetric(
                        vertical: 15,
                      ),

                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(15),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ==================================
                  // GYM FOOTER
                  // ==================================

                  ClipRRect(
                    borderRadius:
                        BorderRadius.circular(16),

                    child: Image.asset(
                      'assets/images/workout/footer.png',

                      fit: BoxFit.cover,

                      errorBuilder:
                          (context, error, stackTrace) {
                        return const SizedBox.shrink();
                      },
                    ),
                  ),

                  const SizedBox(height: 15),
                ],
              ),
            ),
          ),
        ),
      ),

      // ==================================
      // FIXED BOTTOM ACTION BUTTON
      // ==================================

      bottomNavigationBar: actionBar(
        completed,

        total,

        allDone,
      ),
    );
  }

  // ==========================================
  // WELCOME BACK CARD
  // ==========================================

  Widget welcomeBackCard(
    int completed,

    int total,
  ) {
    return Container(
      padding: const EdgeInsets.all(15),

      decoration: BoxDecoration(
        color: iconBackground,

        borderRadius:
            BorderRadius.circular(18),

        border: Border.all(
          color: accent.withValues(
            alpha: 0.6,
          ),
        ),
      ),

      child: Row(
        children: [
          Icon(
            Icons.history_rounded,

            color: accent,

            size: 35,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Text(
                  'Welcome Back!',

                  style: TextStyle(
                    color: textColor,

                    fontSize: 17,

                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  'You completed $completed of '
                  '$total exercises. Keep going!',

                  style: TextStyle(
                    color: secondaryText,

                    fontSize: 13,

                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // WORKOUT PROGRESS CARD
  // ==========================================

  Widget workoutProgressCard(
    int completed,

    int total,

    double progress,

    bool allDone,
  ) {
    final progressColor =
        allDone ? successColor : accent;

    return panelBox(
      Column(
        crossAxisAlignment:
            CrossAxisAlignment.stretch,

        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Workout Progress',

                  style: TextStyle(
                    color: textColor,

                    fontSize: 16,

                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              Text(
                '$completed / $total',

                style: TextStyle(
                  color: progressColor,

                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          ClipRRect(
            borderRadius:
                BorderRadius.circular(10),

            child: LinearProgressIndicator(
              value: progress,

              minHeight: 9,

              color: progressColor,

              backgroundColor:
                  progressBackground,
            ),
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              Expanded(
                child: Text(
                  allDone

                      ? 'All exercises completed!'

                      : '${total - completed} exercises remaining',

                  style: TextStyle(
                    color: secondaryText,

                    fontSize: 12,
                  ),
                ),
              ),

              Text(
                '${(progress * 100).round()}%',

                style: TextStyle(
                  color: progressColor,

                  fontSize: 15,

                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),

      selected: allDone,
    );
  }

  // ==========================================
  // WORKOUT SUMMARY LINE
  // ==========================================

  Widget summaryLine(
    IconData icon,

    String label,

    String value,
  ) {
    return Row(
      children: [
        Icon(
          icon,

          color: accent,

          size: 27,
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [
              Text(
                label,

                style: TextStyle(
                  color: secondaryText,

                  fontSize: 12,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                value,

                style: TextStyle(
                  color: textColor,

                  fontSize: 15,

                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==========================================
  // CUSTOM EXERCISE CARD
  // ==========================================

  Widget exerciseCard(
    int index,

    Map<String, String> exercise,
  ) {

    final bool done =
        completedExercises.contains(index);

    final bool isPlank =
        exercise['name'] == 'Plank';

    return Padding(
      padding: const EdgeInsets.only(
        bottom: 12,
      ),

      child: panelBox(
        Column(
          crossAxisAlignment:
              CrossAxisAlignment.stretch,

          children: [

            // ==================================
            // EXERCISE IMAGE & INFORMATION
            // ==================================

            InkWell(
              borderRadius:
                  BorderRadius.circular(12),

              onTap: isBusy

                  ? null

                  : () {
                      openExerciseDetails(
                        exercise,
                      );
                    },

              child: Row(
                children: [

                  // EXERCISE IMAGE

                  Container(
                    width: 85,

                    height: 78,

                    decoration: BoxDecoration(
                      color: Colors.black,

                      borderRadius:
                          BorderRadius.circular(12),
                    ),

                    child: ClipRRect(
                      borderRadius:
                          BorderRadius.circular(12),

                      child: Image.asset(
                        exerciseImage(exercise),

                        fit: BoxFit.contain,

                        errorBuilder:
                            (context, error, stackTrace) {
                          return const Icon(
                            Icons.fitness_center,

                            color: Colors.purpleAccent,

                            size: 35,
                          );
                        },
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  // EXERCISE INFORMATION

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: [
                        Text(
                          exercise['name']!,

                          style: TextStyle(
                            color: textColor,

                            fontSize: 17,

                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Text(
                          isPlank

                              ? "${exercise['sets']} sets × "
                                  "${exercise['reps']} sec"

                              : "${exercise['sets']} sets × "
                                  "${exercise['reps']} reps",

                          style: TextStyle(
                            color: secondaryText,

                            fontSize: 13,
                          ),
                        ),

                        const SizedBox(height: 5),

                        if (isPlank)

                          Padding(
                            padding:
                                const EdgeInsets.only(
                              bottom: 5,
                            ),

                            child: Row(
                              children: [
                                Icon(
                                  Icons.timer_outlined,

                                  color: accent,

                                  size: 15,
                                ),

                                const SizedBox(width: 5),

                                Flexible(
                                  child: Text(
                                    'Timed Exercise',

                                    style: TextStyle(
                                      color: accent,

                                      fontSize: 11,

                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        Text(
                          'View details',

                          style: TextStyle(
                            color: accent,

                            fontSize: 12,

                            fontWeight:
                                FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 5),

                  Icon(
                    done

                        ? Icons.check_circle_rounded

                        : Icons.radio_button_unchecked,

                    color: done

                        ? successColor

                        : secondaryText,

                    size: 24,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ==================================
            // START EXERCISE BUTTON
            // ==================================

            if (done)

              Container(
                padding:
                    const EdgeInsets.symmetric(
                  vertical: 12,
                ),

                decoration: BoxDecoration(
                  color: completedBackground,

                  borderRadius:
                      BorderRadius.circular(12),

                  border: Border.all(
                    color: successColor.withValues(
                      alpha: 0.5,
                    ),
                  ),
                ),

                child: Row(
                  mainAxisAlignment:
                      MainAxisAlignment.center,

                  children: [
                    Icon(
                      Icons.check_circle_rounded,

                      color: successColor,

                      size: 20,
                    ),

                    const SizedBox(width: 8),

                    Text(
                      'COMPLETED',

                      style: TextStyle(
                        color: successColor,

                        fontSize: 13,

                        fontWeight:
                            FontWeight.bold,

                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              )

            else

              ElevatedButton.icon(
                onPressed: isBusy

                    ? null

                    : () {
                        startExerciseSession(
                          index,

                          exercise,
                        );
                      },

                icon: Icon(
                  isPlank

                      ? Icons.timer_outlined

                      : Icons.play_arrow_rounded,
                ),

                label: const Text(
                  'START EXERCISE',

                  style: TextStyle(
                    fontWeight: FontWeight.bold,

                    letterSpacing: 0.6,
                  ),
                ),

                style: ElevatedButton.styleFrom(
                  backgroundColor: accent,

                  foregroundColor: Colors.white,

                  disabledBackgroundColor:
                      iconBackground,

                  disabledForegroundColor:
                      secondaryText,

                  elevation: 0,

                  padding:
                      const EdgeInsets.symmetric(
                    vertical: 12,
                  ),

                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(12),
                  ),
                ),
              ),
          ],
        ),

        selected: done,
      ),
    );
  }

  // ==========================================
  // CUSTOM PANEL
  // ==========================================

  Widget panelBox(
    Widget child, {

    bool selected = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: panel,

        borderRadius:
            BorderRadius.circular(18),

        border: Border.all(
          color: selected

              ? successColor.withValues(
                  alpha: 0.7,
                )

              : borderColor,
        ),

        boxShadow: selected

            ? [
                BoxShadow(
                  color: successColor.withValues(
                    alpha: 0.10,
                  ),

                  blurRadius: 12,
                ),
              ]

            : isDark

                ? []

                : [
                    BoxShadow(
                      color: accent.withValues(
                        alpha: 0.06,
                      ),

                      blurRadius: 15,

                      offset: const Offset(0, 4),
                    ),
                  ],
      ),

      child: child,
    );
  }

  // ==========================================
  // GRADIENT BUTTON
  // ==========================================

  Widget gradientButton(
    String label,

    IconData icon,

    VoidCallback? action, {

    bool completed = false,
  }) {
    return Container(
      width: double.infinity,

      height: 54,

      decoration: BoxDecoration(
        gradient: action == null

            ? null

            : LinearGradient(
                colors: completed

                    ? [
                        const Color(0xFF16A34A),
                        const Color(0xFF15803D),
                      ]

                    : [
                        const Color(0xFFE047FF),
                        const Color(0xFF7900CE),
                      ],
              ),

        color: action == null

            ? progressBackground

            : null,

        borderRadius:
            BorderRadius.circular(16),
      ),

      child: ElevatedButton.icon(
        onPressed: action,

        icon: Icon(
          icon,
          size: 22,
        ),

        label: FittedBox(
          fit: BoxFit.scaleDown,

          child: Text(
            label,

            style: const TextStyle(
              fontWeight: FontWeight.bold,

              fontSize: 15,

              letterSpacing: 1,
            ),
          ),
        ),

        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,

          shadowColor: Colors.transparent,

          foregroundColor: Colors.white,

          disabledBackgroundColor:
              Colors.transparent,

          disabledForegroundColor:
              secondaryText,

          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // FIXED BOTTOM ACTION BAR
  // ==========================================

  Widget actionBar(
    int completed,

    int total,

    bool allDone,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: navigationBackground,

        border: Border(
          top: BorderSide(
            color: progressBackground,
          ),
        ),
      ),

      child: SafeArea(
        top: false,

        child: Center(
          heightFactor: 1,

          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 450,
            ),

            child: Padding(
              padding:
                  const EdgeInsets.fromLTRB(
                15,
                9,
                15,
                12,
              ),

              child: Column(
                mainAxisSize: MainAxisSize.min,

                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          allDone

                              ? 'WORKOUT COMPLETED'

                              : '$completed OF $total EXERCISES COMPLETED',

                          style: TextStyle(
                            color: allDone

                                ? successColor

                                : secondaryText,

                            fontSize: 10,

                            fontWeight:
                                FontWeight.bold,

                            letterSpacing: 0.8,
                          ),
                        ),
                      ),

                      Text(
                        total == 0

                            ? '0%'

                            : '${(completed / total * 100).round()}%',

                        style: TextStyle(
                          color: allDone

                              ? successColor

                              : accent,

                          fontSize: 12,

                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  gradientButton(
                    allDone

                        ? 'FINISH WORKOUT'

                        : completed > 0

                            ? 'CONTINUE WORKOUT'

                            : 'START WORKOUT',

                    allDone

                        ? Icons.check_circle_rounded

                        : Icons.play_arrow_rounded,

                    total == 0 || isBusy

                        ? null

                        : continueWorkout,

                    completed: allDone,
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