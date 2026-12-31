import 'package:bricks_company_sys/screens/home_shell.dart';
import 'package:flutter/material.dart';

enum Language { english, urdu }

class BrickKilnApp extends StatefulWidget {
  const BrickKilnApp({super.key});

  @override
  State<BrickKilnApp> createState() => _BrickKilnAppState();
}

class _BrickKilnAppState extends State<BrickKilnApp> {
  Language _language = Language.english;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Brick Kiln Management System',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8F4F26),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF6F1E7),
        useMaterial3: true,
        cardTheme: const CardThemeData(
          color: Colors.white,
          elevation: 0,
          margin: EdgeInsets.zero,
        ),
      ),
      home: HomeShell(
        language: _language,
        onLanguageChanged: (language) {
          setState(() {
            _language = language;
          });
        },
      ),
    );
  }
}
