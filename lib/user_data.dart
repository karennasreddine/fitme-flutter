import 'package:shared_preferences/shared_preferences.dart';

class UserData {
  static String name = '';
  static String age = '';
  static String height = '';
  static String weight = '';
  static String gender = 'Female';
  static String fitnessLevel = 'Beginner';

  // SAVE PERSONAL INFORMATION

  static Future<void> saveProfile({
    required String name,
    required String age,
    required String height,
    required String weight,
    required String gender,
    required String fitnessLevel,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('name', name);
    await prefs.setString('age', age);
    await prefs.setString('height', height);
    await prefs.setString('weight', weight);
    await prefs.setString('gender', gender);
    await prefs.setString('fitnessLevel', fitnessLevel);

    await loadProfile();
  }

  // LOAD SAVED INFORMATION

  static Future<void> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();

    name = prefs.getString('name') ?? '';
    age = prefs.getString('age') ?? '';
    height = prefs.getString('height') ?? '';
    weight = prefs.getString('weight') ?? '';
    gender = prefs.getString('gender') ?? 'Female';

    fitnessLevel =
        prefs.getString('fitnessLevel') ?? 'Beginner';
  }

  // CHECK IF USER HAS A PROFILE

  static bool get hasProfile => name.isNotEmpty;
}