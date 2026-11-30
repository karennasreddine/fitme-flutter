import 'package:flutter/material.dart';

class ExerciseDetails extends StatelessWidget {
  final String exerciseName;
  final String muscleGroup;
  final String sets;
  final String reps;

  const ExerciseDetails({
    super.key,
    required this.exerciseName,
    required this.muscleGroup,
    required this.sets,
    required this.reps,
  });

  // ==========================================
  // DARK & LIGHT MODE
  // ==========================================

  bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  Color accent(BuildContext context) =>
      isDark(context)
          ? Colors.purpleAccent
          : const Color(0xFF8B28D1);

  Color background(BuildContext context) =>
      isDark(context)
          ? Colors.black
          : const Color(0xFFF8F5FC);

  Color textColor(BuildContext context) =>
      isDark(context)
          ? Colors.white
          : const Color(0xFF21152D);

  Color secondaryText(BuildContext context) =>
      isDark(context)
          ? Colors.white60
          : const Color(0xFF65566F);

  Color panel(BuildContext context) =>
      isDark(context)
          ? const Color(0xFF19131E)
          : Colors.white;

  Color borderColor(BuildContext context) =>
      isDark(context)
          ? Colors.white24
          : const Color(0xFFDCC6ED);

  Color iconBackground(BuildContext context) =>
      isDark(context)
          ? const Color(0xFF321446)
          : const Color(0xFFF0E2FC);

  Color navigationBackground(BuildContext context) =>
      isDark(context)
          ? const Color(0xFF100B17)
          : Colors.white;

  bool get isPlank => exerciseName == 'Plank';

  // ==========================================
  // INSTRUCTIONS FOR ALL EXERCISES
  // ==========================================

