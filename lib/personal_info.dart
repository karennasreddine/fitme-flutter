import 'package:flutter/material.dart';
import 'goal_screen.dart';
import 'user_data.dart';

class PersonalInfo extends StatefulWidget {
  final bool isEditing;

  const PersonalInfo({
    super.key,
    this.isEditing = false,
  });

  @override
  State<PersonalInfo> createState() =>
      _PersonalInfoState();
}

class _PersonalInfoState extends State<PersonalInfo> {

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
  // CONTROLLERS
  // ==========================================

  final TextEditingController nameController =
      TextEditingController();

  final TextEditingController ageController =
      TextEditingController();

  final TextEditingController heightController =
      TextEditingController();

  final TextEditingController weightController =
      TextEditingController();

  final GlobalKey<FormState> formKey =
      GlobalKey<FormState>();

  String gender = 'Female';

  String fitnessLevel = 'Beginner';

  bool isLoading = true;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    loadSavedProfile();
  }

  // ==========================================
  // LOAD SAVED PROFILE
  // ==========================================

  Future<void> loadSavedProfile() async {
    try {
      await UserData.loadProfile();

      if (!mounted) return;

      setState(() {
        nameController.text = UserData.name;

        ageController.text = UserData.age;

        heightController.text = UserData.height;

        weightController.text = UserData.weight;

        gender = UserData.gender;

        fitnessLevel = UserData.fitnessLevel;

        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      showMessage(
        'Unable to load saved information.',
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
  // SAVE PROFILE
  // ==========================================

  Future<void> saveAndContinue() async {
    if (isLoading || isSaving) return;

    if (formKey.currentState?.validate() != true) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      isSaving = true;
    });

    try {
      await UserData.saveProfile(
        name: nameController.text.trim(),

        age: ageController.text.trim(),

        height: heightController.text.trim(),

        weight: weightController.text.trim(),

        gender: gender,

        fitnessLevel: fitnessLevel,
      );

      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      // EDIT PROFILE MODE

      if (widget.isEditing) {
        showMessage(
          'Profile updated successfully!',
        );

        Navigator.pop(context, true);

        return;
      }

      // FIRST TIME WORKOUT SETUP

      Navigator.push(
        context,

        MaterialPageRoute(
          builder: (context) => GoalScreen(
            fitnessLevel: fitnessLevel,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      showMessage(
        'Unable to save your information.',
      );
    }
  }

  // ==========================================
  // DISPOSE CONTROLLERS
  // ==========================================

  @override
  void dispose() {
    nameController.dispose();
    ageController.dispose();
    heightController.dispose();
    weightController.dispose();

    super.dispose();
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
                ? 'Edit Profile'
                : 'FITME',

            style: TextStyle(
              color: accent,

              fontSize: 28,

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
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 450,
                ),

                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(25),

                  child: Form(
                    key: formKey,

                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.stretch,

                      children: [

                        // ==================================
                        // STEP PROGRESS
                        // ==================================

                        if (!widget.isEditing) ...[
                          Text(
                            'STEP 1 OF 5',

                            style: TextStyle(
                              color: accent,

                              fontWeight:
                                  FontWeight.bold,

                              letterSpacing: 2,
                            ),
                          ),

                          const SizedBox(height: 12),

                          ClipRRect(
                            borderRadius:
                                BorderRadius.circular(10),

                            child:
                                LinearProgressIndicator(
                              value: 0.2,

                              minHeight: 7,

                              backgroundColor:
                                  progressBackground,

                              color: accent,
                            ),
                          ),

                          const SizedBox(height: 30),
                        ],

                        // ==================================
                        // PROFILE ICON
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
                                    alpha:
                                        isDark ? 0.12 : 0.08,
                                  ),

                                  blurRadius: 18,
                                ),
                              ],
                            ),

                            child: Icon(
                              widget.isEditing

                                  ? Icons
                                      .manage_accounts_outlined

                                  : Icons
                                      .person_outline_rounded,

                              color: accent,

                              size: 50,
                            ),
                          ),
                        ),

                        const SizedBox(height: 25),

                        // SCREEN TITLE

                        Text(
                          widget.isEditing

                              ? 'Edit Your Profile'

                              : 'Tell us about yourself',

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

                              ? 'Update your personal information.'

                              : "Let's personalize your workout plan.",

                          textAlign: TextAlign.center,

                          style: TextStyle(
                            color: secondaryText,

                            fontSize: 14,
                          ),
                        ),

                        const SizedBox(height: 30),

                        // ==================================
                        // FULL NAME
                        // ==================================

                        buildTextField(
                          'Full Name',

                          nameController,

                          Icons.person_outline,

                          validator: (value) {
                            if (value == null ||
                                value.trim().isEmpty) {
                              return 'Please enter your name';
                            }

                            return null;
                          },
                        ),

                        // ==================================
                        // AGE
                        // ==================================

                        buildTextField(
                          'Age',

                          ageController,

                          Icons.cake_outlined,

                          isNumber: true,

                          validator: (value) {
                            final age = int.tryParse(
                              value?.trim() ?? '',
                            );

                            if (age == null ||
                                age <= 0 ||
                                age > 120) {
                              return 'Please enter a valid age';
                            }

                            return null;
                          },
                        ),

                        // ==================================
                        // HEIGHT
                        // ==================================

                        buildTextField(
                          'Height (cm)',

                          heightController,

                          Icons.height,

                          isNumber: true,

                          validator: (value) {
                            final height = double.tryParse(
                              value?.trim() ?? '',
                            );

                            if (height == null ||
                                !height.isFinite ||
                                height <= 0) {
                              return 'Please enter a valid height';
                            }

                            return null;
                          },
                        ),

                        // ==================================
                        // WEIGHT
                        // ==================================

                        buildTextField(
                          'Weight (kg)',

                          weightController,

                          Icons.monitor_weight_outlined,

                          isNumber: true,

                          validator: (value) {
                            final weight = double.tryParse(
                              value?.trim() ?? '',
                            );

                            if (weight == null ||
                                !weight.isFinite ||
                                weight <= 0) {
                              return 'Please enter a valid weight';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 15),

                        // ==================================
                        // GENDER
                        // ==================================

                        Text(
                          'Gender',

                          style: TextStyle(
                            color: textColor,

                            fontSize: 18,

                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 15),

                        Row(
                          children: [
                            Expanded(
                              child: buildGenderCard(
                                'Female',

                                Icons.female,
                              ),
                            ),

                            const SizedBox(width: 15),

                            Expanded(
                              child: buildGenderCard(
                                'Male',

                                Icons.male,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 25),

                        // ==================================
                        // FITNESS LEVEL
                        // ==================================

                        Text(
                          'Fitness Level',

                          style: TextStyle(
                            color: textColor,

                            fontSize: 18,

                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 15),

                        Container(
                          padding:
                              const EdgeInsets.symmetric(
                            horizontal: 15,
                          ),

                          decoration: BoxDecoration(
                            color: panel,

                            borderRadius:
                                BorderRadius.circular(15),

                            border: Border.all(
                              color: accent.withValues(
                                alpha: 0.6,
                              ),
                            ),
                          ),

                          child:
                              DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: fitnessLevel,

                              isExpanded: true,

                              dropdownColor: panel,

                              iconEnabledColor: accent,

                              style: TextStyle(
                                color: textColor,

                                fontSize: 16,
                              ),

                              items: [
                                'Beginner',

                                'Intermediate',

                                'Advanced',
                              ].map((level) {
                                return DropdownMenuItem<String>(
                                  value: level,

                                  child: Text(
                                    level,

                                    style: TextStyle(
                                      color: textColor,
                                    ),
                                  ),
                                );
                              }).toList(),

                              onChanged: isSaving

                                  ? null

                                  : (value) {
                                      if (value != null) {
                                        setState(() {
                                          fitnessLevel =
                                              value;
                                        });
                                      }
                                    },
                            ),
                          ),
                        ),

                        // ==================================
                        // EDITING INFORMATION
                        // ==================================

                        if (widget.isEditing) ...[
                          const SizedBox(height: 20),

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
                                    'Your updated fitness level '
                                    'will apply to new workouts. '
                                    'Your current workout will '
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

                        const SizedBox(height: 35),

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

                                            : Icons
                                                .arrow_forward_rounded,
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
                                  fontWeight:
                                      FontWeight.bold,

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
      ),
    );
  }

  // ==========================================
  // CUSTOM TEXT FIELD
  // ==========================================

  Widget buildTextField(
    String label,

    TextEditingController controller,

    IconData icon, {

    bool isNumber = false,

    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),

      child: TextFormField(
        controller: controller,

        validator: validator,

        enabled: !isSaving,

        cursorColor: accent,

        keyboardType: isNumber

            ? const TextInputType.numberWithOptions(
                decimal: true,
              )

            : TextInputType.text,

        style: TextStyle(
          color: textColor,
        ),

        decoration: InputDecoration(
          labelText: label,

          labelStyle: TextStyle(
            color: secondaryText,
          ),

          floatingLabelStyle: TextStyle(
            color: accent,

            fontWeight: FontWeight.bold,
          ),

          prefixIcon: Icon(
            icon,

            color: accent,
          ),

          filled: true,

          fillColor: panel,

          // NORMAL BORDER

          enabledBorder: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(15),

            borderSide: BorderSide(
              color: accent.withValues(alpha: 0.6),
            ),
          ),

          // DISABLED BORDER

          disabledBorder: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(15),

            borderSide: BorderSide(
              color: borderColor,
            ),
          ),

          // FOCUSED BORDER

          focusedBorder: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(15),

            borderSide: BorderSide(
              color: accent,

              width: 2,
            ),
          ),

          // ERROR BORDER

          errorBorder: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(15),

            borderSide: const BorderSide(
              color: Colors.redAccent,
            ),
          ),

          // FOCUSED ERROR BORDER

          focusedErrorBorder: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(15),

            borderSide: const BorderSide(
              color: Colors.redAccent,

              width: 2,
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // CUSTOM GENDER CARD
  // ==========================================

  Widget buildGenderCard(
    String label,

    IconData icon,
  ) {
    final isSelected = gender == label;

    return Semantics(
      button: true,

      selected: isSelected,

      label: label,

      child: GestureDetector(
        onTap: isSaving

            ? null

            : () {
                setState(() {
                  gender = label;
                });
              },

        child: AnimatedContainer(
          duration: const Duration(
            milliseconds: 250,
          ),

          padding: const EdgeInsets.symmetric(
            vertical: 20,
          ),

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
                        alpha: 0.12,
                      ),

                      blurRadius: 15,
                    ),
                  ]

                : [],
          ),

          child: Column(
            children: [
              Icon(
                icon,

                size: 40,

                color: isSelected

                    ? accent

                    : secondaryText,
              ),

              const SizedBox(height: 10),

              Text(
                label,

                style: TextStyle(
                  color: isSelected && !isDark

                      ? accent

                      : textColor,

                  fontSize: 16,

                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}