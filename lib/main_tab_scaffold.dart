import 'package:flutter/cupertino.dart';
import 'screens/calendar_screen.dart';
import 'screens/statistics_screen.dart';
import 'screens/add_emotion_screen.dart';

class MainTabScaffold extends StatefulWidget {
  const MainTabScaffold({super.key});

  @override
  State<MainTabScaffold> createState() => _MainTabScaffoldState();
}

class _MainTabScaffoldState extends State<MainTabScaffold> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        CupertinoTabScaffold(
          tabBar: CupertinoTabBar(
            currentIndex: _currentIndex,
            onTap: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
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
        ),
        // Bottone "+" centrale sopra la tab bar
        Positioned(
          bottom: 30, // regola in base all'altezza tab bar e margini
          left: 0,
          right: 0,
          child: Center(
            child: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () {
                Navigator.of(context).push(
                  CupertinoPageRoute(
                    builder: (_) => const CupertinoPageScaffold(
                      navigationBar: CupertinoNavigationBar(
                        middle: Text('Aggiungi Emozione'),
                        // eventualmente trailing 'Fatto'
                      ),
                      child: SafeArea(child: AddEmotionScreen()),
                    ),
                  ),
                );
              },
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: CupertinoColors.activeBlue,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: CupertinoColors.black.withOpacity(0.3),
                      blurRadius: 6,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(
                  CupertinoIcons.add,
                  color: CupertinoColors.white,
                  size: 36,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
