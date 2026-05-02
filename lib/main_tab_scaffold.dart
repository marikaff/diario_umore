// Crea la struttura a schede: Gestisce la barra di navigazione in basso (Tab Bar) per passare tra le sezioni "Calendario" e "Statistiche".

// Aggiunge il tasto "Aggiungi": Posiziona il bottone circolare blu con il "+" al centro dello schermo per inserire nuove emozioni.

// Organizza le pagine: Carica i file delle schermate esterne (CalendarScreen e StatisticsScreen) all'interno dello stile Apple (Cupertino).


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
        // Bottone "+" centrale
        Positioned(
          bottom: 30,
          left: 0,
          right: 0,
          child: Center(
            child: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () {
                Navigator.of(context).push(
                  CupertinoPageRoute(
                    builder: (_) => const AddEmotionScreen(), // ✅ Solo AddEmotionScreen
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
                      offset: const Offset(0, 3),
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