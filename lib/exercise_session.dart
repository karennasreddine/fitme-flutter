import 'dart:async';
import 'package:flutter/material.dart';

enum SessionStage {
  ready,
  exercising,
  resting,
  completed,
}

class ExerciseSession extends StatefulWidget {
  final String exerciseName;
  final int totalSets;
  final String reps;
  final String fitnessLevel;

  const ExerciseSession({
    super.key,
    required this.exerciseName,
    required this.totalSets,
    required this.reps,
    required this.fitnessLevel,
  });

  @override
  State<ExerciseSession> createState() =>
      _ExerciseSessionState();
}

class _ExerciseSessionState extends State<ExerciseSession> {

  // ==========================================
  // DARK & LIGHT MODE COLORS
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
      ? Colors.white24
      : const Color(0xFFDCC6ED);

  Color get progressBackground => isDark
      ? Colors.white12
      : const Color(0xFFE5D9EF);

  Color get iconBackground => isDark
      ? const Color(0xFF301344)
      : const Color(0xFFF0E2FC);

  Color get selectedBackground => isDark
      ? const Color(0xFF512269)
      : const Color(0xFFEBD9FC);

  Color get timerBackground => isDark
      ? const Color(0xFF261532)
      : const Color(0xFFF4E9FF);

  Color get navigationBackground => isDark
      ? const Color(0xFF100B17)
      : Colors.white;

  Color get green => isDark
      ? const Color(0xFF4ADE80)
      : const Color(0xFF15803D);

  // ==========================================
  // SESSION DATA
  // ==========================================

  SessionStage stage = SessionStage.ready;

  int completedSets = 0;

  int remainingSeconds = 0;

  int plankSeconds = 0;

  int activeSeconds = 0;

  Timer? restTimer;

  Timer? plankTimer;

  Timer? exerciseTimer;

  bool isPaused = false;

  bool isPlankPaused = false;

  bool isExiting = false;

  // ==========================================
  // SESSION INFORMATION
  // ==========================================

  int get totalSets =>
      widget.totalSets > 0 ? widget.totalSets : 1;

  bool get isPlank =>
      widget.exerciseName.toLowerCase() == 'plank';

  bool get finished =>
      stage == SessionStage.completed;

  bool get resting =>
      stage == SessionStage.resting;

  bool get exercising =>
      stage == SessionStage.exercising;

  int get currentSet =>
      finished ? totalSets : completedSets + 1;

  double get progress =>
      (completedSets / totalSets)
          .clamp(0.0, 1.0)
          .toDouble();

  // ==========================================
  // PLANK DURATION
  // ==========================================

  int get plankDuration {
    final duration = int.tryParse(widget.reps);

    if (duration != null && duration > 0) {
      return duration;
    }

    if (widget.fitnessLevel == 'Beginner') {
      return 20;
    }

    if (widget.fitnessLevel == 'Intermediate') {
      return 30;
    }

    return 45;
  }

  // ==========================================
  // REST DURATION
  // ==========================================

  int get restDuration {

    if (widget.fitnessLevel == 'Beginner') {
      return 60;
    }

    if (widget.fitnessLevel == 'Intermediate') {
      return 45;
    }

    return 30;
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
        '${images[widget.exerciseName] ?? 'focus/full_body.png'}';
  }

  // ==========================================
  // FORMAT TIME
  // ==========================================

  String formatTime(int seconds) {
    final minutes =
        (seconds ~/ 60).toString().padLeft(2, '0');

    final secs =
        (seconds % 60).toString().padLeft(2, '0');

    return '$minutes:$secs';
  }

  // ==========================================
  // START SET
  // ==========================================

  void startSet() {

    if (stage != SessionStage.ready ||
        completedSets >= totalSets ||
        isExiting) {
      return;
    }

    restTimer?.cancel();

    plankTimer?.cancel();

    exerciseTimer?.cancel();

    setState(() {

      stage = SessionStage.exercising;

      activeSeconds = 0;

      remainingSeconds = 0;

      isPaused = false;

      isPlankPaused = false;

      plankSeconds = isPlank
          ? plankDuration
          : 0;
    });

    if (isPlank) {

      startPlankTimer();

    } else {

      startExerciseTimer();
    }
  }