  String getInstructions() {
    final Map<String, String> instructions = {

      'Jumping Jacks':
          '1. Stand straight with your feet together.\n'
          '2. Jump and spread your legs apart.\n'
          '3. Raise your arms above your head.\n'
          '4. Jump back to the starting position.\n'
          '5. Repeat with controlled movements.',

      'Squats':
          '1. Stand with feet shoulder-width apart.\n'
          '2. Keep your chest up and back neutral.\n'
          '3. Bend your knees and lower your hips.\n'
          '4. Push through your feet to stand up.\n'
          '5. Repeat.',

      'Push-ups':
          '1. Start in a plank position.\n'
          '2. Place your hands slightly wider than shoulders.\n'
          '3. Keep your body straight.\n'
          '4. Lower your chest toward the floor.\n'
          '5. Push back up.',

      'Chest Press':
          '1. Lie on a bench holding dumbbells.\n'
          '2. Keep your feet flat on the floor.\n'
          '3. Press the weights upward.\n'
          '4. Slowly lower the weights toward your chest.\n'
          '5. Repeat.',

      'Chest Fly':
          '1. Lie on a bench holding light dumbbells.\n'
          '2. Extend your arms above your chest.\n'
          '3. Keep a slight bend in your elbows.\n'
          '4. Open your arms slowly to the sides.\n'
          '5. Bring the weights back together.',

      'Bent-over Rows':
          '1. Stand with feet hip-width apart.\n'
          '2. Bend your knees slightly.\n'
          '3. Hinge forward at your hips.\n'
          '4. Pull the weights toward your waist.\n'
          '5. Lower them slowly.',

      'Superman':
          '1. Lie face down on the floor.\n'
          '2. Extend your arms forward.\n'
          '3. Lift your arms and legs slightly.\n'
          '4. Hold briefly without straining your back.\n'
          '5. Lower slowly.',

      'Reverse Fly':
          '1. Hold light dumbbells.\n'
          '2. Bend forward at your hips.\n'
          '3. Keep your elbows slightly bent.\n'
          '4. Raise your arms out to the sides.\n'
          '5. Lower slowly.',

      'Bicep Curls':
          '1. Stand holding dumbbells at your sides.\n'
          '2. Keep your elbows close to your body.\n'
          '3. Curl the weights toward your shoulders.\n'
          '4. Slowly lower them.\n'
          '5. Repeat.',

      'Tricep Dips':
          '1. Sit on the edge of a stable bench.\n'
          '2. Place your hands beside your hips.\n'
          '3. Move your hips slightly forward.\n'
          '4. Bend your elbows gently to lower yourself.\n'
          '5. Push back up without shoulder pain.',

      'Hammer Curls':
          '1. Stand holding dumbbells at your sides.\n'
          '2. Keep your palms facing inward.\n'
          '3. Curl the weights toward your shoulders.\n'
          '4. Keep your elbows close to your body.\n'
          '5. Lower slowly.',

      'Shoulder Press':
          '1. Sit or stand holding dumbbells.\n'
          '2. Raise the weights to shoulder level.\n'
          '3. Press the weights overhead.\n'
          '4. Avoid arching your lower back.\n'
          '5. Lower slowly.',

      'Lateral Raises':
          '1. Stand holding light dumbbells.\n'
          '2. Keep a slight bend in your elbows.\n'
          '3. Raise your arms out to the sides.\n'
          '4. Stop around shoulder height.\n'
          '5. Lower slowly.',

      'Front Raises':
          '1. Stand holding light dumbbells.\n'
          '2. Keep your arms slightly bent.\n'
          '3. Raise the weights in front of you.\n'
          '4. Stop around shoulder height.\n'
          '5. Lower slowly.',

      'Crunches':
          '1. Lie on your back with knees bent.\n'
          '2. Keep your feet on the floor.\n'
          '3. Gently lift your shoulders using your abs.\n'
          '4. Avoid pulling on your neck.\n'
          '5. Lower slowly.',

      'Plank':
          '1. Place your forearms on the floor.\n'
          '2. Extend your legs behind you.\n'
          '3. Keep your body in a straight line.\n'
          '4. Tighten your core and breathe normally.\n'
          '5. Hold with proper form.',

      'Leg Raises':
          '1. Lie on your back with legs extended.\n'
          '2. Keep your lower back supported.\n'
          '3. Raise your legs slowly.\n'
          '4. Lower them without arching your back.\n'
          '5. Repeat.',

      'Lunges':
          '1. Stand upright with feet hip-width apart.\n'
          '2. Step forward with one leg.\n'
          '3. Bend both knees in a controlled movement.\n'
          '4. Push back to standing.\n'
          '5. Alternate legs.',

      'Calf Raises':
          '1. Stand with your feet hip-width apart.\n'
          '2. Hold a stable surface if needed.\n'
          '3. Raise your heels off the floor.\n'
          '4. Pause briefly at the top.\n'
          '5. Lower slowly.',

      'Glute Bridges':
          '1. Lie on your back with knees bent.\n'
          '2. Place your feet flat on the floor.\n'
          '3. Tighten your glutes.\n'
          '4. Lift your hips until your body forms a line.\n'
          '5. Lower slowly.',

      'Donkey Kicks':
          '1. Start on your hands and knees.\n'
          '2. Keep your back neutral.\n'
          '3. Lift one leg backward with your knee bent.\n'
          '4. Avoid arching your lower back.\n'
          '5. Lower and switch legs.',

      'Hip Thrusts':
          '1. Sit with your upper back supported by a stable bench.\n'
          '2. Bend your knees and place feet on the floor.\n'
          '3. Lift your hips by squeezing your glutes.\n'
          '4. Keep your ribs down and avoid overextending.\n'
          '5. Lower your hips slowly.',
    };

    return instructions[exerciseName] ??
        'Follow proper exercise technique and maintain controlled movements.';
  }

  // ==========================================
  // SAFETY TIPS
  // ==========================================

