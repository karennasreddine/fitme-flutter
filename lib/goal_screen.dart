import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'focus_area.dart';

class GoalScreen extends StatefulWidget {
  final String fitnessLevel;
  final bool isEditing;

  const GoalScreen({
    super.key,
    required this.fitnessLevel,
    this.isEditing = false,
  });

  @override
  State<GoalScreen> createState() => _GoalScreenState();
}

class _GoalScreenState extends State<GoalScreen> {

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
      ? const Color(0xFF21152D)
      : Colors.white;

  Color get borderColor => isDark
      ? Colors.white24
      : const Color(0xFFDCC6ED);

  Color get selectedColor => isDark
      ? const Color(0xFF512269)
      : const Color(0xFFEBD9FC);

  Color get iconBackground => isDark
      ? const Color(0xFF301344)
      : const Color(0xFFF0E2FC);

  Color get progressBackground => isDark
      ? Colors.white12
      : const Color(0xFFE5D9EF);

  // ==========================================
  // GOAL DATA
  // ==========================================

  String? selectedGoal;

  bool isLoading = true;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    loadSavedGoal();
  }

  // ==========================================
  // LOAD SAVED GOAL
  // ==========================================

  Future<void> loadSavedGoal() async {
    try {
      final prefs =
          await SharedPreferences.getInstance();

      final savedGoal =
          prefs.getString('selectedGoal');

      if (!mounted) return;

      setState(() {
        selectedGoal = savedGoal;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      showMessage(
        'Unable to load your saved goal.',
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
  // SAVE FITNESS GOAL
  // ==========================================

  Future<void> saveAndContinue() async {
    if (isLoading || isSaving) return;

    if (selectedGoal == null) {
      showMessage(
        'Please select your goal.',
      );

      return;
    }

    final goal = selectedGoal!;

    setState(() {
      isSaving = true;
    });

    try {
      final prefs =
          await SharedPreferences.getInstance();

      final saved = await prefs.setString(
        'selectedGoal',
        goal,
      );

      if (!saved) {
        throw Exception(
          'Goal could not be saved',
        );
      }

      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      // EDITING MODE

      if (widget.isEditing) {
        showMessage(
          'Fitness goal updated successfully!',
        );

        Navigator.pop(context, true);

        return;
      }

      // NORMAL WORKOUT SETUP

      Navigator.push(
        context,

        MaterialPageRoute(
          builder: (context) => FocusAreaScreen(
            selectedGoal: goal,

            fitnessLevel: widget.fitnessLevel,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      showMessage(
        'Unable to save your goal.',
      );
    }
  }

  // ==========================================
  // MAIN SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {

    // LOADING SCREEN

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

    return PopScope(
      canPop: !isSaving,

      child: Scaffold(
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

          title: Text(
            widget.isEditing
                ? 'Edit Fitness Goal'
                : 'FITME',

            style: TextStyle(
              color: accent,

              fontWeight: FontWeight.bold,

              fontSize: 28,

              letterSpacing: 2,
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
              begin: Alignment.topLeft,

              end: Alignment.bottomRight,

              colors: isDark

                  ? [
                      Colors.black,

                      const Color(0xFF190B2E),

                      const Color(0xFF350D55),

                      Colors.black,
                    ]

                  : [
                      const Color(0xFFF8F5FC),

                      const Color(0xFFF0E3FC),

                      const Color(0xFFEFE2FA),

                      Colors.white,
                    ],
            ),
          ),

          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 450,
                ),

                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(25),

                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.stretch,

                    children: [

                      // ==================================
                      // STEP PROGRESS BAR
                      // ==================================

                      if (!widget.isEditing) ...[
                        Text(
                          'STEP 2 OF 5',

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
                            value: 0.4,

                            minHeight: 7,

                            backgroundColor:
                                progressBackground,

                            color: accent,
                          ),
                        ),

                        const SizedBox(height: 30),
                      ],

                      // ==================================
                      // GOAL ICON
                      // ==================================

                      Center(
                        child: Container(
                          padding:
                              const EdgeInsets.all(20),

                          decoration: BoxDecoration(
                            shape: BoxShape.circle,

                            color: iconBackground,

                            border: Border.all(
                              color: accent,
                            ),

                            boxShadow: [
                              BoxShadow(
                                color: accent.withValues(
                                  alpha: isDark ? 0.2 : 0.1,
                                ),

                                blurRadius: 20,
                              ),
                            ],
                          ),

                          child: Icon(
                            Icons.track_changes_rounded,

                            color: accent,

                            size: 50,
                          ),
                        ),
                      ),

                      const SizedBox(height: 25),

                      // ==================================
                      // SCREEN TITLE
                      // ==================================

                      Text(
                        widget.isEditing

                            ? 'Update Your Fitness Goal'

                            : "What's your goal?",

                        textAlign: TextAlign.center,

                        style: TextStyle(
                          color: textColor,

                          fontSize: 29,

                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        widget.isEditing

                            ? 'Choose your new fitness goal.'

                            : 'Choose what you want to achieve.',

                        textAlign: TextAlign.center,

                        style: TextStyle(
                          color: secondaryText,

                          fontSize: 15,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ==================================
                      // FITNESS LEVEL
                      // ==================================

                      Container(
                        padding:
                            const EdgeInsets.all(14),

                        decoration: BoxDecoration(
                          color: panel,

                          borderRadius:
                              BorderRadius.circular(12),

                          border: Border.all(
                            color: accent.withValues(
                              alpha: 0.6,
                            ),
                          ),
                        ),

                        child: Row(
                          mainAxisAlignment:
                              MainAxisAlignment.center,

                          children: [
                            Icon(
                              Icons.bolt,

                              color: accent,
                            ),

                            const SizedBox(width: 10),

                            Flexible(
                              child: Text(
                                'Fitness Level: '
                                '${widget.fitnessLevel}',

                                style: TextStyle(
                                  color: accent,

                                  fontSize: 15,

                                  fontWeight:
                                      FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 30),

                      // ==================================
                      // GOAL OPTIONS
                      // ==================================

                      goalCard(
                        'Weight Loss',

                        'Burn calories and get leaner.',

                        Icons.local_fire_department_rounded,
                      ),

                      goalCard(
                        'Muscle Gain',

                        'Build strength and muscle.',

                        Icons.fitness_center,
                      ),

                      goalCard(
                        'Stay Fit',

                        'Maintain a healthy and active lifestyle.',

                        Icons.directions_run_rounded,
                      ),

                      // ==================================
                      // EDITING INFORMATION
                      // ==================================

                      if (widget.isEditing) ...[
                        const SizedBox(height: 5),

                        Container(
                          padding:
                              const EdgeInsets.all(15),

                          decoration: BoxDecoration(
                            color: iconBackground,

                            borderRadius:
                                BorderRadius.circular(15),

                            border: Border.all(
                              color: accent.withValues(
                                alpha: 0.5,
                              ),
                            ),
                          ),

                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,

                                color: accent,

                                size: 25,
                              ),

                              const SizedBox(width: 12),

                              Expanded(
                                child: Text(
                                  'Your updated goal will apply '
                                  'to new workouts. Your current '
                                  'workout and history will '
                                  'remain unchanged.',

                                  style: TextStyle(
                                    color: secondaryText,

                                    fontSize: 12,

                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 25),

                      // ==================================
                      // CONTINUE / SAVE CHANGES
                      // ==================================

                      Container(
                        width: double.infinity,

                        height: 58,

                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFFE047FF),

                              Color(0xFF7900CE),
                            ],
                          ),

                          borderRadius:
                              BorderRadius.circular(18),
                        ),

                        child: ElevatedButton(
                          onPressed: isSaving

                              ? null

                              : saveAndContinue,

                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                Colors.transparent,

                            shadowColor:
                                Colors.transparent,

                            foregroundColor:
                                Colors.white,

                            disabledBackgroundColor:
                                Colors.transparent,

                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(18),
                            ),
                          ),

                          child: isSaving

                              ? const SizedBox(
                                  width: 25,

                                  height: 25,

                                  child:
                                      CircularProgressIndicator(
                                    color: Colors.white,

                                    strokeWidth: 3,
                                  ),
                                )

                              : Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.center,

                                  children: [
                                    Text(
                                      widget.isEditing

                                          ? 'SAVE CHANGES'

                                          : 'CONTINUE',

                                      style: const TextStyle(
                                        fontSize: 17,

                                        fontWeight:
                                            FontWeight.bold,

                                        letterSpacing: 1,
                                      ),
                                    ),

                                    const SizedBox(width: 15),

                                    Icon(
                                      widget.isEditing

                                          ? Icons.check_rounded

                                          : Icons.arrow_forward_rounded,
                                    ),
                                  ],
                                ),
                        ),
                      ),

                      // ==================================
                      // CANCEL BUTTON
                      // ==================================

                      if (widget.isEditing) ...[
                        const SizedBox(height: 15),

                        SizedBox(
                          height: 52,

                          child: OutlinedButton(
                            onPressed: isSaving

                                ? null

                                : () {
                                    Navigator.pop(context);
                                  },

                            style: OutlinedButton.styleFrom(
                              foregroundColor:
                                  secondaryText,

                              side: BorderSide(
                                color: borderColor,
                              ),

                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(18),
                              ),
                            ),

                            child: const Text(
                              'CANCEL',

                              style: TextStyle(
                                fontWeight: FontWeight.bold,

                                letterSpacing: 1,
                              ),
                            ),
                          ),
                        ),
                      ],

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // CUSTOM GOAL CARD
  // ==========================================

  Widget goalCard(
    String title,

    String subtitle,

    IconData icon,
  ) {
    final isSelected = selectedGoal == title;

    return Semantics(
      button: true,

      selected: isSelected,

      label: title,

      child: GestureDetector(
        onTap: isSaving

            ? null

            : () {
                setState(() {
                  selectedGoal = title;
                });
              },

        child: AnimatedContainer(
          duration: const Duration(
            milliseconds: 250,
          ),

          margin:
              const EdgeInsets.only(bottom: 18),

          padding: const EdgeInsets.all(18),

          decoration: BoxDecoration(
            color: isSelected

                ? selectedColor

                : panel,

            borderRadius:
                BorderRadius.circular(18),

            border: Border.all(
              color: isSelected

                  ? accent

                  : borderColor,

              width: 2,
            ),

            boxShadow: isSelected

                ? [
                    BoxShadow(
                      color: accent.withValues(
                        alpha: isDark ? 0.25 : 0.10,
                      ),

                      blurRadius: 18,
                    ),
                  ]

                : [],
          ),

          child: Row(
            children: [

              // GOAL ICON

              Container(
                width: 55,

                height: 55,

                decoration: BoxDecoration(
                  color: isDark

                      ? const Color(0xFF391B4D)

                      : const Color(0xFFF0E2FC),

                  borderRadius:
                      BorderRadius.circular(14),
                ),

                child: Icon(
                  icon,

                  color: accent,

                  size: 32,
                ),
              ),

              const SizedBox(width: 15),

              // GOAL INFORMATION

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    Text(
                      title,

                      style: TextStyle(
                        color: isSelected && !isDark

                            ? accent

                            : textColor,

                        fontSize: 18,

                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      subtitle,

                      style: TextStyle(
                        color: secondaryText,

                        fontSize: 13,

                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 10),

              // SELECTION CHECKMARK

              Icon(
                isSelected

                    ? Icons.check_circle_rounded

                    : Icons.radio_button_unchecked,

                color: isSelected

                    ? accent

                    : secondaryText,

                size: 25,
              ),
            ],
          ),
        ),
      ),
    );
  }
}