  // ==========================================
  // NORMAL EXERCISE TIMER
  // ==========================================

  void startExerciseTimer() {

    exerciseTimer?.cancel();

    exerciseTimer = Timer.periodic(
      const Duration(seconds: 1),

      (timer) {

        if (!mounted || !exercising) {

          timer.cancel();

          return;
        }

        if (isExiting) return;

        setState(() {

          activeSeconds++;
        });
      },
    );
  }

  // ==========================================
  // COMPLETE ONE SET
  // ==========================================

  void completeSet() {

    if (!exercising ||
        completedSets >= totalSets ||
        isExiting) {

      return;
    }

    if (isPlank && plankSeconds > 0) {
      return;
    }

    exerciseTimer?.cancel();

    plankTimer?.cancel();

    final nextCompleted = completedSets + 1;

    // ALL SETS COMPLETED

    if (nextCompleted >= totalSets) {

      setState(() {

        completedSets = totalSets;

        stage = SessionStage.completed;

        remainingSeconds = 0;

        plankSeconds = 0;

        isPaused = false;

        isPlankPaused = false;
      });

      return;
    }

    // START REST

    setState(() {

      completedSets = nextCompleted;

      stage = SessionStage.resting;

      remainingSeconds = restDuration;

      plankSeconds = 0;

      isPaused = false;

      isPlankPaused = false;
    });

    startRestTimer();
  }

  // ==========================================
  // REST TIMER
  // ==========================================

  void startRestTimer() {

    if (!resting) return;

    restTimer?.cancel();

    restTimer = Timer.periodic(
      const Duration(seconds: 1),

      (timer) {

        if (!mounted || !resting) {

          timer.cancel();

          return;
        }

        if (isPaused || isExiting) return;

        if (remainingSeconds <= 1) {

          finishRest();

        } else {

          setState(() {

            remainingSeconds--;
          });
        }
      },
    );
  }

  // ==========================================
  // FINISH REST
  // ==========================================

  void finishRest() {

    if (!resting || isExiting) return;

    restTimer?.cancel();

    setState(() {

      remainingSeconds = 0;

      isPaused = false;

      stage = SessionStage.ready;
    });
  }

  // ==========================================
  // PAUSE / RESUME REST
  // ==========================================

  void pauseOrResumeRest() {

    if (!resting || isExiting) return;

    setState(() {

      isPaused = !isPaused;
    });
  }

  // ==========================================
  // RESTART REST
  // ==========================================

  void restartRest() {

    if (!resting || isExiting) return;

    restTimer?.cancel();

    setState(() {

      remainingSeconds = restDuration;

      isPaused = false;
    });

    startRestTimer();
  }

  // ==========================================
  // SKIP REST
  // ==========================================

  void skipRest() {

    finishRest();
  }

  // ==========================================
  // PLANK TIMER
  // ==========================================

  void startPlankTimer() {

    if (!isPlank || !exercising) return;

    plankTimer?.cancel();

    plankTimer = Timer.periodic(
      const Duration(seconds: 1),

      (timer) {

        if (!mounted || !exercising) {

          timer.cancel();

          return;
        }

        if (isPlankPaused || isExiting) return;

        if (plankSeconds <= 1) {

          timer.cancel();

          setState(() {

            plankSeconds = 0;

            isPlankPaused = false;
          });

          completeSet();

        } else {

          setState(() {

            plankSeconds--;
          });
        }
      },
    );
  }

  // ==========================================
  // PAUSE / RESUME PLANK
  // ==========================================

  void pauseOrResumePlank() {

    if (!isPlank ||
        !exercising ||
        isExiting) {

      return;
    }

    setState(() {

      isPlankPaused = !isPlankPaused;
    });
  }

  // ==========================================
  // RESTART PLANK
  // ==========================================

  void restartPlank() {

    if (!isPlank ||
        !exercising ||
        isExiting) {

      return;
    }

    plankTimer?.cancel();

    setState(() {

      plankSeconds = plankDuration;

      isPlankPaused = false;
    });

    startPlankTimer();
  }

  // ==========================================
  // EXIT CONFIRMATION
  // ==========================================

