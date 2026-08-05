import 'package:flutter/cupertino.dart';

import 'calendar_screen.dart';
import 'statistics_screen.dart';
import 'add_emotion_screen.dart';
import 'profile_screen.dart';
import 'guide_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  @override
  Widget build(BuildContext context) {
    return CupertinoTabScaffold(
      tabBar: CupertinoTabBar(
        items: [
          const BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.book),
            label: 'Guida',
          ),
          const BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.calendar),
            label: 'Calendario',
          ),
          BottomNavigationBarItem(
            icon: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: CupertinoColors.activeBlue.resolveFrom(context),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                CupertinoIcons.add,
                color: CupertinoColors.white,
                size: 22,
              ),
            ),
            label: 'Aggiungi',
          ),
          const BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.chart_bar),
            label: 'Statistiche',
          ),
          const BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.person),
            label: 'Profilo',
          ),
        ],
      ),

      tabBuilder: (context, index) {

        switch (index) {

          case 0:
            return const GuideScreen();

          case 1:
            return CupertinoPageScaffold(
              navigationBar: const CupertinoNavigationBar(
                middle: Text('Calendario'),
              ),
              child: SafeArea(
                child: CalendarScreen(
                  onDayChanged: (_) {},
                ),
              ),
            );

          case 2:
            return AddEmotionScreen(
              selectedDate: DateTime.now(),
            );

          case 3:
            return const StatisticsScreen();

          case 4:
            return const ProfileScreen();

          default:
            return const CupertinoPageScaffold(
              child: Center(
                child: Text('Errore'),
              ),
            );
        }
      },
    );
  }
}