  String getSafetyTip() {
    if (exerciseName == 'Squats' ||
        exerciseName == 'Lunges') {

      return 'Keep your knees aligned with your feet '
          'and avoid rushing.';
    }

    if (exerciseName == 'Push-ups' ||
        exerciseName == 'Plank') {

      return 'Keep your core engaged and avoid '
          'letting your hips drop.';
    }

    if (exerciseName == 'Shoulder Press' ||
        exerciseName == 'Lateral Raises' ||
        exerciseName == 'Front Raises') {

      return 'Use manageable weights and avoid '
          'painful shoulder movements.';
    }

    return 'Warm up first, use controlled movements, '
        'and stop if you feel pain.';
  }

  // ==========================================
  // EXERCISE IMAGES
  // ==========================================

  String get exerciseImage {
    const images = {
      'Push-ups': 'workout/push_ups.png',

      'Bicep Curls': 'workout/bicep_curls.png',

      'Plank': 'workout/plank.png',

      'Jumping Jacks': 'focus/full_body.png',

      'Squats': 'focus/legs.png',

      'Chest Press': 'focus/chest.png',

      'Chest Fly': 'focus/chest.png',

      'Bent-over Rows': 'focus/back.png',

      'Superman': 'focus/back.png',

      'Reverse Fly': 'focus/back.png',

      'Tricep Dips': 'focus/arms.png',

      'Hammer Curls': 'focus/arms.png',

      'Shoulder Press': 'focus/shoulders.png',

      'Lateral Raises': 'focus/shoulders.png',

      'Front Raises': 'focus/shoulders.png',

      'Crunches': 'focus/abs.png',

      'Leg Raises': 'focus/abs.png',

      'Lunges': 'focus/legs.png',

      'Calf Raises': 'focus/legs.png',

      'Glute Bridges': 'focus/glutes.png',

      'Donkey Kicks': 'focus/glutes.png',

      'Hip Thrusts': 'focus/glutes.png',
    };

    return 'assets/images/'
        '${images[exerciseName] ?? 'focus/full_body.png'}';
  }

  // ==========================================
  // COMMON MISTAKES
  // ==========================================

  String getCommonMistakes() {
    switch (exerciseName) {

      case 'Push-ups':
      case 'Plank':

        return 'Dropping your hips, arching your back, '
            'or holding your breath.';

      case 'Squats':
      case 'Lunges':

        return 'Lifting your heels, letting your knees '
            'collapse inward, or rushing the movement.';

      case 'Bicep Curls':
      case 'Hammer Curls':

        return 'Swinging your body, moving your elbows, '
            'or using excessive weight.';

      case 'Shoulder Press':

        return 'Arching your lower back or using '
            'weights that are too heavy.';

      case 'Crunches':

        return 'Pulling your neck or using momentum.';

      case 'Glute Bridges':
      case 'Hip Thrusts':

        return 'Overarching your lower back instead '
            'of engaging your glutes.';

      default:

        return 'Rushing the exercise, using poor posture, '
            'holding your breath, or using excessive weight.';
    }
  }

  // ==========================================
  // MAIN SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background(context),

      // APP BAR

      appBar: AppBar(
        backgroundColor: background(context),

        elevation: 0,

        iconTheme: IconThemeData(
          color: textColor(context),
        ),

        centerTitle: true,

        title: isDark(context)

            ? Image.asset(
                'assets/images/focus/fitme_logo.png',

                height: 45,

                fit: BoxFit.contain,

                errorBuilder:
                    (context, error, stackTrace) {
                  return Text(
                    'FITME',

                    style: TextStyle(
                      color: accent(context),

                      fontWeight: FontWeight.w900,

                      letterSpacing: 3,
                    ),
                  );
                },
              )

            : Text(
                'FITME',

                style: TextStyle(
                  color: accent(context),

                  fontSize: 27,

                  fontWeight: FontWeight.w900,

                  letterSpacing: 3,
                ),
              ),
      ),

      // BODY