  Future<void> confirmExit() async {

    if (isExiting) return;

    if (finished) {

      isExiting = true;

      Navigator.pop(context, true);

      return;
    }

    if (completedSets == 0 &&
        stage == SessionStage.ready) {

      isExiting = true;

      Navigator.pop(context, false);

      return;
    }

    final previousRestPause = isPaused;

    final previousPlankPause = isPlankPaused;

    setState(() {

      isExiting = true;

      isPaused = true;

      isPlankPaused = true;
    });

    final shouldExit = await showDialog<bool>(
      context: context,

      builder: (dialogContext) {

        return AlertDialog(
          backgroundColor: panel,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),

          title: Text(
            'Leave Workout?',

            style: TextStyle(
              color: textColor,

              fontWeight: FontWeight.bold,
            ),
          ),

          content: Text(
            'This exercise is not completed yet. '
            'Your completed sets in this exercise '
            'will not be saved.',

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
                'KEEP TRAINING',

                style: TextStyle(
                  color: accent,

                  fontWeight: FontWeight.bold,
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

              child: const Text(
                'LEAVE',

                style: TextStyle(
                  color: Colors.redAccent,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted) return;

    if (shouldExit == true) {

      Navigator.pop(context, false);

    } else {

      setState(() {

        isExiting = false;

        isPaused = previousRestPause;

        isPlankPaused = previousPlankPause;
      });
    }
  }

  // ==========================================
  // DISPOSE TIMERS
  // ==========================================

  @override
  void dispose() {

    restTimer?.cancel();

    plankTimer?.cancel();

    exerciseTimer?.cancel();

    super.dispose();
  }

  // ==========================================
  // MAIN SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {

    return PopScope(
      canPop: false,

      onPopInvokedWithResult: (didPop, result) {

        if (!didPop) {

          confirmExit();
        }
      },

      child: Scaffold(
        backgroundColor: background,

        // APP BAR

        appBar: AppBar(
          backgroundColor: background,

          elevation: 0,

          toolbarHeight: 52,

          automaticallyImplyLeading: false,

          leading: IconButton(
            onPressed: confirmExit,

            icon: Icon(
              Icons.arrow_back_rounded,

              color: textColor,
            ),
          ),

          centerTitle: true,

          title: isDark

              ? Image.asset(
                  'assets/images/focus/fitme_logo.png',

                  height: 40,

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

                    fontSize: 25,

                    fontWeight: FontWeight.w900,

                    letterSpacing: 3,
                  ),
                ),

          actions: [
            Padding(
              padding: const EdgeInsets.only(
                right: 15,
              ),

              child: Icon(
                Icons.bolt_rounded,

                color: accent,

                size: 25,
              ),
            ),
          ],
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

                child: LayoutBuilder(
                  builder: (context, constraints) {

                    final compact =
                        constraints.maxHeight < 650;

                    final veryCompact =
                        constraints.maxHeight < 520;

                    final spacing =
                        veryCompact ? 6.0 : 10.0;

                    final timerSize = veryCompact

                        ? 105.0

                        : compact

                            ? 130.0

                            : 155.0;

                    return ListView(
                      padding: EdgeInsets.all(
                        veryCompact ? 10 : 14,
                      ),

                      children: [
                        compactHeader(),

                        SizedBox(height: spacing),

                        exerciseCard(veryCompact),

                        SizedBox(height: spacing),

                        informationCard(),

                        SizedBox(height: spacing),

                        progressCard(),

                        SizedBox(height: spacing),

                        sessionCard(timerSize),

                        const SizedBox(height: 6),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),

        // FIXED BOTTOM BUTTON

        bottomNavigationBar: actionBar(),
      ),
    );
  }

  // ==========================================
  // COMPACT HEADER
  // ==========================================

  Widget compactHeader() {

    return Row(
      children: [
        Expanded(
          child: Text(
            'WORKOUT SESSION',

            style: TextStyle(
              color: accent,

              fontSize: 11,

              letterSpacing: 2,

              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 10,

            vertical: 5,
          ),

          decoration: BoxDecoration(
            color: finished

                ? green.withValues(alpha: 0.12)

                : iconBackground,

            borderRadius: BorderRadius.circular(20),

            border: Border.all(
              color: finished ? green : accent,
            ),
          ),

          child: Text(
            finished

                ? 'COMPLETED'

                : 'SET $currentSet / $totalSets',

            style: TextStyle(
              color: finished ? green : accent,

              fontSize: 10,

              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // EXERCISE CARD
  // ==========================================

  Widget exerciseCard(bool veryCompact) {

    return panelBox(
      Row(
        children: [

          // EXERCISE IMAGE

          Container(
            width: veryCompact ? 52 : 70,

            height: veryCompact ? 52 : 70,

            padding: const EdgeInsets.all(5),

            decoration: BoxDecoration(
              color: isDark

                  ? iconBackground

                  : Colors.black,

              borderRadius:
                  BorderRadius.circular(15),
            ),

            child: Image.asset(
              exerciseImage,

              fit: BoxFit.contain,

              errorBuilder:
                  (context, error, stackTrace) {

                return const Icon(
                  Icons.fitness_center,

                  color: Colors.purpleAccent,

                  size: 30,
                );
              },
            ),
          ),

          const SizedBox(width: 13),

          // EXERCISE NAME AND LEVEL

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Text(
                  widget.exerciseName,

                  style: TextStyle(
                    color: textColor,

                    fontSize: 22,

                    fontWeight: FontWeight.w900,
                  ),
                ),

                const SizedBox(height: 6),

                Row(
                  children: [
                    Icon(
                      Icons.bolt,

                      color: accent,

                      size: 15,
                    ),

                    const SizedBox(width: 5),

                    Flexible(
                      child: Text(
                        widget.fitnessLevel.toUpperCase(),

                        style: TextStyle(
                          color: accent,

                          fontSize: 11,

                          letterSpacing: 1,

                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // EXERCISE INFORMATION
  // ==========================================

  Widget informationCard() {

    return panelBox(
      Row(
        children: [
          Expanded(
            child: infoItem(
              '$totalSets',

              'SETS',
            ),
          ),

          verticalDivider(),

          Expanded(
            child: infoItem(
              isPlank

                  ? '${plankDuration}s'

                  : widget.reps,

              isPlank

                  ? 'DURATION'

                  : 'REPS',
            ),
          ),

          verticalDivider(),

          Expanded(
            child: infoItem(
              '${restDuration}s',

              'REST',
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // SET PROGRESS
  // ==========================================

  Widget progressCard() {

    return panelBox(
      Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Set Progress',

                  style: TextStyle(
                    color: textColor,

                    fontWeight: FontWeight.bold,

                    fontSize: 14,
                  ),
                ),
              ),

              Text(
                '$completedSets / $totalSets',

                style: TextStyle(
                  color: finished ? green : accent,

                  fontSize: 15,

                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 9),

          ClipRRect(
            borderRadius: BorderRadius.circular(10),

            child: LinearProgressIndicator(
              value: progress,

              minHeight: 6,

              color: finished ? green : accent,

              backgroundColor: progressBackground,
            ),
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,

                  runSpacing: 8,

                  children: List.generate(
                    totalSets,

                    (index) {

                      final done =
                          index < completedSets;

                      final active =
                          index == completedSets &&
                          !finished;

                      return AnimatedContainer(
                        duration: const Duration(
                          milliseconds: 250,
                        ),

                        width: 31,

                        height: 31,

                        decoration: BoxDecoration(
                          shape: BoxShape.circle,

                          color: done

                              ? green.withValues(
                                  alpha: 0.15,
                                )

                              : active

                                  ? selectedBackground

                                  : progressBackground,

                          border: Border.all(
                            color: done

                                ? green

                                : active

                                    ? accent

                                    : borderColor,
                          ),
                        ),

                        child: Center(
                          child: done

                              ? Icon(
                                  Icons.check_rounded,

                                  color: green,

                                  size: 18,
                                )

                              : Text(
                                  '${index + 1}',

                                  style: TextStyle(
                                    color: active

                                        ? accent

                                        : secondaryText,

                                    fontWeight:
                                        FontWeight.bold,

                                    fontSize: 12,
                                  ),
                                ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              const SizedBox(width: 8),

              Text(
                '${(progress * 100).round()}%',

                style: TextStyle(
                  color: finished ? green : accent,

                  fontSize: 13,

                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // CURRENT SESSION
  // ==========================================

  Widget sessionCard(double timerSize) {

    switch (stage) {

      case SessionStage.ready:

        return readyCard();

      case SessionStage.exercising:

        return isPlank

            ? plankCard(timerSize)

            : exercisingCard();

      case SessionStage.resting:

        return restCard(timerSize);

      case SessionStage.completed:

        return completedCard();
    }
  }

  // ==========================================
  // READY FOR SET
  // ==========================================

  Widget readyCard() {

    return panelBox(
      Column(
        children: [
          circleIcon(
            Icons.play_arrow_rounded,

            accent,
          ),

          const SizedBox(height: 9),

          sectionTitle(
            'READY FOR SET $currentSet',
          ),

          const SizedBox(height: 8),

          Text(
            isPlank

                ? 'Hold your plank for $plankDuration seconds.'

                : 'Get ready for ${widget.reps} repetitions.',

            textAlign: TextAlign.center,

            style: TextStyle(
              color: secondaryText,

              fontSize: 13,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Start when you are ready.',

            style: TextStyle(
              color: accent,

              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // SET IN PROGRESS
  // ==========================================

  Widget exercisingCard() {

    return panelBox(
      Column(
        children: [
          sectionTitle(
            'SET $currentSet IN PROGRESS',
          ),

          const SizedBox(height: 10),

          Text(
            widget.reps,

            style: TextStyle(
              color: textColor,

              fontSize: 48,

              fontWeight: FontWeight.w900,

              height: 1.1,
            ),
          ),

          Text(
            'REPETITIONS',

            style: TextStyle(
              color: accent,

              fontSize: 11,

              letterSpacing: 3,

              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 15,

              vertical: 7,
            ),

            decoration: BoxDecoration(
              color: iconBackground,

              borderRadius: BorderRadius.circular(25),
            ),

            child: Row(
              mainAxisSize: MainAxisSize.min,

              children: [
                Icon(
                  Icons.timer_outlined,

                  color: accent,

                  size: 17,
                ),

                const SizedBox(width: 7),

                Text(
                  formatTime(activeSeconds),

                  style: TextStyle(
                    color: textColor,

                    fontSize: 17,

                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          Text(
            'Complete all repetitions with proper form.',

            textAlign: TextAlign.center,

            style: TextStyle(
              color: secondaryText,

              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // REST TIMER CARD
  // ==========================================

  Widget restCard(double timerSize) {

    return panelBox(
      Column(
        children: [
          Text(
            'SET $completedSets COMPLETED ✓',

            style: TextStyle(
              color: green,

              fontWeight: FontWeight.bold,

              fontSize: 10,

              letterSpacing: 1,
            ),
          ),

          const SizedBox(height: 8),

          sectionTitle(
            isPaused

                ? 'REST PAUSED'

                : 'RECOVERY TIME',
          ),

          const SizedBox(height: 5),

          Text(
            'Next: Set $currentSet of $totalSets',

            style: TextStyle(
              color: secondaryText,

              fontSize: 12,
            ),
          ),

          const SizedBox(height: 12),

          circularTimer(
            remainingSeconds,

            restDuration,

            isPaused ? 'PAUSED' : 'REST',

            timerSize,
          ),

          const SizedBox(height: 12),

          // REST TIMER CONTROLS

          Row(
            children: [
              Expanded(
                child: timerButton(
                  isPaused

                      ? Icons.play_arrow_rounded

                      : Icons.pause_rounded,

                  isPaused ? 'RESUME' : 'PAUSE',

                  pauseOrResumeRest,
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: timerButton(
                  Icons.refresh_rounded,

                  'RESTART',

                  restartRest,
                ),
              ),
            ],
          ),

          const SizedBox(height: 7),

          Text(
            'Breathe. Recover. Get ready.',

            textAlign: TextAlign.center,

            style: TextStyle(
              color: secondaryText,

              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // PLANK SESSION
  // ==========================================

  Widget plankCard(double timerSize) {

    return panelBox(
      Column(
        children: [
          sectionTitle(
            isPlankPaused

                ? 'PLANK PAUSED'

                : 'HOLD YOUR PLANK',
          ),

          const SizedBox(height: 6),

          Text(
            'SET $currentSet OF $totalSets',

            style: TextStyle(
              color: secondaryText,

              fontSize: 11,
            ),
          ),

          const SizedBox(height: 12),

          circularTimer(
            plankSeconds,

            plankDuration,

            isPlankPaused ? 'PAUSED' : 'HOLD',

            timerSize,
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: timerButton(
                  isPlankPaused

                      ? Icons.play_arrow_rounded

                      : Icons.pause_rounded,

                  isPlankPaused

                      ? 'RESUME'

                      : 'PAUSE',

                  pauseOrResumePlank,
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: timerButton(
                  Icons.refresh_rounded,

                  'RESTART',

                  restartPlank,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Text(
            'Keep your body straight and breathe normally.',

            textAlign: TextAlign.center,

            style: TextStyle(
              color: secondaryText,

              fontSize: 11,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            'Set completes automatically when time ends.',

            textAlign: TextAlign.center,

            style: TextStyle(
              color: accent,

              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // COMPLETED EXERCISE
  // ==========================================

  Widget completedCard() {

    return panelBox(
      Column(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(
              begin: 0,

              end: 1,
            ),

            duration: const Duration(
              milliseconds: 500,
            ),

            curve: Curves.easeOutBack,

            builder: (context, value, child) {

              return Transform.scale(
                scale: value,

                child: child,
              );
            },

            child: circleIcon(
              Icons.check_rounded,

              green,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            'EXERCISE COMPLETE!',

            textAlign: TextAlign.center,

            style: TextStyle(
              color: green,

              fontSize: 20,

              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'All $totalSets sets completed successfully.',

            textAlign: TextAlign.center,

            style: TextStyle(
              color: secondaryText,

              fontSize: 13,
            ),
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: infoItem(
                  '$completedSets',

                  'SETS DONE',
                ),
              ),

              verticalDivider(),

              Expanded(
                child: infoItem(
                  '100%',

                  'COMPLETED',
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            'One step closer to your goal.',

            style: TextStyle(
              color: accent,

              fontWeight: FontWeight.bold,

              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // FIXED BOTTOM ACTION BUTTON
  // ==========================================

  Widget actionBar() {

    String label;

    IconData icon;

    VoidCallback? action;

    switch (stage) {

      case SessionStage.ready:

        label = 'START SET $currentSet';

        icon = Icons.play_arrow_rounded;

        action = startSet;

        break;

      case SessionStage.exercising:

        if (isPlank) {

          label = isPlankPaused

              ? 'PLANK PAUSED'

              : 'PLANK IN PROGRESS';

          icon = Icons.timer_outlined;

          action = null;

        } else {

          label = 'COMPLETE SET $currentSet';

          icon = Icons.check_rounded;

          action = completeSet;
        }

        break;

      case SessionStage.resting:

        label = 'SKIP REST';

        icon = Icons.skip_next_rounded;

        action = skipRest;

        break;

      case SessionStage.completed:

        label = 'DONE';

        icon = Icons.check_circle_rounded;

        action = () {

          if (isExiting || !finished) return;

          isExiting = true;

          Navigator.pop(context, true);
        };

        break;
    }

    if (isExiting) {

      action = null;
    }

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
              padding: const EdgeInsets.fromLTRB(
                14,
                9,
                14,
                10,
              ),

              child: Container(
                width: double.infinity,

                height: 50,

                decoration: BoxDecoration(
                  gradient: action == null

                      ? null

                      : LinearGradient(
                          colors: finished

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
                      BorderRadius.circular(15),
                ),

                child: ElevatedButton.icon(
                  onPressed: action,

                  icon: Icon(
                    icon,

                    size: 21,
                  ),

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
                          BorderRadius.circular(15),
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

  // ==========================================
  // CIRCULAR TIMER
  // ==========================================

  Widget circularTimer(
    int seconds,

    int duration,

    String label,

    double size,
  ) {

    final value = duration <= 0

        ? 0.0

        : (seconds / duration)
            .clamp(0.0, 1.0)
            .toDouble();

    return Container(
      width: size,

      height: size,

      decoration: BoxDecoration(
        shape: BoxShape.circle,

        color: timerBackground,

        boxShadow: [
          BoxShadow(
            color: accent.withValues(
              alpha: isDark ? 0.12 : 0.08,
            ),

            blurRadius: 20,
          ),
        ],
      ),

      child: Stack(
        alignment: Alignment.center,

        children: [
          SizedBox(
            width: size,

            height: size,

            child: CircularProgressIndicator(
              value: value,

              strokeWidth: 7,

              color: accent,

              backgroundColor:
                  progressBackground,

              strokeCap: StrokeCap.round,
            ),
          ),

          Column(
            mainAxisAlignment:
                MainAxisAlignment.center,

            children: [
              Text(
                formatTime(seconds),

                style: TextStyle(
                  color: textColor,

                  fontSize: size * 0.23,

                  fontWeight: FontWeight.w900,
                ),
              ),

              const SizedBox(height: 3),

              Text(
                label,

                style: TextStyle(
                  color: accent,

                  fontSize: 10,

                  letterSpacing: 2,

                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // REUSABLE PANEL
  // ==========================================

  Widget panelBox(Widget child) {

    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color: panel,

        borderRadius: BorderRadius.circular(18),

        border: Border.all(
          color: accent.withValues(
            alpha: isDark ? 0.28 : 0.20,
          ),
        ),

        boxShadow: isDark

            ? []

            : [
                BoxShadow(
                  color: accent.withValues(
                    alpha: 0.06,
                  ),

                  blurRadius: 12,

                  offset: const Offset(0, 3),
                ),
              ],
      ),

      child: child,
    );
  }

  // ==========================================
  // SECTION TITLE
  // ==========================================

  Widget sectionTitle(String title) {

    return Text(
      title,

      textAlign: TextAlign.center,

      style: TextStyle(
        color: accent,

        fontSize: 16,

        fontWeight: FontWeight.w900,

        letterSpacing: 1,
      ),
    );
  }

  // ==========================================
  // CIRCLE ICON
  // ==========================================

  Widget circleIcon(
    IconData icon,

    Color color,
  ) {

    return Container(
      width: 48,

      height: 48,

      decoration: BoxDecoration(
        shape: BoxShape.circle,

        color: color.withValues(
          alpha: 0.12,
        ),

        border: Border.all(
          color: color,
        ),
      ),

      child: Icon(
        icon,

        color: color,

        size: 27,
      ),
    );
  }

  // ==========================================
  // INFORMATION ITEM
  // ==========================================

  Widget infoItem(
    String value,

    String label,
  ) {

    return Column(
      mainAxisSize: MainAxisSize.min,

      children: [
        Text(
          value,

          style: TextStyle(
            color: textColor,

            fontSize: 20,

            fontWeight: FontWeight.w900,
          ),
        ),

        const SizedBox(height: 3),

        Text(
          label,

          textAlign: TextAlign.center,

          style: TextStyle(
            color: secondaryText,

            fontSize: 9,

            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // VERTICAL DIVIDER
  // ==========================================

  Widget verticalDivider() {

    return Container(
      width: 1,

      height: 32,

      color: borderColor,
    );
  }

  // ==========================================
  // TIMER CONTROL BUTTON
  // ==========================================

  Widget timerButton(
    IconData icon,

    String label,

    VoidCallback action,
  ) {

    return SizedBox(
      height: 40,

      child: OutlinedButton.icon(
        onPressed: isExiting

            ? null

            : action,

        icon: Icon(
          icon,

          size: 17,
        ),

        label: Text(
          label,

          style: const TextStyle(
            fontSize: 11,

            fontWeight: FontWeight.bold,
          ),
        ),

        style: OutlinedButton.styleFrom(
          foregroundColor: accent,

          backgroundColor: isDark

              ? Colors.transparent

              : iconBackground,

          side: BorderSide(
            color: accent,
          ),

          padding: const EdgeInsets.symmetric(
            horizontal: 6,
          ),

          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}