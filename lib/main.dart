import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/diario_screen.dart';
import 'screens/calendar_screen.dart';
import 'screens/statistics_screen.dart';
import 'screens/add_emotion_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(DiarioUmoreApp());
}

class DiarioUmoreApp extends StatelessWidget {
  const DiarioUmoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Diario dell\'Umore',
      theme: AppTheme.lightTheme,
      initialRoute: '/home',
      routes: {
        '/login': (context) => LoginScreen(),
        '/register': (context) => RegisterScreen(),
        '/home': (context) => HomeScreen(),
        '/diario': (context) => DiarioScreen(),
        '/calendario': (context) => CalendarScreen(),
        '/statistiche': (context) => StatisticsScreen(),
        '/aggiungi': (context) => AddEmotionScreen(),
      },
    );
  }
}


