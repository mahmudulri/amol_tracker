import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'app_theme.dart';
import 'splash_screen.dart';
import 'homepage.dart'; // needed for themeNotifier

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await Hive.openBox('amols');
  await Hive.openBox('records');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier, // from homepage.dart
      builder: (_, mode, __) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          themeMode: mode,

          // ── LIGHT THEME ──────────────────────────────────────────
          theme: ThemeData(
            brightness: Brightness.light,
            scaffoldBackgroundColor: const Color(0xFFF2F0FF),
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF6B46F5),
              secondary: Color(0xFF00B896),
              surface: Color(0xFFFFFFFF),
            ),
          ),

          // ── DARK THEME ───────────────────────────────────────────
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF0A0A0F),
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF7B5CFA),
              secondary: Color(0xFF3EFFD8),
              surface: Color(0xFF13131A),
            ),
          ),

          home: const SplashScreen(),
        );
      },
    );
  }
}
