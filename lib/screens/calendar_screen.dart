import 'package:flutter/cupertino.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:provider/provider.dart';
import '../data/emotion_data.dart';
import '../utils/mood_colors.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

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

  @override
  Widget build(BuildContext context) {
    final emotionData = Provider.of<EmotionData>(context); // Ottieni l'istanza con Provider
    final emotions = emotionData.getEntriesForDay(_selectedDay!); // Usa l'istanza ottenuta
    final textTheme = CupertinoTheme.of(context).textTheme;

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text('Calendario Emozioni', style: textTheme.navTitleTextStyle),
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
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              onDaySelected: (selected, focused) {
                setState(() {
                  _selectedDay = selected;
                  _focusedDay = focused;
                });
              },
              calendarStyle: CalendarStyle(
                todayDecoration: BoxDecoration(
                  color: CupertinoColors.activeBlue.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                selectedDecoration: BoxDecoration(
                  color: CupertinoColors.activeBlue,
                  shape: BoxShape.circle,
                ),
                defaultTextStyle: TextStyle(
                  color: CupertinoColors.black,
                  fontSize: 14,
                ),
                weekendTextStyle: TextStyle(
                  color: CupertinoColors.systemGrey,
                  fontSize: 14,
                ),
                selectedTextStyle: const TextStyle(
                  color: CupertinoColors.white,
                  fontSize: 14,
                ),
                todayTextStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              daysOfWeekStyle: DaysOfWeekStyle(
                weekdayStyle: TextStyle(
                  color: CupertinoColors.systemGrey,
                  fontSize: 12,
                ),
                weekendStyle: TextStyle(
                  color: CupertinoColors.systemGrey2,
                  fontSize: 12,
                ),
              ),
              headerStyle: HeaderStyle(
                titleCentered: true,
                formatButtonVisible: false,
                titleTextStyle: TextStyle(
                  color: CupertinoColors.black,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                leftChevronIcon: Icon(
                  CupertinoIcons.left_chevron,
                  color: CupertinoColors.activeBlue,
                ),
                rightChevronIcon: Icon(
                  CupertinoIcons.right_chevron,
                  color: CupertinoColors.activeBlue,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: emotions.isEmpty
                  ? Center(
                      child: Text(
                        'Nessuna emozione registrata',
                        style: textTheme.textStyle.copyWith(
                          color: CupertinoColors.systemGrey,
                          fontSize: 16,
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: emotions.length,
                      itemBuilder: (context, index) {
                        final entry = emotions[index];
                        final moodColor = getColorForMood(entry.primaryMood);

                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: moodColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: moodColor.withOpacity(0.5)),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                CupertinoIcons.smiley,
                                color: moodColor,
                                size: 28,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${entry.primaryMood} - ${_formatTime(entry.date)}',
                                      style: TextStyle(
                                        color: moodColor,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Secondarie: ${entry.secondaryEmotions.join(', ')}\n'
                                      'Sonno: ${entry.sleepQuality}'
                                      '${entry.description?.isNotEmpty == true ? '\nNote: ${entry.description}' : ''}',
                                      style: TextStyle(
                                        color: CupertinoColors.systemGrey,
                                        fontSize: 14,
                                      ),
                                    ),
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

  String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}
