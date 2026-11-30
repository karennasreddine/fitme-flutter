import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'personal_info.dart';
import 'user_data.dart';
import 'goal_screen.dart';
import 'focus_area.dart';
import 'workout_plan.dart';
import 'theme_manager.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  // ==========================================
  // DYNAMIC THEME COLORS
  // ==========================================

  bool get isDark =>
      Theme.of(context).brightness == Brightness.dark;

  Color get accent => isDark
      ? Colors.purpleAccent
      : const Color(0xFF8B28D1);

  Color get panel => isDark
      ? const Color(0xFF19131E)
      : Colors.white;

  Color get background => isDark
      ? Colors.black
      : const Color(0xFFF8F5FC);

  Color get textColor => isDark
      ? Colors.white
      : const Color(0xFF21152D);

  Color get secondaryText => isDark
      ? Colors.white60
      : const Color(0xFF65566F);

  Color get borderColor => isDark
      ? Colors.white12
      : const Color(0xFFE5D9EF);

  Color get iconBackground => isDark
      ? const Color(0xFF321446)
      : const Color(0xFFF0E2FC);

  Color get navigationBackground => isDark
      ? const Color(0xFF100B17)
      : Colors.white;

  Color get selectedBackground => isDark
      ? const Color(0xFF35134C)
      : const Color(0xFFEBD9FC);

  // ==========================================
  // USER DATA
  // ==========================================

  int selectedIndex = 0;

  bool isLoading = true;
  bool isNavigating = false;
  bool hasProfile = false;
  bool hasWorkout = false;

  String userName = '';
  String fitnessGoal = '';
  String fitnessLevel = 'Beginner';

  String workoutGoal = '';
  String workoutLevel = 'Beginner';

  List<String> focusAreas = [];
  List<String> workoutAreas = [];

  int totalWorkouts = 0;
  int totalExercises = 0;

  int currentTotal = 0;
  int currentCompleted = 0;

  List<Map<String, dynamic>> history = [];

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  // ==========================================
  // LOAD SAVED DATA
  // ==========================================

  Future<void> loadDashboard() async {
    try {
      await UserData.loadProfile();

      final prefs =
          await SharedPreferences.getInstance();

      final savedHistory =
          prefs.getStringList('workoutHistory') ?? [];

      final records = <Map<String, dynamic>>[];

      for (final record in savedHistory) {
        try {
          records.add(
            Map<String, dynamic>.from(
              jsonDecode(record),
            ),
          );
        } catch (_) {}
      }

      if (!mounted) return;

      setState(() {
        userName = UserData.name;

        hasProfile = UserData.hasProfile;

        fitnessLevel = UserData.fitnessLevel;

        fitnessGoal =
            prefs.getString('selectedGoal') ?? '';

        focusAreas =
            prefs.getStringList('selectedAreas') ?? [];

        workoutGoal =
            prefs.getString('workoutGoal') ?? '';

        workoutLevel =
            prefs.getString('workoutLevel') ??
                'Beginner';

        workoutAreas =
            prefs.getStringList('workoutAreas') ?? [];

        hasWorkout =
            prefs.getString('savedWorkout') != null &&
            workoutGoal.isNotEmpty &&
            workoutAreas.isNotEmpty;

        currentTotal = hasWorkout
            ? prefs.getInt('totalWorkoutExercises') ?? 0
            : 0;

        currentCompleted = hasWorkout
            ? prefs.getInt('completedWorkoutExercises') ??
                0
            : 0;

        history = records.reversed.toList();

        totalWorkouts = records.length;

        totalExercises = records.fold<int>(
          0,
          (sum, record) =>
              sum +
              ((record['totalExercises'] as num?)
                      ?.toInt() ??
                  0),
        );

        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      showMessage(
        'Unable to load your dashboard.',
      );
    }
  }

  // SHOW MESSAGE

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.deepPurple,

        behavior: SnackBarBehavior.floating,

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  // WORKOUT PROGRESS

  double get workoutProgress {
    if (currentTotal == 0) return 0;

    return (currentCompleted / currentTotal)
        .clamp(0.0, 1.0)
        .toDouble();
  }

  // WORKOUT BUTTON LABEL

  String get workoutButtonLabel {
    if (!hasProfile) {
      return "LET'S START";
    }

    if (hasWorkout) {
      if (currentTotal > 0 &&
          currentCompleted == currentTotal) {
        return 'FINISH WORKOUT';
      }

      if (currentCompleted > 0) {
        return 'CONTINUE WORKOUT';
      }

      return 'START WORKOUT';
    }

    return 'START NEW WORKOUT';
  }

  // OPEN PAGE AND REFRESH

  Future<void> openPage(Widget page) async {
    if (isNavigating) return;

    setState(() {
      isNavigating = true;
    });

    try {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => page,
        ),
      );

      if (!mounted) return;

      await loadDashboard();
    } finally {
      if (mounted) {
        setState(() {
          isNavigating = false;
        });
      }
    }
  }

  // START OR CONTINUE WORKOUT

  Future<void> startWorkout() async {
    if (isLoading || isNavigating) return;

    if (!hasProfile) {
      await openPage(
        const PersonalInfo(),
      );

      return;
    }

    if (hasWorkout) {
      await openPage(
        WorkoutPlanScreen(
          selectedGoal: workoutGoal,
          fitnessLevel: workoutLevel,
          selectedAreas: workoutAreas,
        ),
      );

      return;
    }

    await openPage(
      GoalScreen(
        fitnessLevel: fitnessLevel,
      ),
    );
  }

  // EDIT PERSONAL INFORMATION

  Future<void> editProfile() async {
    await openPage(
      const PersonalInfo(
        isEditing: true,
      ),
    );
  }

  // CHANGE FITNESS GOAL

  Future<void> changeGoal() async {
    await openPage(
      GoalScreen(
        fitnessLevel: fitnessLevel,
        isEditing: true,
      ),
    );
  }

  // CHANGE FOCUS AREAS

  Future<void> changeFocusAreas() async {
    await openPage(
      FocusAreaScreen(
        selectedGoal: fitnessGoal,
        fitnessLevel: fitnessLevel,
        isEditing: true,
      ),
    );
  }

  // SELECT NAVIGATION TAB

  void selectPage(int index) {
    setState(() {
      selectedIndex = index;
    });

    loadDashboard();
  }

  // ==========================================
  // CHANGE APPEARANCE
  // ==========================================

  Future<void> changeAppearance() async {
    final selected = await showModalBottomSheet<bool>(
      context: context,

      backgroundColor: panel,

      isScrollControlled: true,

      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),

      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),

            child: Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                Container(
                  width: 45,
                  height: 5,

                  decoration: BoxDecoration(
                    color: secondaryText,
                    borderRadius:
                        BorderRadius.circular(10),
                  ),
                ),

                const SizedBox(height: 25),

                Container(
                  width: 75,
                  height: 75,

                  decoration: BoxDecoration(
                    color: iconBackground,

                    shape: BoxShape.circle,

                    border: Border.all(
                      color: accent,
                    ),
                  ),

                  child: Icon(
                    Icons.palette_outlined,
                    color: accent,
                    size: 38,
                  ),
                ),

                const SizedBox(height: 15),

                Text(
                  'Appearance',

                  style: TextStyle(
                    color: textColor,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Choose your FITME experience.',

                  textAlign: TextAlign.center,

                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 25),

                appearanceOption(
                  sheetContext,
                  Icons.dark_mode_rounded,
                  'Dark Mode',
                  'Black & purple',
                  true,
                ),

                const SizedBox(height: 12),

                appearanceOption(
                  sheetContext,
                  Icons.light_mode_rounded,
                  'Light Mode',
                  'White & lavender',
                  false,
                ),

                const SizedBox(height: 20),

                Text(
                  'Your preference will be saved automatically.',

                  textAlign: TextAlign.center,

                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );

    if (selected == null || !mounted) return;

    try {
      await ThemeManager.setTheme(selected);

      if (!mounted) return;

      setState(() {});

      showMessage(
        selected
            ? 'Dark Mode activated'
            : 'Light Mode activated',
      );
    } catch (e) {
      showMessage(
        'Unable to change appearance.',
      );
    }
  }

  // APPEARANCE OPTION

  Widget appearanceOption(
    BuildContext sheetContext,
    IconData icon,
    String title,
    String subtitle,
    bool darkMode,
  ) {
    final selected =
        ThemeManager.isDarkMode == darkMode;

    return InkWell(
      borderRadius: BorderRadius.circular(18),

      onTap: () {
        Navigator.pop(
          sheetContext,
          darkMode,
        );
      },

      child: Container(
        padding: const EdgeInsets.all(16),

        decoration: BoxDecoration(
          color: selected
              ? accent.withValues(alpha: 0.10)
              : background,

          borderRadius: BorderRadius.circular(18),

          border: Border.all(
            color: selected
                ? accent
                : borderColor,

            width: selected ? 2 : 1,
          ),
        ),

        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,

              decoration: BoxDecoration(
                color: darkMode
                    ? const Color(0xFF210C31)
                    : const Color(0xFFF0E2FC),

                borderRadius:
                    BorderRadius.circular(14),
              ),

              child: Icon(
                icon,

                color: darkMode
                    ? Colors.purpleAccent
                    : const Color(0xFF8B28D1),

                size: 29,
              ),
            ),

            const SizedBox(width: 15),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [
                  Text(
                    title,

                    style: TextStyle(
                      color: textColor,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    subtitle,

                    style: TextStyle(
                      color: secondaryText,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            Icon(
              selected
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,

              color: selected
                  ? accent
                  : secondaryText,

              size: 25,
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // MAIN SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,

      appBar: AppBar(
        backgroundColor: background,

        elevation: 0,

        automaticallyImplyLeading: false,

        title: Text(
          'FITME',

          style: TextStyle(
            color: accent,
            fontSize: 27,
            fontWeight: FontWeight.w900,
            letterSpacing: 4,
          ),
        ),

        actions: [
          IconButton(
            tooltip: 'Home',

            onPressed: () => selectPage(0),

            icon: Icon(
              Icons.home_rounded,
              color: accent,
              size: 30,
            ),
          ),

          const SizedBox(width: 12),
        ],
      ),

      // BODY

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

              child: isLoading

                  ? Center(
                      child: CircularProgressIndicator(
                        color: accent,
                      ),
                    )

                  : AnimatedSwitcher(
                      duration: const Duration(
                        milliseconds: 300,
                      ),

                      child: buildPage(),
                    ),
            ),
          ),
        ),
      ),

      // BOTTOM NAVIGATION

      bottomNavigationBar: Container(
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

          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 10,
              horizontal: 8,
            ),

            child: Row(
              children: [
                navigationItem(
                  0,
                  Icons.home_rounded,
                  'Home',
                ),

                navigationItem(
                  1,
                  Icons.fitness_center,
                  'Workout',
                ),

                navigationItem(
                  2,
                  Icons.bar_chart_rounded,
                  'Progress',
                ),

                navigationItem(
                  3,
                  Icons.settings_outlined,
                  'Settings',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // SELECT PAGE

  Widget buildPage() {
    switch (selectedIndex) {
      case 1:
        return workoutPage();

      case 2:
        return progressPage();

      case 3:
        return settingsPage();

      default:
        return homePage();
    }
  }

  // ==========================================
  // HOME DASHBOARD
  // ==========================================

  Widget homePage() {
    return ListView(
      key: const ValueKey('home'),

      padding: const EdgeInsets.all(22),

      children: [

        // PERSONALIZED WELCOME

        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [
                  Text(
                    hasProfile
                        ? 'WELCOME BACK'
                        : 'WELCOME TO',

                    style: TextStyle(
                      color: accent,
                      fontSize: 13,
                      letterSpacing: 3,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    hasProfile
                        ? '${userName.split(' ').first}!'
                        : 'FITME',

                    style: TextStyle(
                      color: textColor,
                      fontSize: 38,
                      fontWeight: FontWeight.w900,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    'Your fitness. Your way.',

                    style: TextStyle(
                      color: secondaryText,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            // PROFILE AVATAR

            GestureDetector(
              onTap: editProfile,

              child: Container(
                width: 65,
                height: 65,

                decoration: BoxDecoration(
                  shape: BoxShape.circle,

                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF512269),
                      Color(0xFF210C31),
                    ],
                  ),

                  border: Border.all(
                    color: accent,
                    width: 2,
                  ),

                  boxShadow: [
                    BoxShadow(
                      color: accent.withValues(
                        alpha: 0.25,
                      ),

                      blurRadius: 20,
                    ),
                  ],
                ),

                child: Center(
                  child: hasProfile

                      ? Text(
                          userName.isNotEmpty
                              ? userName[0].toUpperCase()
                              : 'F',

                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 27,
                            fontWeight: FontWeight.bold,
                          ),
                        )

                      : const Icon(
                          Icons.person_outline,
                          color: Colors.purpleAccent,
                          size: 32,
                        ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 30),

        // WORKOUT HERO CARD

        Container(
          height: 270,

          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),

            border: Border.all(
              color: accent,
              width: 1.3,
            ),

            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.25),
                blurRadius: 25,
              ),
            ],
          ),

          child: ClipRRect(
            borderRadius: BorderRadius.circular(26),

            child: Stack(
              fit: StackFit.expand,

              children: [
                Image.asset(
                  'assets/images/workout/footer.png',

                  fit: BoxFit.cover,

                  errorBuilder:
                      (context, error, stackTrace) {
                    return const ColoredBox(
                      color: Color(0xFF321446),
                    );
                  },
                ),

                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,

                      colors: [
                        Colors.transparent,
                        Color(0xAA170824),
                        Colors.black,
                      ],
                    ),
                  ),
                ),

                // BADGE

                Positioned(
                  top: 18,
                  left: 18,

                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),

                    decoration: BoxDecoration(
                      color: const Color(0xFF321446),

                      borderRadius:
                          BorderRadius.circular(30),

                      border: Border.all(
                        color: Colors.purpleAccent,
                      ),
                    ),

                    child: Row(
                      mainAxisSize: MainAxisSize.min,

                      children: [
                        const Icon(
                          Icons.bolt,
                          color: Colors.purpleAccent,
                          size: 17,
                        ),

                        const SizedBox(width: 5),

                        Text(
                          hasWorkout
                              ? 'YOUR WORKOUT'
                              : 'LEVEL UP',

                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // HERO CONTENT

                Positioned(
                  left: 20,
                  right: 20,
                  bottom: 20,

                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [
                      Text(
                        hasWorkout
                            ? 'KEEP\nGOING.'
                            : 'BUILD YOUR\nSTRONGEST SELF.',

                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          height: 1.1,
                        ),
                      ),

                      const SizedBox(height: 18),

                      gradientButton(
                        workoutButtonLabel,
                        Icons.arrow_forward_rounded,
                        startWorkout,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 28),

        // FITNESS JOURNEY

        sectionTitle('YOUR FITNESS JOURNEY'),

        const SizedBox(height: 15),

        panelBox(
          Row(
            children: [
              Expanded(
                child: featureItem(
                  Icons.fitness_center,
                  'TRAIN',
                  () => selectPage(1),
                ),
              ),

              verticalDivider(),

              Expanded(
                child: featureItem(
                  Icons.track_changes,
                  'FOCUS',
                  changeFocusAreas,
                ),
              ),

              verticalDivider(),

              Expanded(
                child: featureItem(
                  Icons.trending_up,
                  'PROGRESS',
                  () => selectPage(2),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 25),

        // CURRENT WORKOUT

        if (hasWorkout) ...[
          sectionTitle('CURRENT WORKOUT'),

          const SizedBox(height: 15),

          currentWorkoutCard(),

          const SizedBox(height: 25),
        ],

        // FITNESS PROFILE

        if (hasProfile) ...[
          sectionTitle('YOUR FITNESS PROFILE'),

          const SizedBox(height: 15),

          panelBox(
            Column(
              children: [
                infoRow(
                  Icons.track_changes,

                  'Fitness Goal',

                  fitnessGoal.isEmpty
                      ? 'Not selected'
                      : fitnessGoal,
                ),

                Divider(color: borderColor),

                infoRow(
                  Icons.bolt,
                  'Fitness Level',
                  fitnessLevel,
                ),

                Divider(color: borderColor),

                infoRow(
                  Icons.fitness_center,

                  'Focus Areas',

                  focusAreas.isEmpty
                      ? 'Not selected'
                      : focusAreas.join(', '),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),
        ],

        // ACHIEVEMENTS

        sectionTitle('YOUR ACHIEVEMENTS'),

        const SizedBox(height: 15),

        Row(
          children: [
            Expanded(
              child: statCard(
                Icons.emoji_events_rounded,
                '$totalWorkouts',
                'WORKOUTS',
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: statCard(
                Icons.fitness_center,
                '$totalExercises',
                'EXERCISES',
              ),
            ),
          ],
        ),

        const SizedBox(height: 25),

        // MOTIVATION

        panelBox(
          Row(
            children: [
              Icon(
                Icons.local_fire_department_rounded,
                color: accent,
                size: 38,
              ),

              const SizedBox(width: 15),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    Text(
                      'Small steps. Big results.',

                      style: TextStyle(
                        color: textColor,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      'Make today count.',

                      style: TextStyle(
                        color: secondaryText,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 15),
      ],
    );
  }

  // ==========================================
  // WORKOUT PAGE
  // ==========================================

  Widget workoutPage() {
    return ListView(
      key: const ValueKey('workout'),

      padding: const EdgeInsets.all(22),

      children: [
        pageTitle(
          'Your Workout',
          'Train smarter. Get stronger.',
        ),

        const SizedBox(height: 25),

        if (hasWorkout)

          currentWorkoutCard()

        else

          panelBox(
            Column(
              children: [
                Icon(
                  Icons.fitness_center,
                  color: accent,
                  size: 75,
                ),

                const SizedBox(height: 20),

                Text(
                  'Ready to train?',

                  style: TextStyle(
                    color: textColor,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  'Create a personalized workout plan.',

                  textAlign: TextAlign.center,

                  style: TextStyle(
                    color: secondaryText,
                  ),
                ),

                const SizedBox(height: 25),

                gradientButton(
                  workoutButtonLabel,
                  Icons.play_arrow_rounded,
                  startWorkout,
                ),
              ],
            ),
          ),

        const SizedBox(height: 25),

        ClipRRect(
          borderRadius: BorderRadius.circular(20),

          child: Image.asset(
            'assets/images/workout/footer.png',

            height: 160,

            fit: BoxFit.cover,

            errorBuilder:
                (context, error, stackTrace) {
              return const SizedBox.shrink();
            },
          ),
        ),
      ],
    );
  }

  // ==========================================
  // CURRENT WORKOUT CARD
  // ==========================================

  Widget currentWorkoutCard() {
    return panelBox(
      Column(
        crossAxisAlignment:
            CrossAxisAlignment.stretch,

        children: [
          infoRow(
            Icons.track_changes,
            'Workout Goal',
            workoutGoal,
          ),

          Divider(color: borderColor),

          infoRow(
            Icons.fitness_center,
            'Focus Areas',
            workoutAreas.join(', '),
          ),

          Divider(color: borderColor),

          infoRow(
            Icons.bolt,
            'Level',
            workoutLevel,
          ),

          const SizedBox(height: 22),

          Row(
            children: [
              Expanded(
                child: Text(
                  'Workout Progress',

                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              Text(
                '$currentCompleted / $currentTotal',

                style: TextStyle(
                  color: accent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          ClipRRect(
            borderRadius: BorderRadius.circular(10),

            child: LinearProgressIndicator(
              value: workoutProgress,

              minHeight: 10,

              color: accent,

              backgroundColor: borderColor,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            '${(workoutProgress * 100).round()}%',

            textAlign: TextAlign.right,

            style: TextStyle(
              color: accent,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          gradientButton(
            workoutButtonLabel,
            Icons.play_arrow_rounded,
            startWorkout,
          ),
        ],
      ),
    );
  }

  // ==========================================
  // PROGRESS PAGE
  // ==========================================

  Widget progressPage() {
    return ListView(
      key: const ValueKey('progress'),

      padding: const EdgeInsets.all(22),

      children: [
        pageTitle(
          'Your Progress',
          'Every workout is a step forward.',
        ),

        const SizedBox(height: 25),

        Row(
          children: [
            Expanded(
              child: statCard(
                Icons.emoji_events_rounded,
                '$totalWorkouts',
                'WORKOUTS',
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: statCard(
                Icons.fitness_center,
                '$totalExercises',
                'EXERCISES',
              ),
            ),
          ],
        ),

        const SizedBox(height: 25),

        if (hasWorkout) ...[
          sectionTitle('CURRENT PROGRESS'),

          const SizedBox(height: 15),

          currentWorkoutCard(),

          const SizedBox(height: 25),
        ],

        sectionTitle('WORKOUT HISTORY'),

        const SizedBox(height: 15),

        if (history.isEmpty)

          panelBox(
            Column(
              children: [
                Icon(
                  Icons.history_rounded,
                  color: accent,
                  size: 65,
                ),

                const SizedBox(height: 15),

                Text(
                  'No completed workouts yet.',

                  textAlign: TextAlign.center,

                  style: TextStyle(
                    color: textColor,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  'Complete your first workout to '
                  'start building your history.',

                  textAlign: TextAlign.center,

                  style: TextStyle(
                    color: secondaryText,
                  ),
                ),
              ],
            ),
          )

        else

          ...history.map(
            (record) => historyCard(record),
          ),

        const SizedBox(height: 20),
      ],
    );
  }

  // ==========================================
  // WORKOUT HISTORY CARD
  // ==========================================

  Widget historyCard(
    Map<String, dynamic> record,
  ) {
    final date = DateTime.tryParse(
      record['date']?.toString() ?? '',
    )?.toLocal();

    final dateText = date == null
        ? 'Unknown date'
        : '${date.day}/${date.month}/${date.year}';

    final areas =
        (record['focusAreas'] as List? ?? [])
            .join(', ');

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),

      child: panelBox(
        Row(
          children: [
            Container(
              width: 50,
              height: 50,

              decoration: BoxDecoration(
                color: iconBackground,

                borderRadius:
                    BorderRadius.circular(15),
              ),

              child: Icon(
                Icons.check_circle_rounded,
                color: accent,
                size: 30,
              ),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [
                  Text(
                    record['goal']?.toString() ??
                        'Workout',

                    style: TextStyle(
                      color: textColor,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    areas,

                    style: TextStyle(
                      color: secondaryText,
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    '$dateText â€¢ '
                    '${record['totalExercises']} exercises',

                    style: TextStyle(
                      color: secondaryText,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            const Icon(
              Icons.emoji_events_rounded,
              color: Colors.amber,
              size: 26,
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // SETTINGS PAGE
  // ==========================================

  Widget settingsPage() {
    return ListView(
      key: const ValueKey('settings'),

      padding: const EdgeInsets.all(22),

      children: [
        pageTitle(
          'Settings',
          'Make FITME yours.',
        ),

        const SizedBox(height: 25),

        // PROFILE CARD

        panelBox(
          Row(
            children: [
              Container(
                width: 65,
                height: 65,

                decoration: BoxDecoration(
                  shape: BoxShape.circle,

                  color: iconBackground,

                  border: Border.all(
                    color: accent,
                  ),
                ),

                child: Icon(
                  Icons.person_rounded,
                  color: accent,
                  size: 35,
                ),
              ),

              const SizedBox(width: 15),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    Text(
                      hasProfile
                          ? userName
                          : 'Your Profile',

                      style: TextStyle(
                        color: textColor,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      hasProfile
                          ? '$fitnessLevel Athlete'
                          : 'Create your fitness profile',

                      style: TextStyle(
                        color: accent,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 25),

        sectionTitle('ACCOUNT & FITNESS'),

        const SizedBox(height: 15),

        panelBox(
          Column(
            children: [
              settingsItem(
                Icons.person_outline,
                'Personal Information',
                'View and update your profile',
                editProfile,
              ),

              Divider(color: borderColor),

              settingsItem(
                Icons.track_changes,

                'Fitness Goal',

                fitnessGoal.isEmpty
                    ? 'Choose your fitness goal'
                    : fitnessGoal,

                changeGoal,
              ),

              Divider(color: borderColor),

              settingsItem(
                Icons.fitness_center,

                'Focus Areas',

                focusAreas.isEmpty
                    ? 'Choose muscle groups'
                    : focusAreas.join(', '),

                changeFocusAreas,
              ),

              Divider(color: borderColor),

              settingsItem(
                Icons.bolt,
                'Fitness Level',
                fitnessLevel,
                editProfile,
              ),
            ],
          ),
        ),

        const SizedBox(height: 25),

        sectionTitle('APPLICATION'),

        const SizedBox(height: 15),

        panelBox(
          Column(
            children: [

              // APPEARANCE

              settingsItem(
                isDark
                    ? Icons.dark_mode_outlined
                    : Icons.light_mode_outlined,

                'Appearance',

                isDark
                    ? 'Dark Mode'
                    : 'Light Mode',

                changeAppearance,
              ),

              Divider(color: borderColor),

              // ABOUT FITME

              settingsItem(
                Icons.info_outline,

                'About FITME',

                'Version 1.0',

                () {
                  showAboutDialog(
                    context: context,

                    applicationName: 'FITME',

                    applicationVersion: '1.0',

                    applicationIcon: Icon(
                      Icons.fitness_center,
                      color: accent,
                      size: 40,
                    ),

                    children: const [
                      Text(
                        'Your Fitness. Your Way.',
                      ),

                      SizedBox(height: 10),

                      Text(
                        'A personalized fitness application '
                        'designed to help you achieve '
                        'your goals.',
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),

        const SizedBox(height: 30),

        Text(
          'FITME â€¢ VERSION 1.0',

          textAlign: TextAlign.center,

          style: TextStyle(
            color: secondaryText,
            letterSpacing: 2,
            fontSize: 11,
          ),
        ),

        const SizedBox(height: 20),
      ],
    );
  }

  // ==========================================
  // REUSABLE WIDGETS
  // ==========================================

  Widget sectionTitle(String title) {
    return Text(
      title,

      style: TextStyle(
        color: textColor,
        fontSize: 15,
        fontWeight: FontWeight.bold,
        letterSpacing: 1,
      ),
    );
  }

  // PAGE TITLE

  Widget pageTitle(
    String title,
    String subtitle,
  ) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [
        Text(
          title,

          style: TextStyle(
            color: textColor,
            fontSize: 32,
            fontWeight: FontWeight.w900,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          subtitle,

          style: TextStyle(
            color: secondaryText,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  // PANEL BOX

  Widget panelBox(Widget child) {
    return Container(
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: panel,

        borderRadius: BorderRadius.circular(22),

        border: Border.all(
          color: accent.withValues(
            alpha: isDark ? 0.35 : 0.20,
          ),
        ),

        boxShadow: isDark

            ? []

            : [
                BoxShadow(
                  color: const Color(0xFF8B28D1)
                      .withValues(alpha: 0.07),

                  blurRadius: 18,

                  offset: const Offset(0, 5),
                ),
              ],
      ),

      child: child,
    );
  }

  // STATISTICS CARD

  Widget statCard(
    IconData icon,
    String value,
    String label,
  ) {
    return panelBox(
      Column(
        children: [
          Icon(
            icon,
            color: accent,
            size: 32,
          ),

          const SizedBox(height: 12),

          Text(
            value,

            style: TextStyle(
              color: textColor,
              fontSize: 32,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            label,

            style: TextStyle(
              color: secondaryText,
              fontSize: 11,
              letterSpacing: 1,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // FEATURE ITEM

  Widget featureItem(
    IconData icon,
    String title,
    VoidCallback action,
  ) {
    return InkWell(
      onTap: action,

      borderRadius: BorderRadius.circular(15),

      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 6,
        ),

        child: Column(
          children: [
            Container(
              width: 50,
              height: 50,

              decoration: BoxDecoration(
                color: iconBackground,

                borderRadius:
                    BorderRadius.circular(15),
              ),

              child: Icon(
                icon,
                color: accent,
                size: 28,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              title,

              style: TextStyle(
                color: textColor,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // VERTICAL DIVIDER

  Widget verticalDivider() {
    return Container(
      width: 1,
      height: 65,

      color: borderColor,
    );
  }

  // INFORMATION ROW

  Widget infoRow(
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

  // GRADIENT BUTTON

  Widget gradientButton(
    String label,
    IconData icon,
    VoidCallback action,
  ) {
    return Container(
      width: double.infinity,
      height: 54,

      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFE047FF),
            Color(0xFF7900CE),
          ],
        ),

        borderRadius: BorderRadius.circular(16),
      ),

      child: ElevatedButton.icon(
        onPressed: isNavigating
            ? null
            : action,

        icon: Icon(icon),

        label: FittedBox(
          fit: BoxFit.scaleDown,

          child: Text(
            label,

            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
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
              Colors.white54,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  // SETTINGS ITEM

  Widget settingsItem(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback action,
  ) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        onTap: action,
        leading: Icon(
          icon,
          color: accent,
          size: 27,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: secondaryText,
            fontSize: 12,
          ),
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: accent,
        ),
      ),
    );
  }

  // ==========================================
  // BOTTOM NAVIGATION ITEM
  // ==========================================

  Widget navigationItem(
    int index,
    IconData icon,
    String label,
  ) {
    final selected = selectedIndex == index;

    return Expanded(
      child: InkWell(
        onTap: () => selectPage(index),

        borderRadius: BorderRadius.circular(15),

        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 5,
          ),

          child: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              AnimatedContainer(
                duration: const Duration(
                  milliseconds: 200,
                ),

                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 7,
                ),

                decoration: BoxDecoration(
                  color: selected
                      ? selectedBackground
                      : Colors.transparent,

                  borderRadius:
                      BorderRadius.circular(20),
                ),

                child: Icon(
                  icon,

                  size: 25,

                  color: selected
                      ? accent
                      : secondaryText,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                label,

                style: TextStyle(
                  color: selected
                      ? accent
                      : secondaryText,

                  fontSize: 11,

                  fontWeight: selected
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}