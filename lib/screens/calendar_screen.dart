import 'package:flutter/cupertino.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:provider/provider.dart';
import 'dart:math';
import '../data/emotion_data.dart';
import '../utils/mood_colors.dart';
import 'add_emotion_screen.dart';

class CalendarScreen extends StatefulWidget {
  final Function(DateTime) onDayChanged;
  const CalendarScreen({super.key, required this.onDayChanged});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }
//   void _showErrorAlert(BuildContext context, String message) {
//   showCupertinoDialog(
//     context: context,
//     builder: (context) => CupertinoAlertDialog(
//       title: const Text("Operazione non consentita"),
//       content: Text(message),
//       actions: [
//         CupertinoDialogAction(
//           child: const Text("Ho capito"),
//           onPressed: () => Navigator.pop(context),
//         ),
//       ],
//     ),
//   );
// }

  @override
  Widget build(BuildContext context) {
    final emotionData = Provider.of<EmotionData>(context);
    final emotions = emotionData.getEntriesForDay(_selectedDay!);
    final textTheme = CupertinoTheme.of(context).textTheme;

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text('Calendario Emozioni', style: textTheme.navTitleTextStyle)
      //   trailing: CupertinoButton(
      //     padding: EdgeInsets.zero,
      //     child: const Icon(CupertinoIcons.add_circled, size: 28),
      //     onPressed: () {
      //       final now = DateTime.now();
      //       // Creiamo versioni "pure" delle date (solo anno, mese, giorno) per il confronto
      //       final today = DateTime(now.year, now.month, now.day);
      //       final selected = DateTime(_selectedDay!.year, _selectedDay!.month, _selectedDay!.day);

      //       if (selected.isAtSameMomentAs(today)) {
      //         // È OGGI: Puoi inserire
      //         Navigator.of(context).push(
      //           CupertinoPageRoute(
      //             builder: (_) => AddEmotionScreen(selectedDate: now),
      //           ),
      //         );
      //       } else if (selected.isAfter(today)) {
      //         // È FUTURO: Errore
      //         _showErrorAlert(context, "Non puoi inserire emozioni per il futuro!");
      //       } else {
      //         // È PASSATO: Errore
      //         _showErrorAlert(context, "Puoi inserire emozioni solo per la giornata di oggi.");
      //       }
      //     },

      //   ),
     ),
      child: SafeArea(
        child: Column(
          children: [
            TableCalendar(
              focusedDay: _focusedDay,
              startingDayOfWeek: StartingDayOfWeek.monday,
              calendarFormat: CalendarFormat.month,
              firstDay: DateTime(2020),
              lastDay: DateTime(2030),
              rowHeight: 52,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              onDaySelected: (selected, focused) {
                setState(() {
                  _selectedDay = selected;
                  _focusedDay = focused;
                });
                widget.onDayChanged(selected);
              },
              calendarBuilders: CalendarBuilders(
                prioritizedBuilder: (context, day, focusedDay) {
                  final dailyEntries = emotionData.getEntriesForDay(day);
                  final isSelected = isSameDay(_selectedDay, day);
                  final isToday = isSameDay(DateTime.now(), day);

                  if (dailyEntries.isEmpty && !isSelected) return null;

                  // LOGICA SOMMATORIA: Raggruppiamo emozioni uguali
                  Map<Color, double> moodCounts = {};
                  for (var entry in dailyEntries) {
                    Color c = getColorForMood(entry.primaryMood);
                    moodCounts[c] = (moodCounts[c] ?? 0) + 1;
                  }

                  return Center(
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: isSelected 
                            ? Border.all(color: CupertinoColors.activeBlue, width: 2.5) 
                            : null,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(2.0),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            if (moodCounts.isNotEmpty)
                              CustomPaint(
                                size: const Size(40, 40),
                                painter: MoodPiePainter(
                                  moodData: moodCounts, 
                                  total: dailyEntries.length.toDouble(),
                                  opacity: 0.5,
                                ),
                              ),
                            Text(
                              '${day.day}',
                              style: TextStyle(
                                color: isToday ? CupertinoColors.activeBlue : CupertinoColors.white,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                fontSize: 16,
                                shadows: moodCounts.isNotEmpty ? const [
                                  Shadow(blurRadius: 4.0, color: CupertinoColors.black)
                                ] : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              calendarStyle: const CalendarStyle(
                defaultTextStyle: TextStyle(color: CupertinoColors.white),
                outsideTextStyle: TextStyle(color: Color(0x33FFFFFF)),
                selectedDecoration: BoxDecoration(color: Color(0x00000000)),
                todayDecoration: BoxDecoration(color: Color(0x00000000)),
              ),
              headerStyle: const HeaderStyle(
                titleCentered: true,
                formatButtonVisible: false,
                titleTextStyle: TextStyle(color: CupertinoColors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(height: 1, color: CupertinoColors.systemGrey4.withOpacity(0.2)),
            ),
            Expanded(
              child: emotions.isEmpty
                  ? Center(child: Text('Nessuna emozione registrata', style: textTheme.textStyle.copyWith(color: CupertinoColors.systemGrey)))
                  : ListView.builder(
                      itemCount: emotions.length,
                      itemBuilder: (context, index) {
                        final entry = emotions[index];
                        final moodColor = getColorForMood(entry.primaryMood);
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: moodColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: moodColor.withOpacity(0.2)),
                          ),
                          child: Row(
                            children: [
                              Icon(CupertinoIcons.smiley, color: moodColor, size: 28),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('${entry.primaryMood} - ${_formatTime(entry.date)}',
                                        style: TextStyle(color: moodColor, fontWeight: FontWeight.bold, fontSize: 16)),
                                    Text('Sonno: ${entry.sleepQuality}',
                                        style: const TextStyle(color: CupertinoColors.systemGrey, fontSize: 14)),
                                  ],
                                ),
                              )
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime date) => '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
}

class MoodPiePainter extends CustomPainter {
  final Map<Color, double> moodData;
  final double total;
  final double opacity;

  MoodPiePainter({required this.moodData, required this.total, required this.opacity});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final double radius = size.width / 2;
    final rect = Rect.fromCircle(center: Offset(radius, radius), radius: radius);

    double startAngle = -pi / 2;
    moodData.forEach((color, count) {
      final sweepAngle = (count / total) * 2 * pi;
      paint.color = color.withOpacity(opacity);
      canvas.drawArc(rect, startAngle, sweepAngle, true, paint);
      startAngle += sweepAngle;
    });
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}