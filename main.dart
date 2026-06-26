import 'package:flutter/material.dart';

import 'screens/login/login_screen.dart';
import 'screens/splash_screen.dart';
import 'services/firebase_service.dart';
import 'utils/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await FirebaseService.initialize();
  } catch (e) {
    debugPrint('Firebase Initialization Error: $e');
  }

  runApp(const RiyadhWashApp());
}

class RiyadhWashApp extends StatefulWidget {
  const RiyadhWashApp({super.key});

  @override
  State<RiyadhWashApp> createState() => _RiyadhWashAppState();
}

class _RiyadhWashAppState extends State<RiyadhWashApp> {
  bool _darkMode = false;
  bool _showSplash = true;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Hit Car Wash',
      locale: const Locale('ar', 'SA'),
      themeMode: _darkMode ? ThemeMode.dark : ThemeMode.light,
      theme: AppTheme.build(Brightness.light),
      darkTheme: AppTheme.build(Brightness.dark),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: _showSplash
          ? SplashScreen(
              onFinished: () {
                if (mounted) {
                  setState(() => _showSplash = false);
                }
              },
            )
          : LoginScreen(
              darkMode: _darkMode,
              onThemeChanged: (value) {
                if (mounted) {
                  setState(() => _darkMode = value);
                }
              },
            ),
    );
  }
}