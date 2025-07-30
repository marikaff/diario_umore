import 'package:flutter/cupertino.dart';
import 'calendar_screen.dart';
import 'statistics_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoTabScaffold(
      tabBar: CupertinoTabBar(
        items: const [
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.calendar),
            label: 'Calendario',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.chart_bar),
            label: 'Statistiche',
          ),
        ],
      ),
      tabBuilder: (context, index) {
        switch (index) {
          case 0:
            return const CupertinoPageScaffold(
              navigationBar: CupertinoNavigationBar(middle: Text('Calendario')),
              child: SafeArea(child: CalendarScreen()),
            );
          case 1:
            return const CupertinoPageScaffold(
              navigationBar: CupertinoNavigationBar(middle: Text('Statistiche')),
              child: SafeArea(child: StatisticsScreen()),
            );
          default:
            return const CupertinoPageScaffold(
              child: Center(child: Text('Errore: pagina non trovata')),
            );
        }
      },
    );
  }
}