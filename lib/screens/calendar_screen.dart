import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import '../database/database_helper.dart';
import '../models/emotion_entry.dart';
import '../utils/mood_colors.dart';
import '../theme/app_theme.dart';

class CalendarScreen extends StatefulWidget {
  final Function(DateTime) onDayChanged;

  const CalendarScreen({
    super.key,
    required this.onDayChanged,
  });

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  List<EmotionEntry> _allEntries = [];

  @override
  void initState() {
    super.initState();
    _loadData();
    emotionsChangedNotifier.addListener(_loadData);
  }

  @override
  void dispose() {
    emotionsChangedNotifier.removeListener(_loadData);
    super.dispose();
  }

  Future<void> _loadData() async {
    final db = await DatabaseHelper.instance.database;
    final result = await db.query('emotion_entries', orderBy: 'date ASC');
    setState(() {
      _allEntries = result.map((e) => EmotionEntry.fromMap(e)).toList();
    });
  }

  List<EmotionEntry> _getEntriesForDay(DateTime day) {
    return _allEntries.where((e) =>
        e.date.year == day.year &&
        e.date.month == day.month &&
        e.date.day == day.day).toList();
  }

  Color _getDominantColor(List<EmotionEntry> entries) {
    if (entries.isEmpty) return CupertinoColors.systemGrey4;
    final freq = <String, int>{};
    for (var e in entries) {
      freq[e.primaryMood] = (freq[e.primaryMood] ?? 0) + 1;
    }
    final dominant = freq.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
    return getColorForMood(dominant);
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String _emojiForMood(String mood) {
    switch (mood.toLowerCase()) {
      case 'felicissimo': return '😄';
      case 'felice':      return '🙂';
      case 'neutrale':    return '😐';
      case 'triste':      return '😔';
      case 'tristissimo': return '😭';
      default:            return '😐';
    }
  }

  void _showDayDetail(DateTime day, List<EmotionEntry> entries) {
    final label =
        '${day.day.toString().padLeft(2, '0')}/${day.month.toString().padLeft(2, '0')}/${day.year}';
    final isDark = CupertinoTheme.of(context).brightness == Brightness.dark;
    final labelColor = isDark ? DarkColors.label : LightColors.label;
    final secondaryColor = isDark ? DarkColors.secondaryLabel : LightColors.secondaryLabel;
    final cardColor = isDark ? DarkColors.card : LightColors.card;

    showCupertinoModalPopup(
      context: context,
      builder: (_) => Container(
        height: MediaQuery.of(context).size.height * 0.55,
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: CupertinoColors.systemGrey4,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: labelColor,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 20, bottom: 12),
              child: Text(
                '${entries.length} emozione${entries.length == 1 ? '' : 'i'} registrata${entries.length == 1 ? '' : 'e'}',
                style: TextStyle(fontSize: 13, color: secondaryColor),
              ),
            ),
            Divider(height: 1, color: isDark ? DarkColors.separator : LightColors.separator),
            Expanded(
              child: entries.isEmpty
                  ? Center(
                      child: Text(
                        'Nessuna emozione registrata',
                        style: TextStyle(color: secondaryColor),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: entries.length,
                      separatorBuilder: (_, __) => Divider(
                        height: 1,
                        indent: 20,
                        color: isDark ? DarkColors.separator : LightColors.separator,
                      ),
                      itemBuilder: (context, index) {
                        final entry = entries[index];
                        final color = getColorForMood(entry.primaryMood);
                        final hasNote = entry.description != null &&
                            entry.description!.trim().isNotEmpty;

                        return Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 48,
                                child: Text(
                                  _formatTime(entry.date),
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: secondaryColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: color.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    _emojiForMood(entry.primaryMood),
                                    style: const TextStyle(fontSize: 18),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      entry.primaryMood,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: color,
                                      ),
                                    ),
                                    if (hasNote) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        entry.description!,
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: labelColor,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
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

  @override
  Widget build(BuildContext context) {
    final todayEntries = _getEntriesForDay(_selectedDay);
    final isDark = CupertinoTheme.of(context).brightness == Brightness.dark;
    final labelColor = isDark ? DarkColors.label : LightColors.label;
    final secondaryColor = isDark ? DarkColors.secondaryLabel : LightColors.secondaryLabel;
    final separatorColor = isDark ? DarkColors.separator : LightColors.separator;

    return CupertinoPageScaffold(
      child: SafeArea(
        child: Column(
          children: [

            // ==================== CALENDARIO ====================
            TableCalendar(
              focusedDay: _focusedDay,
              firstDay: DateTime(2020),
              lastDay: DateTime(2030),
              calendarFormat: CalendarFormat.month,
              startingDayOfWeek: StartingDayOfWeek.monday,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),

              onDaySelected: (selected, focused) {
                setState(() {
                  _selectedDay = selected;
                  _focusedDay = focused;
                });
                widget.onDayChanged(selected);
                final entries = _getEntriesForDay(selected);
                if (entries.isNotEmpty) {
                  _showDayDetail(selected, entries);
                }
              },

              onPageChanged: (focused) {
                setState(() => _focusedDay = focused);
              },

              calendarBuilders: CalendarBuilders(
                defaultBuilder: (context, day, focusedDay) =>
                    _buildDayCell(day, isToday: false, isSelected: false, isDark: isDark),
                todayBuilder: (context, day, focusedDay) =>
                    _buildDayCell(day, isToday: true, isSelected: false, isDark: isDark),
                selectedBuilder: (context, day, focusedDay) =>
                    _buildDayCell(day, isToday: isSameDay(day, DateTime.now()), isSelected: true, isDark: isDark),
              ),

              headerStyle: HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
                titleTextStyle: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: labelColor,
                ),
                leftChevronIcon: Icon(Icons.chevron_left, color: labelColor),
                rightChevronIcon: Icon(Icons.chevron_right, color: labelColor),
              ),

              daysOfWeekStyle: DaysOfWeekStyle(
                weekdayStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: secondaryColor,
                ),
                weekendStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: CupertinoColors.systemRed.resolveFrom(context),
                ),
              ),

              calendarStyle: const CalendarStyle(
                outsideDaysVisible: false,
              ),
            ),

            const SizedBox(height: 8),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildLegendDot(const Color(0xFF6FCF97), 'Positivo', secondaryColor),
                  const SizedBox(width: 16),
                  _buildLegendDot(const Color(0xFF7FDBFF), 'Neutro', secondaryColor),
                  const SizedBox(width: 16),
                  _buildLegendDot(const Color(0xFFFF8A80), 'Negativo', secondaryColor),
                ],
              ),
            ),

            const SizedBox(height: 12),
            Divider(height: 1, color: separatorColor),

            Expanded(
              child: todayEntries.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('😶', style: TextStyle(fontSize: 36)),
                          const SizedBox(height: 12),
                          Text(
                            'Nessuna emozione per il ${_selectedDay.day}/${_selectedDay.month}/${_selectedDay.year}',
                            style: TextStyle(
                              color: secondaryColor,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      itemCount: todayEntries.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final entry = todayEntries[index];
                        final color = getColorForMood(entry.primaryMood);
                        final hasNote = entry.description != null &&
                            entry.description!.trim().isNotEmpty;

                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.10),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              Text(
                                _emojiForMood(entry.primaryMood),
                                style: const TextStyle(fontSize: 26),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          entry.primaryMood,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 15,
                                            color: color,
                                          ),
                                        ),
                                        const Spacer(),
                                        Text(
                                          _formatTime(entry.date),
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: secondaryColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (hasNote) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        entry.description!,
                                        style: TextStyle(
                                          fontSize: 12,
                                          // nota leggibile in entrambi i temi
                                          color: labelColor.withOpacity(0.75),
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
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

  Widget _buildDayCell(DateTime day,
      {required bool isToday, required bool isSelected, required bool isDark}) {
    final entries = _getEntriesForDay(day);
    final dominantColor = _getDominantColor(entries);
    final hasEntries = entries.isNotEmpty;

    Color bgColor;
    if (isSelected) {
      bgColor = hasEntries
          ? dominantColor.withOpacity(0.85)
          : CupertinoColors.activeBlue.withOpacity(0.15);
    } else if (hasEntries) {
      bgColor = dominantColor.withOpacity(0.55);
    } else {
      bgColor = CupertinoColors.transparent;
    }

    final textColor = isSelected && hasEntries
        ? CupertinoColors.white
        : isToday
            ? CupertinoColors.activeBlue
            : (isDark ? DarkColors.label : LightColors.label);

    return Center(
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: bgColor,
          shape: BoxShape.circle,
          border: isToday
              ? Border.all(color: CupertinoColors.activeBlue, width: 2)
              : null,
        ),
        child: Center(
          child: Text(
            '${day.day}',
            style: TextStyle(
              fontSize: 14,
              fontWeight: isToday || isSelected ? FontWeight.bold : FontWeight.normal,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLegendDot(Color color, String label, Color textColor) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 12, color: textColor)),
      ],
    );
  }
}
