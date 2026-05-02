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
  DateTime _currentSelectedDay = DateTime.now(); // Teniamo traccia del giorno cliccato

  void _showError(String msg) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text("Attenzione"),
        content: Text(msg),
        actions: [CupertinoDialogAction(child: const Text("OK"), onPressed: () => Navigator.pop(context))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        CupertinoTabScaffold(
          tabBar: CupertinoTabBar(
            currentIndex: _currentIndex,
            onTap: (index) => setState(() => _currentIndex = index),
            items: const [
              BottomNavigationBarItem(icon: Icon(CupertinoIcons.calendar), label: 'Calendario'),
              BottomNavigationBarItem(icon: Icon(CupertinoIcons.chart_bar), label: 'Statistiche'),
            ],
          ),
          tabBuilder: (context, index) {
            if (index == 0) {
              return CalendarScreen(onDayChanged: (day) {
                setState(() => _currentSelectedDay = day); // Aggiorna la data quando clicchi sul calendario
              });
            }
            return const StatisticsScreen();
          },
        ),
        
        // IL TASTO PIÙ INTELLIGENTE
        Positioned(
          bottom: 30, left: 0, right: 0,
          child: Center(
            child: CupertinoButton(
              onPressed: () {
                final now = DateTime.now();
                final today = DateTime(now.year, now.month, now.day);
                final selected = DateTime(_currentSelectedDay.year, _currentSelectedDay.month, _currentSelectedDay.day);

                if (selected.isAtSameMomentAs(today)) {
                  // SE È OGGI: Apri la pagina di aggiunta
                  Navigator.of(context).push(
                    CupertinoPageRoute(builder: (_) => AddEmotionScreen(selectedDate: now)),
                  );
                } else {
                  // SE NON È OGGI: Mostra l'errore carino
                  _showError(selected.isAfter(today) 
                    ? "Non puoi inserire emozioni nel futuro!" 
                    : "Puoi inserire emozioni solo per la giornata di oggi.");
                }
              },
              child: Container(
                width: 60, height: 60,
                decoration: BoxDecoration(color: CupertinoColors.activeBlue, shape: BoxShape.circle),
                child: const Icon(CupertinoIcons.add, color: CupertinoColors.white, size: 36),
              ),
            ),
          ),
        ),
      ],
    );
  }
}