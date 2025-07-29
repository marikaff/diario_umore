import 'package:flutter/cupertino.dart';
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
    return CupertinoApp(
      title: 'Diario dell\'Umore',
      theme: AppTheme.cupertinoTheme, // Usa il tema Cupertino
      debugShowCheckedModeBanner: false,
      initialRoute: '/home',
      routes: {
        '/login': (context) => CupertinoPageScaffold(
              navigationBar: CupertinoNavigationBar(
                middle: Text('Login'),
              ),
              child: SafeArea(
                child: SingleChildScrollView(
                  child: LoginScreen(),
                ),
              ),
            ),
        '/register': (context) => CupertinoPageScaffold(
              navigationBar: CupertinoNavigationBar(
                middle: Text('Registrazione'),
              ),
              child: SafeArea(
                child: SingleChildScrollView(
                  child: RegisterScreen(),
                ),
              ),
            ),
        '/home': (context) => CupertinoPageScaffold(
              navigationBar: CupertinoNavigationBar(
                middle: Text('Home'),
              ),
              child: SafeArea(
                child: HomeScreen(),
              ),
            ),
        '/diario': (context) => CupertinoPageScaffold(
              navigationBar: CupertinoNavigationBar(
                middle: Text('Diario'),
              ),
              child: SafeArea(
                child: SingleChildScrollView(
                  child: DiarioScreen(),
                ),
              ),
            ),
        '/calendario': (context) => CupertinoPageScaffold(
              navigationBar: CupertinoNavigationBar(
                middle: Text('Calendario'),
              ),
              child: SafeArea(
                child: CalendarScreen(),
              ),
            ),
        '/statistiche': (context) => CupertinoPageScaffold(
              navigationBar: CupertinoNavigationBar(
                middle: Text('Statistiche'),
              ),
              child: SafeArea(
                child: SingleChildScrollView(
                  child: StatisticsScreen(),
                ),
              ),
            ),
        '/aggiungi': (context) => CupertinoPageScaffold(
              navigationBar: CupertinoNavigationBar(
                middle: Text('Aggiungi Emozione'),
                trailing: CupertinoButton(
                  padding: EdgeInsets.zero,
                  child: Text('Fatto'),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              child: SafeArea(
                child: SingleChildScrollView(
                  child: AddEmotionScreen(),
                ),
              ),
            ),
      },
    );
  }
}