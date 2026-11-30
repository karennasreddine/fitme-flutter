import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'home_screen.dart';
import 'goal_screen.dart';
import 'user_data.dart';

class CompletionScreen extends StatefulWidget {
  final int totalExercises;

  const CompletionScreen({
    super.key,
    required this.totalExercises,
  });

  @override
  State<CompletionScreen> createState() =>
      _CompletionScreenState();
}

class _CompletionScreenState extends State<CompletionScreen> {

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

  Color get panel => isDark
      ? const Color(0xFF19131E)
      : Colors.white;

  Color get textColor => isDark
      ? Colors.white
      : const Color(0xFF21152D);

  Color get secondaryText => isDark
      ? Colors.white60
      : const Color(0xFF65566F);

  Color get borderColor => isDark
      ? Colors.white24
      : const Color(0xFFDCC6ED);

  Color get progressBackground => isDark
      ? Colors.white12
      : const Color(0xFFE5D9EF);

  Color get iconBackground => isDark
      ? const Color(0xFF301344)
      : const Color(0xFFF0E2FC);

  Color get navigationBackground => isDark
      ? const Color(0xFF100B17)
      : Colors.white;

  Color get green => isDark
      ? const Color(0xFF4ADE80)
      : const Color(0xFF15803D);

  Color get successBackground => isDark
      ? const Color(0xFF143322)
      : const Color(0xFFE8F8ED);

  Color get errorColor => isDark
      ? Colors.redAccent
      : const Color(0xFFB91C1C);

  // ==========================================
  // SCREEN DATA
  // ==========================================

  bool isSaving = true;

  bool isSaved = false;

  bool isNavigating = false;

  bool get buttonsDisabled =>
      isSaving || !isSaved || isNavigating;

  @override
  void initState() {
    super.initState();
    saveCompletedWorkout();
  }

  // ==========================================
  // SAVE WORKOUT HISTORY
  // ==========================================

