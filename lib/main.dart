import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/home_screen.dart';
import 'services/settings_service.dart';
import 'services/event_log_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  await SettingsService.instance.load(prefs);
  await EventLogService.instance.load(prefs);
  runApp(const BabyCamApp());
}

class BabyCamApp extends StatelessWidget {
  const BabyCamApp({super.key});

  @override
  Widget build(BuildContext context) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF8B7BD8),
        brightness: Brightness.dark,
      ).copyWith(
        surface: const Color(0xFF14121D),
        primary: const Color(0xFFB7A6FF),
        secondary: const Color(0xFFFFB4A2),
      ),
      scaffoldBackgroundColor: const Color(0xFF0B0A12),
    );
    return MaterialApp(
      title: 'BabyCam',
      debugShowCheckedModeBanner: false,
      theme: base.copyWith(
        textTheme: GoogleFonts.interTextTheme(base.textTheme),
        cardTheme: CardThemeData(
          color: const Color(0xFF1B1828),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: false,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