      body: Container(
        width: double.infinity,

        height: double.infinity,

        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,

            end: Alignment.bottomLeft,

            colors: isDark(context)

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
                  // HEADER
                  // ==================================

                  Text(
                    'EXERCISE GUIDE',

                    textAlign: TextAlign.center,

                    style: TextStyle(
                      color: accent(context),

                      fontSize: 13,

                      fontWeight: FontWeight.bold,

                      letterSpacing: 3,
                    ),
                  ),

                  const SizedBox(height: 18),

                  // ==================================
                  // EXERCISE HERO
                  // ==================================

                  exerciseHero(context),

                  const SizedBox(height: 20),

                  // ==================================
                  // EXERCISE INFORMATION
                  // ==================================

                  exerciseInformation(context),

                  const SizedBox(height: 25),

                  // ==================================
                  // HOW TO PERFORM
                  // ==================================

                  buildSectionTitle(
                    context,

                    'How to Perform',

                    Icons.format_list_numbered,
                  ),

                  const SizedBox(height: 12),

                  instructionsCard(context),

                  const SizedBox(height: 25),

                  // ==================================
                  // COMMON MISTAKES
                  // ==================================

                  buildSectionTitle(
                    context,

                    'Common Mistakes',

                    Icons.warning_amber_rounded,
                  ),

                  const SizedBox(height: 12),

                  commonMistakesCard(context),

                  const SizedBox(height: 25),

                  // ==================================
                  // SAFETY TIPS
                  // ==================================

                  buildSectionTitle(
                    context,

                    'Safety Tips',

                    Icons.health_and_safety_outlined,
                  ),

                  const SizedBox(height: 12),

                  safetyCard(context),

                  const SizedBox(height: 25),

                  // ==================================
                  // MOTIVATIONAL MESSAGE
                  // ==================================

                  buildPanel(
                    context,

                    Row(
                      children: [
                        Icon(
                          Icons.bolt_rounded,

                          color: accent(context),

                          size: 35,
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: Text(
                            'FOCUS ON FORM, '
                            'NOT JUST REPS.',

                            style: TextStyle(
                              color: accent(context),

                              fontSize: 13,

                              letterSpacing: 1,

                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ==================================
                  // GYM FOOTER
                  // ==================================

                  ClipRRect(
                    borderRadius:
                        BorderRadius.circular(15),

                    child: Image.asset(
                      'assets/images/workout/footer.png',

                      height: 90,

                      fit: BoxFit.cover,

                      errorBuilder:
                          (context, error, stackTrace) {
                        return const SizedBox.shrink();
                      },
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),

      // FIXED BOTTOM BUTTON

      bottomNavigationBar: actionBar(context),
    );
  }

  // ==========================================
  // EXERCISE HERO CARD
  // ==========================================

  Widget exerciseHero(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: panel(context),

        borderRadius: BorderRadius.circular(24),

        border: Border.all(
          color: accent(context).withValues(
            alpha: 0.5,
          ),
        ),

        boxShadow: [
          BoxShadow(
            color: accent(context).withValues(
              alpha: isDark(context) ? 0.15 : 0.08,
            ),

            blurRadius: 20,
          ),
        ],
      ),

      child: ClipRRect(
        borderRadius: BorderRadius.circular(23),

        child: Column(
          children: [

            // EXERCISE IMAGE

            Container(
              width: double.infinity,

              height: 180,

              padding: const EdgeInsets.all(12),

              color: Colors.black,

              child: Image.asset(
                exerciseImage,

                fit: BoxFit.contain,

                errorBuilder:
                    (context, error, stackTrace) {
                  return const Icon(
                    Icons.fitness_center,

                    color: Colors.purpleAccent,

                    size: 75,
                  );
                },
              ),
            ),

            // EXERCISE TITLE

            Padding(
              padding: const EdgeInsets.all(18),

              child: Column(
                children: [
                  Text(
                    exerciseName,

                    textAlign: TextAlign.center,

                    style: TextStyle(
                      color: textColor(context),

                      fontSize: 28,

                      fontWeight: FontWeight.w900,
                    ),
                  ),

                  const SizedBox(height: 7),

                  Text(
                    'Learn the correct technique.',

                    textAlign: TextAlign.center,

                    style: TextStyle(
                      color: secondaryText(context),

                      fontSize: 13,
                    ),
                  ),

                  if (isPlank) ...[
                    const SizedBox(height: 12),

                    Container(
                      padding:
                          const EdgeInsets.symmetric(
                        horizontal: 12,

                        vertical: 7,
                      ),

                      decoration: BoxDecoration(
                        color: iconBackground(context),

                        borderRadius:
                            BorderRadius.circular(20),
                      ),

                      child: Row(
                        mainAxisSize: MainAxisSize.min,

                        children: [
                          Icon(
                            Icons.timer_outlined,

                            color: accent(context),

                            size: 17,
                          ),

                          const SizedBox(width: 6),

                          Text(
                            'TIMED EXERCISE',

                            style: TextStyle(
                              color: accent(context),

                              fontSize: 11,

                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // EXERCISE INFORMATION
  // ==========================================

  Widget exerciseInformation(
    BuildContext context,
  ) {
    return buildPanel(
      context,

      Column(
        children: [

          // TARGET MUSCLE GROUP

          Row(
            children: [
              Container(
                width: 50,

                height: 50,

                decoration: BoxDecoration(
                  color: iconBackground(context),

                  borderRadius:
                      BorderRadius.circular(14),
                ),

                child: Icon(
                  Icons.track_changes,

                  color: accent(context),

                  size: 28,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    Text(
                      'TARGET MUSCLE GROUP',

                      style: TextStyle(
                        color: secondaryText(context),

                        fontSize: 10,

                        letterSpacing: 1,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      muscleGroup,

                      style: TextStyle(
                        color: accent(context),

                        fontSize: 20,

                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          Divider(
            color: borderColor(context),

            height: 30,
          ),

          // SETS & REPS

          Row(
            children: [
              Expanded(
                child: buildInfoItem(
                  context,

                  Icons.layers_outlined,

                  'SETS',

                  sets,
                ),
              ),

              Container(
                width: 1,

                height: 60,

                color: borderColor(context),
              ),

              Expanded(
                child: buildInfoItem(
                  context,

                  isPlank

                      ? Icons.timer_outlined

                      : Icons.repeat_rounded,

                  isPlank

                      ? 'DURATION'

                      : 'REPS',

                  isPlank

                      ? '${reps}s'

                      : reps,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // INSTRUCTIONS CARD
  // ==========================================

  Widget instructionsCard(
    BuildContext context,
  ) {
    final instructions =
        getInstructions().split('\n');

    return buildPanel(
      context,

      Column(
        children: List.generate(
          instructions.length,

          (index) {
            return Padding(
              padding: EdgeInsets.only(
                bottom:
                    index == instructions.length - 1
                        ? 0
                        : 17,
              ),

              child: Row(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [

                  // STEP NUMBER

                  Container(
                    width: 32,

                    height: 32,

                    decoration: BoxDecoration(
                      shape: BoxShape.circle,

                      color: isDark(context)

                          ? const Color(0xFF512269)

                          : const Color(0xFFEBD9FC),

                      border: Border.all(
                        color: accent(context),
                      ),
                    ),

                    child: Center(
                      child: Text(
                        '${index + 1}',

                        style: TextStyle(
                          color: isDark(context)

                              ? Colors.white

                              : accent(context),

                          fontSize: 14,

                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  // STEP INSTRUCTIONS

                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(
                        top: 4,
                      ),

                      child: Text(
                        instructions[index].replaceFirst(
                          RegExp(r'^\d+\.\s*'),

                          '',
                        ),

                        style: TextStyle(
                          color: textColor(context),

                          fontSize: 14,

                          height: 1.6,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // ==========================================
  // COMMON MISTAKES CARD
  // ==========================================

  Widget commonMistakesCard(
    BuildContext context,
  ) {
    final warningColor = isDark(context)

        ? Colors.orangeAccent

        : const Color(0xFFB45309);

    return Container(
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: isDark(context)

            ? const Color(0xFF302016)

            : const Color(0xFFFFF4E5),

        borderRadius: BorderRadius.circular(18),

        border: Border.all(
          color: warningColor.withValues(
            alpha: 0.4,
          ),
        ),
      ),

      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          Icon(
            Icons.warning_amber_rounded,

            color: warningColor,

            size: 29,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Text(
                  'What to avoid',

                  style: TextStyle(
                    color: warningColor,

                    fontSize: 15,

                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  getCommonMistakes(),

                  style: TextStyle(
                    color: textColor(context),

                    fontSize: 14,

                    height: 1.6,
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
  // SAFETY CARD
  // ==========================================

  Widget safetyCard(BuildContext context) {
    final safetyColor = isDark(context)

        ? const Color(0xFF4ADE80)

        : const Color(0xFF15803D);

    return Container(
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: isDark(context)

            ? const Color(0xFF143322)

            : const Color(0xFFE8F8ED),

        borderRadius: BorderRadius.circular(18),

        border: Border.all(
          color: safetyColor.withValues(
            alpha: 0.4,
          ),
        ),
      ),

      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          Icon(
            Icons.shield_outlined,

            color: safetyColor,

            size: 30,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Text(
                  'Train safely',

                  style: TextStyle(
                    color: safetyColor,

                    fontSize: 15,

                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  getSafetyTip(),

                  style: TextStyle(
                    color: textColor(context),

                    fontSize: 14,

                    height: 1.6,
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
  // CUSTOM PANEL
  // ==========================================

  Widget buildPanel(
    BuildContext context,

    Widget child,
  ) {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: panel(context),

        borderRadius: BorderRadius.circular(20),

        border: Border.all(
          color: borderColor(context),
        ),

        boxShadow: isDark(context)

            ? []

            : [
                BoxShadow(
                  color: accent(context).withValues(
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
  // SECTION TITLE
  // ==========================================

  Widget buildSectionTitle(
    BuildContext context,

    String title,

    IconData icon,
  ) {
    return Row(
      children: [
        Icon(
          icon,

          color: accent(context),

          size: 26,
        ),

        const SizedBox(width: 10),

        Expanded(
          child: Text(
            title,

            style: TextStyle(
              color: textColor(context),

              fontSize: 21,

              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // INFORMATION ITEM
  // ==========================================

  Widget buildInfoItem(
    BuildContext context,

    IconData icon,

    String label,

    String value,
  ) {
    return Column(
      children: [
        Icon(
          icon,

          color: accent(context),

          size: 26,
        ),

        const SizedBox(height: 8),

        Text(
          value,

          style: TextStyle(
            color: textColor(context),

            fontSize: 26,

            fontWeight: FontWeight.w900,
          ),
        ),

        const SizedBox(height: 5),

        Text(
          label,

          style: TextStyle(
            color: secondaryText(context),

            fontSize: 11,

            letterSpacing: 1.5,

            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // FIXED BOTTOM BUTTON
  // ==========================================

  Widget actionBar(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: navigationBackground(context),

        border: Border(
          top: BorderSide(
            color: borderColor(context),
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
              padding: const EdgeInsets.all(14),

              child: Container(
                width: double.infinity,

                height: 54,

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

                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                  },

                  icon: const Icon(
                    Icons.arrow_back_rounded,

                    size: 22,
                  ),

                  label: const Text(
                    'BACK TO WORKOUT',

                    style: TextStyle(
                      fontSize: 15,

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

                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}