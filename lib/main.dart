import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'services/notification_service.dart';
import 'services/language_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await NotificationService.init();
  final savedLanguage = await LanguageService.loadLanguage();

  runApp(MyApp(languageCode: savedLanguage));
}

class MyApp extends StatefulWidget {
  final String languageCode;

  const MyApp({super.key, required this.languageCode});

  static void setLocale(BuildContext context, String newLanguageCode) {
    final state = context.findAncestorStateOfType<_MyAppState>();
    state?.changeLanguage(newLanguageCode);
  }

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late String _languageCode;

  @override
  void initState() {
    super.initState();
    _languageCode = widget.languageCode;
  }

  void changeLanguage(String newLanguageCode) {
    setState(() {
      _languageCode = newLanguageCode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Meeting Silent Scheduler',

      theme: ThemeData(
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: const Color(0xFFF5F7FB),

        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.indigo,
          foregroundColor: Colors.white,
          centerTitle: false,
          elevation: 0,
        ),

        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Colors.indigo,
          foregroundColor: Colors.white,
        ),

        cardTheme: CardThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          elevation: 3,
        ),
      ),

      home: HomeScreen(languageCode: _languageCode),
    );
  }
}