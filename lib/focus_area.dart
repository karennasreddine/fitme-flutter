import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'workout_plan.dart';

class FocusAreaScreen extends StatefulWidget {
  final String selectedGoal;
  final String fitnessLevel;
  final bool isEditing;

  const FocusAreaScreen({
    super.key,
    required this.selectedGoal,
    required this.fitnessLevel,
    this.isEditing = false,
  });

  @override
  State<FocusAreaScreen> createState() =>
      _FocusAreaScreenState();
}

class _FocusAreaScreenState extends State<FocusAreaScreen> {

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

  Color get navigationBackground => isDark
      ? const Color(0xFF100B17)
      : Colors.white;

  // ==========================================
  // FOCUS AREA DATA
  // ==========================================

  final List<String> focusAreas = [
    'Full Body',
    'Chest',
    'Back',
    'Arms',
    'Shoulders',
    'Abs',
    'Legs',
    'Glutes',
  ];

  final List<String> images = [
    'full_body.png',
    'chest.png',
    'back.png',
    'arms.png',
    'shoulders.png',
    'abs.png',
    'legs.png',
    'glutes.png',
  ];

  final Set<String> selectedAreas = {};

  bool isLoading = true;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    loadSavedAreas();
  }

  // ==========================================
  // LOAD SAVED FOCUS AREAS
  // ==========================================

  Future<void> loadSavedAreas() async {
    try {
      final prefs =
          await SharedPreferences.getInstance();

      final savedAreas =
          prefs.getStringList('selectedAreas') ?? [];

      if (!mounted) return;

      setState(() {
        selectedAreas.clear();

        selectedAreas.addAll(
          savedAreas.where(
            (area) => focusAreas.contains(area),
          ),
        );

        if (selectedAreas.contains('Full Body')) {
          selectedAreas.clear();
          selectedAreas.add('Full Body');
        }

        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      showMessage(
        'Unable to load saved focus areas.',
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
  // SELECT FOCUS AREA
  // ==========================================

  void selectArea(String area) {
    if (isSaving) return;

    setState(() {
      if (selectedAreas.contains(area)) {
        selectedAreas.remove(area);

      } else if (area == 'Full Body') {
        selectedAreas.clear();
        selectedAreas.add('Full Body');

      } else {
        selectedAreas.remove('Full Body');
        selectedAreas.add(area);
      }
    });
  }

  // ==========================================
  // SAVE FOCUS AREAS
  // ==========================================

  Future<void> saveAndContinue() async {
    if (isLoading || isSaving) return;

    if (selectedAreas.isEmpty) {
      showMessage(
        'Please select at least one focus area.',
      );

      return;
    }

    final areas = selectedAreas.toList();

    setState(() {
      isSaving = true;
    });

    try {
      final prefs =
          await SharedPreferences.getInstance();

      final saved = await prefs.setStringList(
        'selectedAreas',
        areas,
      );

      if (!saved) {
        throw Exception(
          'Unable to save focus areas',
        );
      }

      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      // EDITING MODE

      if (widget.isEditing) {
        showMessage(
          'Focus areas updated successfully!',
        );

        Navigator.pop(context, true);

        return;
      }

      // NORMAL WORKOUT SETUP

      Navigator.push(
        context,

        MaterialPageRoute(
          builder: (context) => WorkoutPlanScreen(
            selectedGoal: widget.selectedGoal,

            fitnessLevel: widget.fitnessLevel,

            selectedAreas: areas,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      showMessage(
        'Unable to save your focus areas.',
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

        // APP BAR

        appBar: AppBar(
          backgroundColor: background,

          elevation: 0,

          iconTheme: IconThemeData(
            color: textColor,
          ),

          centerTitle: true,

          title: Text(
            widget.isEditing
                ? 'Edit Focus Areas'
                : 'Focus Area',

            style: TextStyle(
              color: accent,

              fontSize: 25,

              fontWeight: FontWeight.bold,

              letterSpacing: 2,
            ),
          ),
        ),

        // BODY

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
            bottom: false,

            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 450,
                ),

                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),

                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.stretch,

                    children: [

                      // ==================================
                      // STEP PROGRESS BAR
                      // ==================================

                      if (!widget.isEditing) ...[
                        Text(
                          'STEP 3 OF 5',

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
                            value: 0.6,

                            minHeight: 7,

                            backgroundColor:
                                progressBackground,

                            color: accent,
                          ),
                        ),

                        const SizedBox(height: 20),
                      ],

                      // ==================================
                      // FITME LOGO
                      // ==================================

                      if (isDark)

                        Image.asset(
                          'assets/images/focus/fitme_logo.png',

                          height:
                              widget.isEditing ? 60 : 85,

                          fit: BoxFit.contain,

                          errorBuilder:
                              (context, error, stackTrace) {
                            return Icon(
                              Icons.fitness_center,
                              color: accent,
                              size: 55,
                            );
                          },
                        )

                      else

                        Center(
                          child: Container(
                            width: 75,

                            height: 75,

                            decoration: BoxDecoration(
                              color: iconBackground,

                              shape: BoxShape.circle,

                              border: Border.all(
                                color: accent,
                              ),

                              boxShadow: [
                                BoxShadow(
                                  color: accent.withValues(
                                    alpha: 0.10,
                                  ),

                                  blurRadius: 18,
                                ),
                              ],
                            ),

                            child: Icon(
                              Icons.fitness_center_rounded,

                              color: accent,

                              size: 38,
                            ),
                          ),
                        ),

                      const SizedBox(height: 15),

                      // ==================================
                      // SCREEN TITLE
                      // ==================================

                      Text(
                        widget.isEditing

                            ? 'Update Your Focus Areas'

                            : 'Choose your focus area',

                        textAlign: TextAlign.center,

                        style: TextStyle(
                          color: textColor,

                          fontSize: 27,

                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        widget.isEditing

                            ? 'Choose the muscle groups you '
                                'want to train next.'

                            : 'Select the muscle groups '
                                'you want to train.',

                        textAlign: TextAlign.center,

                        style: TextStyle(
                          color: secondaryText,

                          fontSize: 14,

                          height: 1.4,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // FITNESS INFORMATION

                      fitnessInformation(),

                      const SizedBox(height: 20),

                      // ==================================
                      // MUSCLE GROUP GRID
                      // ==================================

                      LayoutBuilder(
                        builder: (context, constraints) {
                          return GridView.builder(
                            shrinkWrap: true,

                            physics:
                                const NeverScrollableScrollPhysics(),

                            itemCount: focusAreas.length,

                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount:
                                  constraints.maxWidth < 260

                                      ? 2

                                      : 3,

                              crossAxisSpacing: 10,

                              mainAxisSpacing: 12,

                              childAspectRatio: 0.85,
                            ),

                            itemBuilder: (context, index) {
                              return buildFocusCard(
                                focusAreas[index],

                                images[index],
                              );
                            },
                          );
                        },
                      ),

                      const SizedBox(height: 18),

                      // SELECTED FOCUS AREAS

                      selectedAreasCard(),

                      // ==================================
                      // EDITING INFORMATION
                      // ==================================

                      if (widget.isEditing) ...[
                        const SizedBox(height: 15),

                        Container(
                          padding:
                              const EdgeInsets.all(14),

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
                                  'Your updated focus areas '
                                  'will apply to new workouts. '
                                  'Your current workout and '
                                  'history will remain unchanged.',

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

                      // ==================================
                      // GYM FOOTER
                      // ==================================

                      if (!widget.isEditing) ...[
                        const SizedBox(height: 20),

                        ClipRRect(
                          borderRadius:
                              BorderRadius.circular(15),

                          child: Image.asset(
                            'assets/images/focus/gym_footer.png',

                            height: 80,

                            fit: BoxFit.cover,

                            errorBuilder:
                                (context, error, stackTrace) {
                              return const SizedBox.shrink();
                            },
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

        // FIXED BOTTOM BUTTONS

        bottomNavigationBar: actionBar(),
      ),
    );
  }

  // ==========================================
  // FITNESS INFORMATION
  // ==========================================

  Widget fitnessInformation() {
    return Container(
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: panel,

        borderRadius: BorderRadius.circular(15),

        border: Border.all(
          color: accent.withValues(alpha: 0.5),
        ),
      ),

      child: Row(
        children: [

          // FITNESS GOAL

          Expanded(
            child: Column(
              children: [
                Icon(
                  Icons.track_changes,

                  color: accent,

                  size: 24,
                ),

                const SizedBox(height: 6),

                Text(
                  'YOUR GOAL',

                  style: TextStyle(
                    color: secondaryText,

                    fontSize: 10,

                    letterSpacing: 1,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  widget.selectedGoal.isEmpty

                      ? 'Not selected'

                      : widget.selectedGoal,

                  textAlign: TextAlign.center,

                  style: TextStyle(
                    color: textColor,

                    fontSize: 14,

                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          Container(
            height: 55,

            width: 1,

            color: borderColor,
          ),

          // FITNESS LEVEL

          Expanded(
            child: Column(
              children: [
                Icon(
                  Icons.bolt_rounded,

                  color: accent,

                  size: 24,
                ),

                const SizedBox(height: 6),

                Text(
                  'FITNESS LEVEL',

                  style: TextStyle(
                    color: secondaryText,

                    fontSize: 10,

                    letterSpacing: 1,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  widget.fitnessLevel,

                  textAlign: TextAlign.center,

                  style: TextStyle(
                    color: textColor,

                    fontSize: 14,

                    fontWeight: FontWeight.bold,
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
  // SELECTED AREAS CARD
  // ==========================================

  Widget selectedAreasCard() {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(15),

      decoration: BoxDecoration(
        color: panel,

        borderRadius: BorderRadius.circular(16),

        border: Border.all(
          color: accent.withValues(alpha: 0.4),
        ),
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          // SELECTED AREAS COUNTER

          Row(
            children: [
              Icon(
                Icons.check_circle_outline,

                color: accent,

                size: 22,
              ),

              const SizedBox(width: 8),

              Expanded(
                child: Text(
                  '${selectedAreas.length} Focus '
                  'Area${selectedAreas.length == 1 ? '' : 's'} Selected',

                  style: TextStyle(
                    color: accent,

                    fontSize: 14,

                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              if (selectedAreas.isNotEmpty)
                TextButton(
                  onPressed: isSaving

                      ? null

                      : () {
                          setState(() {
                            selectedAreas.clear();
                          });
                        },

                  child: Text(
                    'Clear',

                    style: TextStyle(
                      color: secondaryText,

                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 8),

          // EMPTY SELECTION MESSAGE

          if (selectedAreas.isEmpty)

            Text(
              'Select at least one muscle group.',

              style: TextStyle(
                color: secondaryText,

                fontSize: 12,
              ),
            )

          else

            Wrap(
              spacing: 8,

              runSpacing: 8,

              children: selectedAreas.map((area) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,

                    vertical: 7,
                  ),

                  decoration: BoxDecoration(
                    color: isDark

                        ? const Color(0xFF391B4D)

                        : const Color(0xFFEBD9FC),

                    borderRadius:
                        BorderRadius.circular(20),

                    border: Border.all(
                      color: accent.withValues(
                        alpha: 0.5,
                      ),
                    ),
                  ),

                  child: Row(
                    mainAxisSize: MainAxisSize.min,

                    children: [
                      Text(
                        area,

                        style: TextStyle(
                          color: textColor,

                          fontSize: 12,

                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(width: 7),

                      GestureDetector(
                        onTap: isSaving

                            ? null

                            : () => selectArea(area),

                        child: Icon(
                          Icons.close,

                          color: accent,

                          size: 16,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  // ==========================================
  // MUSCLE GROUP CARD
  // ==========================================

  Widget buildFocusCard(
    String area,

    String image,
  ) {
    final isSelected =
        selectedAreas.contains(area);

    return Semantics(
      button: true,

      selected: isSelected,

      label: area,

      child: GestureDetector(
        onTap: isSaving

            ? null

            : () => selectArea(area),

        child: AnimatedContainer(
          duration: const Duration(
            milliseconds: 250,
          ),

          decoration: BoxDecoration(
            color: isSelected

                ? selectedColor

                : isDark

                    ? const Color(0xFF151019)

                    : Colors.white,

            borderRadius:
                BorderRadius.circular(15),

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
                        alpha: isDark ? 0.3 : 0.15,
                      ),

                      blurRadius: 15,
                    ),
                  ]

                : [],
          ),

          child: Stack(
            children: [
              Column(
                children: [

                  // MUSCLE GROUP IMAGE

                  Expanded(
                    child: Padding(
                      padding:
                          const EdgeInsets.fromLTRB(
                        7,
                        7,
                        7,
                        4,
                      ),

                      child: Container(
                        width: double.infinity,

                        decoration: BoxDecoration(
                          color: Colors.black,

                          borderRadius:
                              BorderRadius.circular(10),
                        ),

                        child: ClipRRect(
                          borderRadius:
                              BorderRadius.circular(10),

                          child: Image.asset(
                            'assets/images/focus/$image',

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
                    ),
                  ),

                  // MUSCLE GROUP NAME

                  Padding(
                    padding:
                        const EdgeInsets.fromLTRB(
                      3,
                      4,
                      3,
                      10,
                    ),

                    child: Text(
                      area,

                      textAlign: TextAlign.center,

                      style: TextStyle(
                        color: isSelected

                            ? accent

                            : textColor,

                        fontSize: 12,

                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              // SELECTION CHECKMARK

              Positioned(
                top: 5,

                right: 5,

                child: Container(
                  padding: const EdgeInsets.all(2),

                  decoration: BoxDecoration(
                    shape: BoxShape.circle,

                    color: isDark

                        ? const Color(0xFF151019)

                        : Colors.white,
                  ),

                  child: Icon(
                    isSelected

                        ? Icons.check_circle

                        : Icons.radio_button_unchecked,

                    color: isSelected

                        ? accent

                        : secondaryText,

                    size: 18,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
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
              padding: const EdgeInsets.all(15),

              child: Column(
                mainAxisSize: MainAxisSize.min,

                children: [

                  // CONTINUE / SAVE CHANGES

                  Container(
                    height: 54,

                    width: double.infinity,

                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFFE047FF),

                          Color(0xFF7900CE),
                        ],
                      ),

                      borderRadius:
                          BorderRadius.circular(16),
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
                              BorderRadius.circular(16),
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
                                    fontSize: 16,

                                    fontWeight:
                                        FontWeight.bold,

                                    letterSpacing: 1,
                                  ),
                                ),

                                const SizedBox(width: 12),

                                Icon(
                                  widget.isEditing

                                      ? Icons.check_rounded

                                      : Icons.arrow_forward_rounded,
                                ),
                              ],
                            ),
                    ),
                  ),

                  // CANCEL BUTTON

                  if (widget.isEditing) ...[
                    const SizedBox(height: 8),

                    SizedBox(
                      width: double.infinity,

                      height: 44,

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
                                BorderRadius.circular(15),
                          ),
                        ),

                        child: const Text(
                          'CANCEL',

                          style: TextStyle(
                            fontWeight:
                                FontWeight.bold,

                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}