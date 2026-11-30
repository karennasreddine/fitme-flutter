import 'package:flutter/material.dart';
import 'splash_screen.dart';
import 'theme_manager.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await ThemeManager.loadTheme();
  } catch (e) {
    debugPrint('Unable to load saved theme: $e');
  }

  runApp(const FitMeApp());
}

class FitMeApp extends StatelessWidget {
  const FitMeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeManager.themeMode,

      builder: (context, mode, child) {
        return MaterialApp(
          title: 'FITME',

          debugShowCheckedModeBanner: false,

          theme: ThemeManager.lightTheme,

          darkTheme: ThemeManager.darkTheme,

          themeMode: mode,

          themeAnimationDuration:
              const Duration(milliseconds: 350),

          themeAnimationCurve: Curves.easeInOut,

          home: const SplashScreen(),
        );
      },
    );
  }
}