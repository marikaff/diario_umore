import 'package:flutter/cupertino.dart';
import 'calendar_screen.dart';
import 'statistics_screen.dart';



class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Aggiungiamo questa variabile per tracciare il giorno
  DateTime _selectedDay = DateTime.now();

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
            icon: Icon(CupertinoIcons.person),  //! chart_bar invece di person quando rimetto statistics
            label: 'Statistiche',
          ),
        ],
      ),
      tabBuilder: (context, index) {
        switch (index) {
          case 0:
            return CupertinoPageScaffold(
              navigationBar: const CupertinoNavigationBar(middle: Text('Calendario')),
              child: SafeArea(
                child: CalendarScreen(
                  onDayChanged: (day) {
                    setState(() {
                      _selectedDay = day;
                    });
                  },
                ),
              ),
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