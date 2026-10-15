import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'theme/theme_notifier.dart';
import 'presentation/entery_points/auth_entery_point.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const SukoonApp());
}

class SukoonApp extends StatefulWidget {
  const SukoonApp({super.key});

  @override
  State<SukoonApp> createState() => _SukoonAppState();
}

class _SukoonAppState extends State<SukoonApp> {
  Locale currentLocale = const Locale('ar');

  void changeLanguage() {
    setState(() {
      currentLocale = currentLocale.languageCode == 'ar'
          ? const Locale('en')
          : const Locale('ar');
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, mode, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Sukoon Healthy',

          // ============================================================
          // LANGUAGE
          // ============================================================
          locale: currentLocale,

          // ============================================================
          // THEME MODE
          // ============================================================
          themeMode: mode,

          // ============================================================
          // LIGHT THEME
          // ============================================================
          theme: ThemeData(
            brightness: Brightness.light,
            useMaterial3: true,

            scaffoldBackgroundColor: const Color(0xFFFAF6EF),

            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF7C9885),
              brightness: Brightness.light,
            ),

            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFFFAF6EF),
              foregroundColor: Color(0xFF1A1A1A),
              elevation: 0,
              centerTitle: true,
            ),

            cardColor: Colors.white,

            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(20)),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(20)),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(20)),
                borderSide: BorderSide(color: Color(0xFF7C9885), width: 1.5),
              ),
            ),
          ),

          // ============================================================
          // DARK THEME
          // ============================================================
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            useMaterial3: true,

            scaffoldBackgroundColor: const Color(0xFF121815),

            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF7C9885),
              brightness: Brightness.dark,
            ),

            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF121815),
              foregroundColor: Colors.white,
              elevation: 0,
              centerTitle: true,
            ),

            cardColor: const Color(0xFF1C241F),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: const Color(0xFF1C241F),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(20)),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(20)),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(20)),
                borderSide: BorderSide(color: Color(0xFF7C9885), width: 1.5),
              ),
            ),
          ),

          // ============================================================
          // AUTH ENTRY POINT
          // ============================================================
          home: const AuthEntryPoint(),
        );
      },
    );
  }
}