  Future<void> saveCompletedWorkout() async {
    try {

      final prefs =
          await SharedPreferences.getInstance();

      final savedWorkout =
          prefs.getString('savedWorkout');

      final completedExercises =
          prefs.getStringList('completedExercises') ?? [];

      final goal =
          prefs.getString('workoutGoal') ?? '';

      final level =
          prefs.getString('workoutLevel') ?? 'Beginner';

      final areas =
          prefs.getStringList('workoutAreas') ?? [];

      final history =
          prefs.getStringList('workoutHistory') ?? [];

      // CHECK IF WORKOUT IS COMPLETED

      if (savedWorkout != null &&
          widget.totalExercises > 0 &&
          completedExercises.length ==
              widget.totalExercises) {

        final workoutRecord = {

          'date': DateTime.now().toIso8601String(),

          'goal': goal,

          'fitnessLevel': level,

          'focusAreas': areas,

          'totalExercises': widget.totalExercises,
        };

        // ADD WORKOUT TO HISTORY

        history.add(
          jsonEncode(workoutRecord),
        );

        final saved = await prefs.setStringList(
          'workoutHistory',

          history,
        );

        if (!saved) {
          throw Exception(
            'Unable to save workout history',
          );
        }

        // CLEAR ACTIVE WORKOUT

        await prefs.remove('workoutSignature');

        await prefs.remove('savedWorkout');

        await prefs.remove('completedExercises');

        await prefs.setInt(
          'totalWorkoutExercises',
          0,
        );

        await prefs.setInt(
          'completedWorkoutExercises',
          0,
        );
      }

      // ======================================
      // CALCULATE TOTAL STATISTICS
      // ======================================

      int totalCompletedExercises = 0;

      for (final record in history) {

        final data = jsonDecode(record);

        totalCompletedExercises +=
            (data['totalExercises'] as num).toInt();
      }

      await prefs.setInt(
        'totalCompletedWorkouts',

        history.length,
      );

      await prefs.setInt(
        'totalCompletedExercises',

        totalCompletedExercises,
      );

      await prefs.setString(
        'lastWorkoutDate',

        history.isNotEmpty

            ? jsonDecode(history.last)['date'] as String

            : '',
      );

      if (!mounted) return;

      setState(() {

        isSaved = true;

        isSaving = false;
      });

    } catch (e) {

      if (!mounted) return;

      setState(() {

        isSaving = false;

        isSaved = false;
      });

      showMessage(
        'Unable to save workout history. Please try again.',
      );
    }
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
  // RETRY SAVING
  // ==========================================

  void retrySaving() {

    if (isSaving || isSaved) return;

    setState(() {

      isSaving = true;
    });

    saveCompletedWorkout();
  }

  // ==========================================
  // BACK TO HOME
  // ==========================================

  void backToHome() {

    if (buttonsDisabled) return;

    setState(() {

      isNavigating = true;
    });

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => const HomeScreen(),
      ),

      (route) => false,
    );
  }

  // ==========================================
  // START NEW WORKOUT
  // ==========================================

  Future<void> startNewWorkout() async {

    if (buttonsDisabled) return;

    setState(() {

      isNavigating = true;
    });

    try {

      await UserData.loadProfile();

      if (!mounted) return;

      final navigator = Navigator.of(context);

      navigator.pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => const HomeScreen(),
        ),

        (route) => false,
      );

      navigator.push(
        MaterialPageRoute(
          builder: (context) => GoalScreen(
            fitnessLevel: UserData.fitnessLevel,
          ),
        ),
      );

    } catch (e) {

      if (!mounted) return;

      setState(() {

        isNavigating = false;
      });

      showMessage(
        'Unable to start a new workout.',
      );
    }
  }

  // ==========================================
  // MAIN SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {

    return PopScope(
      canPop: false,

      child: Scaffold(
        backgroundColor: background,

        // ==================================
        // APP BAR
        // ==================================

        appBar: AppBar(
          backgroundColor: background,

          elevation: 0,

          automaticallyImplyLeading: false,

          centerTitle: true,

          title: isDark

              ? Image.asset(
                  'assets/images/focus/fitme_logo.png',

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

          height: double.infinity,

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
                  padding: const EdgeInsets.all(22),

                  children: [

                    // ==================================
                    // STEP PROGRESS
                    // ==================================

                    Text(
                      'STEP 5 OF 5',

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
                        value: 1.0,

                        minHeight: 7,

                        color: green,

                        backgroundColor:
                            progressBackground,
                      ),
                    ),

                    const SizedBox(height: 30),

                    // ==================================
                    // ANIMATED SUCCESS ICON
                    // ==================================

                    successIcon(),

                    const SizedBox(height: 25),

                    // ==================================
                    // COMPLETION TITLE
                    // ==================================

                    Text(
                      'WORKOUT\nCOMPLETE!',

                      textAlign: TextAlign.center,

                      style: TextStyle(
                        color: accent,

                        fontSize: 34,

                        fontWeight: FontWeight.w900,

                        letterSpacing: 2,

                        height: 1.15,
                      ),
                    ),

                    const SizedBox(height: 15),

                    Text(
                      'Congratulations!',

                      textAlign: TextAlign.center,

                      style: TextStyle(
                        color: textColor,

                        fontSize: 24,

                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      "Great job! You successfully finished "
                      "today's workout.",

                      textAlign: TextAlign.center,

                      style: TextStyle(
                        color: secondaryText,

                        fontSize: 14,

                        height: 1.6,
                      ),
                    ),

                    const SizedBox(height: 25),

                    // ==================================
                    // WORKOUT SUMMARY
                    // ==================================

                    workoutSummary(),

                    const SizedBox(height: 20),

                    // ==================================
                    // ACHIEVEMENT CARD
                    // ==================================

                    achievementCard(),

                    const SizedBox(height: 20),

                    // ==================================
                    // SAVE STATUS
                    // ==================================

                    saveStatusCard(),

                    if (!isSaving && !isSaved) ...[

                      const SizedBox(height: 10),

                      TextButton.icon(
                        onPressed: retrySaving,

                        icon: Icon(
                          Icons.refresh_rounded,

                          color: accent,
                        ),

                        label: Text(
                          'TRY AGAIN',

                          style: TextStyle(
                            color: accent,

                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 25),

                    // ==================================
                    // MOTIVATIONAL MESSAGE
                    // ==================================

                    Text(
                      'YOUR FITNESS. YOUR WAY.',

                      textAlign: TextAlign.center,

                      style: TextStyle(
                        color: secondaryText,

                        fontSize: 11,

                        letterSpacing: 2,

                        fontWeight: FontWeight.bold,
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

                        height: 100,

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
        // FIXED BOTTOM ACTION BUTTONS
        // ==================================

        bottomNavigationBar: actionBar(),
      ),
    );
  }

  // ==========================================
  // ANIMATED SUCCESS ICON
  // ==========================================

  Widget successIcon() {

    return Center(
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(
          begin: 0,

          end: 1,
        ),

        duration: const Duration(
          milliseconds: 1200,
        ),

        curve: Curves.elasticOut,

        builder: (context, value, child) {

          return Transform.scale(
            scale: value,

            child: child,
          );
        },

        child: Container(
          width: 135,

          height: 135,

          decoration: BoxDecoration(
            shape: BoxShape.circle,

            gradient: LinearGradient(
              begin: Alignment.topLeft,

              end: Alignment.bottomRight,

              colors: isDark

                  ? [
                      const Color(0xFF512269),

                      const Color(0xFF200C35),
                    ]

                  : [
                      const Color(0xFFEBD9FC),

                      const Color(0xFFF8EEFF),
                    ],
            ),

            border: Border.all(
              color: accent,

              width: 3,
            ),

            boxShadow: [
              BoxShadow(
                color: accent.withValues(
                  alpha: isDark ? 0.4 : 0.18,
                ),

                blurRadius: 35,

                spreadRadius: 4,
              ),
            ],
          ),

          child: Icon(
            Icons.check_rounded,

            color: isDark
                ? Colors.white
                : accent,

            size: 85,
          ),
        ),
      ),
    );
  }

  // ==========================================
  // WORKOUT SUMMARY CARD
  // ==========================================

  Widget workoutSummary() {

    return Container(
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: panel,

        borderRadius: BorderRadius.circular(22),

        border: Border.all(
          color: accent.withValues(
            alpha: 0.5,
          ),
        ),

        boxShadow: [
          BoxShadow(
            color: accent.withValues(
              alpha: isDark ? 0.15 : 0.07,
            ),

            blurRadius: 20,
          ),
        ],
      ),

      child: Column(
        children: [

          // SUMMARY TITLE

          Text(
            'WORKOUT SUMMARY',

            style: TextStyle(
              color: textColor,

              fontSize: 16,

              fontWeight: FontWeight.bold,

              letterSpacing: 1,
            ),
          ),

          const SizedBox(height: 22),

          // EXERCISES & COMPLETION

          Row(
            children: [
              Expanded(
                child: buildStat(
                  Icons.fitness_center,

                  '${widget.totalExercises}',

                  'EXERCISES',

                  accent,
                ),
              ),

              Container(
                width: 1,

                height: 65,

                color: borderColor,
              ),

              Expanded(
                child: buildStat(
                  Icons.check_circle_outline,

                  '100%',

                  'COMPLETED',

                  green,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          Divider(
            color: borderColor,
          ),

          const SizedBox(height: 12),

          // WORKOUT PROGRESS

          Row(
            children: [
              Expanded(
                child: Text(
                  'Workout Progress',

                  style: TextStyle(
                    color: textColor,

                    fontSize: 15,

                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              Text(
                '${widget.totalExercises} / '
                '${widget.totalExercises}',

                style: TextStyle(
                  color: green,

                  fontSize: 16,

                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // ANIMATED PROGRESS BAR

          TweenAnimationBuilder<double>(
            tween: Tween<double>(
              begin: 0,

              end: 1,
            ),

            duration: const Duration(
              milliseconds: 1500,
            ),

            builder: (context, value, child) {

              return ClipRRect(
                borderRadius:
                    BorderRadius.circular(10),

                child: LinearProgressIndicator(
                  value: value,

                  minHeight: 10,

                  color: green,

                  backgroundColor:
                      progressBackground,
                ),
              );
            },
          ),

          const SizedBox(height: 15),

          Text(
            'ALL EXERCISES COMPLETED',

            textAlign: TextAlign.center,

            style: TextStyle(
              color: green,

              fontSize: 12,

              fontWeight: FontWeight.bold,

              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // ACHIEVEMENT CARD
  // ==========================================

  Widget achievementCard() {

    final trophyColor = isDark

        ? Colors.amber

        : const Color(0xFFB77900);

    return Container(
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: iconBackground,

        borderRadius: BorderRadius.circular(18),

        border: Border.all(
          color: accent.withValues(
            alpha: 0.4,
          ),
        ),
      ),

      child: Row(
        children: [

          // TROPHY ICON

          Container(
            width: 65,

            height: 65,

            decoration: BoxDecoration(
              color: trophyColor.withValues(
                alpha: 0.12,
              ),

              borderRadius:
                  BorderRadius.circular(18),

              border: Border.all(
                color: trophyColor.withValues(
                  alpha: 0.3,
                ),
              ),
            ),

            child: Icon(
              Icons.emoji_events_rounded,

              color: trophyColor,

              size: 40,
            ),
          ),

          const SizedBox(width: 15),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Text(
                  'YOU DID IT!',

                  style: TextStyle(
                    color: textColor,

                    fontSize: 20,

                    fontWeight: FontWeight.w900,
                  ),
                ),

                const SizedBox(height: 7),

                Text(
                  'Every workout brings you one '
                  'step closer to your goals.',

                  style: TextStyle(
                    color: secondaryText,

                    fontSize: 13,

                    height: 1.5,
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
  // WORKOUT SAVE STATUS
  // ==========================================

  Widget saveStatusCard() {

    final statusColor = isSaving

        ? accent

        : isSaved

            ? green

            : errorColor;

    return Container(
      padding: const EdgeInsets.all(15),

      decoration: BoxDecoration(
        color: isSaved
            ? successBackground
            : panel,

        borderRadius: BorderRadius.circular(15),

        border: Border.all(
          color: statusColor.withValues(
            alpha: 0.6,
          ),
        ),
      ),

      child: Row(
        children: [

          if (isSaving)

            SizedBox(
              height: 25,

              width: 25,

              child: CircularProgressIndicator(
                color: accent,

                strokeWidth: 3,
              ),
            )

          else

            Icon(
              isSaved

                  ? Icons.cloud_done_outlined

                  : Icons.error_outline,

              color: statusColor,

              size: 28,
            ),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              isSaving

                  ? 'Saving your workout...'

                  : isSaved

                      ? 'Workout saved to your progress!'

                      : 'Unable to save workout.',

              style: TextStyle(
                color: isSaving
                    ? secondaryText
                    : statusColor,

                fontSize: 13,

                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // WORKOUT STATISTICS ITEM
  // ==========================================

  Widget buildStat(
    IconData icon,

    String value,

    String label,

    Color color,
  ) {

    return Column(
      children: [
        Container(
          width: 48,

          height: 48,

          decoration: BoxDecoration(
            color: color.withValues(
              alpha: 0.12,
            ),

            borderRadius:
                BorderRadius.circular(14),
          ),

          child: Icon(
            icon,

            color: color,

            size: 28,
          ),
        ),

        const SizedBox(height: 10),

        Text(
          value,

          style: TextStyle(
            color: textColor,

            fontSize: 28,

            fontWeight: FontWeight.w900,
          ),
        ),

        const SizedBox(height: 5),

        Text(
          label,

          textAlign: TextAlign.center,

          style: TextStyle(
            color: secondaryText,

            fontSize: 10,

            letterSpacing: 1,

            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // FIXED BOTTOM ACTION BAR
  // ==========================================

  Widget actionBar() {

    return Container(
      decoration: BoxDecoration(
        color: navigationBackground,

        border: Border(
          top: BorderSide(
            color: borderColor,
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

                12,

                15,

                12,
              ),

              child: Column(
                mainAxisSize: MainAxisSize.min,

                children: [

                  // ==================================
                  // BACK TO HOME BUTTON
                  // ==================================

                  Container(
                    width: double.infinity,

                    height: 54,

                    decoration: BoxDecoration(
                      gradient: buttonsDisabled

                          ? null

                          : const LinearGradient(
                              colors: [
                                Color(0xFFE047FF),

                                Color(0xFF7900CE),
                              ],
                            ),

                      color: buttonsDisabled

                          ? progressBackground

                          : null,

                      borderRadius:
                          BorderRadius.circular(16),
                    ),

                    child: ElevatedButton.icon(
                      onPressed: buttonsDisabled

                          ? null

                          : backToHome,

                      icon: const Icon(
                        Icons.home_rounded,

                        size: 23,
                      ),

                      label: const Text(
                        'BACK TO HOME',

                        style: TextStyle(
                          fontSize: 16,

                          fontWeight: FontWeight.bold,

                          letterSpacing: 1,
                        ),
                      ),

                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            Colors.transparent,

                        shadowColor:
                            Colors.transparent,

                        foregroundColor:
                            Colors.white,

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
                  ),

                  const SizedBox(height: 10),

                  // ==================================
                  // START NEW WORKOUT BUTTON
                  // ==================================

                  SizedBox(
                    width: double.infinity,

                    height: 48,

                    child: OutlinedButton.icon(
                      onPressed: buttonsDisabled

                          ? null

                          : startNewWorkout,

                      icon: const Icon(
                        Icons.refresh_rounded,
                      ),

                      label: const Text(
                        'START NEW WORKOUT',

                        style: TextStyle(
                          fontSize: 14,

                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      style: OutlinedButton.styleFrom(
                        foregroundColor: accent,

                        disabledForegroundColor:
                            secondaryText,

                        side: BorderSide(
                          color: buttonsDisabled

                              ? borderColor

                              : accent,

                          width: 1.5,
                        ),

                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(16),
                        ),
                      ),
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