import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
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
    final emotions = EmotionData().getEntriesForDay(_selectedDay!);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('Calendario Emozioni', style: textTheme.titleLarge),
      ),
      body: Column(
        children: [
          TableCalendar(
            focusedDay: _focusedDay,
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
                color: colorScheme.primary.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              selectedDecoration: BoxDecoration(
                color: colorScheme.primary,
                shape: BoxShape.circle,
              ),
              defaultTextStyle: textTheme.bodyMedium!,
              weekendTextStyle: textTheme.bodyMedium!.copyWith(color: colorScheme.secondary),
              selectedTextStyle: textTheme.bodyMedium!.copyWith(color: Colors.white),
              todayTextStyle: textTheme.bodyMedium!,
            ),
            daysOfWeekStyle: DaysOfWeekStyle(
              weekdayStyle: textTheme.bodySmall!,
              weekendStyle: textTheme.bodySmall!.copyWith(color: colorScheme.secondary),
            ),
            headerStyle: HeaderStyle(
              titleTextStyle: textTheme.titleMedium!,
              formatButtonTextStyle: textTheme.labelLarge!,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: emotions.isEmpty
                ? Center(
                    child: Text(
                      'Nessuna emozione registrata',
                      style: textTheme.bodyMedium,
                    ),
                  )
                : ListView.builder(
                    itemCount: emotions.length,
                    itemBuilder: (context, index) {
                      final entry = emotions[index];
                      final moodColor = getColorForMood(entry.primaryMood);
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: ListTile(
                          tileColor: moodColor.withOpacity(0.2),
                          title: Text(
                            '${entry.primaryMood} - ${TimeOfDay.fromDateTime(entry.date).format(context)}',
                            style: textTheme.titleSmall!.copyWith(
                              color: moodColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            'Secondarie: ${entry.secondaryEmotions.join(', ')}\n'
                            'Sonno: ${entry.sleepQuality}${entry.description != null ? '\nNote: ${entry.description}' : ''}',
                            style: textTheme.bodySmall,
                          ),
                          leading: Icon(Icons.mood, color: moodColor),
                        ),
                      );
                    },
                  ),
          )
        ],
      ),
    );
  }

  String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}
