import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../data/emotion_data.dart';
import '../models/emotion_entry.dart';
import '../utils/mood_colors.dart';

class MoodSpot {
  final FlSpot spot;
  final String mood;
  MoodSpot(this.spot, this.mood);
}

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  String? _touchedMood;
  Offset? _touchPosition;

  static int _mapMoodToValue(String mood) {
    final lowerMood = mood.toLowerCase();
    if (lowerMood.contains('felicissimo')) return 5;
    if (lowerMood.contains('felice')) return 4;
    if (lowerMood.contains('neutrale') || lowerMood.contains('neutro')) return 3;
    if (lowerMood.contains('triste')) return 2;
    if (lowerMood.contains('tristissimo')) return 1;
    return 3;
  }

  List<MoodSpot> _generateDailyMoodSpots(List<EmotionEntry> entries) {
    final now = DateTime.now();
    final todayEntries = entries.where((e) =>
        e.date.year == now.year &&
        e.date.month == now.month &&
        e.date.day == now.day).toList();

    todayEntries.sort((a, b) => a.date.compareTo(b.date));

    return todayEntries.map((e) {
      final double hour = e.date.hour + (e.date.minute / 60);
      final moodValue = _mapMoodToValue(e.primaryMood);
      return MoodSpot(FlSpot(hour, moodValue.toDouble()), e.primaryMood);
    }).toList();
  }

  List<MoodSpot> _generateMoodSpotsForPastDays(List<EmotionEntry> entries, int days) {
    final now = DateTime.now();
    final from = now.subtract(Duration(days: days - 1));

    final Map<int, List<int>> valuesPerDay = {};
    final Map<int, List<String>> moodsPerDay = {};
    for (int i = 0; i < days; i++) {
      valuesPerDay[i] = [];
      moodsPerDay[i] = [];
    }

    for (var e in entries) {
      if (!e.date.isBefore(from)) {
        final diff = now.difference(e.date).inDays;
        final index = days - 1 - diff;
        if (index >= 0 && index < days) {
          valuesPerDay[index]?.add(_mapMoodToValue(e.primaryMood));
          moodsPerDay[index]?.add(e.primaryMood.toLowerCase());
        }
      }
    }

    List<MoodSpot> spots = [];

    for (int i = 0; i < days; i++) {
      final vals = valuesPerDay[i]!;
      final moods = moodsPerDay[i]!;
      if (vals.isEmpty) {
        spots.add(MoodSpot(FlSpot(i.toDouble(), 0), 'neutro'));
      } else {
        final avg = vals.reduce((a, b) => a + b) / vals.length;
        final moodCount = <String, int>{};
        for (var m in moods) {
          moodCount[m] = (moodCount[m] ?? 0) + 1;
        }
        final dominantMood = moodCount.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
        spots.add(MoodSpot(FlSpot(i.toDouble(), avg), dominantMood));
      }
    }

    return spots;
  }

  LineChartData _buildChartDataWithColors(List<MoodSpot> moodSpots, int days) {
    return LineChartData(
      titlesData: FlTitlesData(
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 20,
            interval: 1,
            getTitlesWidget: (value, _) {
              if (days == 7) {
                final days = ['Lun', 'Mar', 'Mer', 'Gio', 'Ven', 'Sab', 'Dom'];
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    days[value.toInt()],
                    style: const TextStyle(fontSize: 12),
                  ),
                );
              }
              return Text(
                (value.toInt() + 1).toString(),
                style: const TextStyle(fontSize: 12),
              );
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: 1,
            reservedSize: 30,
            getTitlesWidget: (value, _) {
              final labels = {1: '😢', 2: '🙁', 3: '😐', 4: '😊', 5: '😁'};
              return Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Text(
                  labels[value.toInt()] ?? '',
                  style: const TextStyle(fontSize: 12),
                ),
              );
            },
          ),
        ),
        topTitles: AxisTitles(),
        rightTitles: AxisTitles(),
      ),
      gridData: FlGridData(show: true),
      borderData: FlBorderData(show: true),
      lineBarsData: [
        LineChartBarData(
          spots: moodSpots.map((e) => e.spot).toList(),
          isCurved: true,
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, percent, barData, index) {
              final mood = moodSpots[index].mood;
              final color = getColorForMood(mood);
              return FlDotCirclePainter(
                radius: 3, // Ridotto da 5 a 3
                color: color,
                strokeWidth: 1, // Ridotto da 2 a 1
                strokeColor: Colors.white,
              );
            },
          ),
          color: Colors.grey,
          belowBarData: BarAreaData(show: false),
        ),
      ],
      minX: 0,
      maxX: days == 7 ? 6 : days - 1, // Correzione per evitare giorni doppi
      minY: 0,
      maxY: 5,
    );
  }

  Map<String, int> _countMoodOccurrencesToday(List<EmotionEntry> entries) {
    final now = DateTime.now();
    final todayEntries = entries.where((e) =>
        e.date.year == now.year &&
        e.date.month == now.month &&
        e.date.day == now.day).toList();

    final Map<String, int> counts = {};
    for (var e in todayEntries) {
      final mood = e.primaryMood.toLowerCase();
      counts[mood] = (counts[mood] ?? 0) + 1;
    }
    return counts;
  }

  List<PieChartSectionData> _buildPieChartSections(Map<String, int> moodCounts) {
    final total = moodCounts.values.fold<int>(0, (sum, val) => sum + val);
    if (total == 0) return [];

    return moodCounts.entries.map((entry) {
      final percentage = entry.value / total * 100;
      final color = getColorForMood(entry.key);
      return PieChartSectionData(
        color: color,
        value: entry.value.toDouble(),
        title: '${percentage.toStringAsFixed(1)}%',
        radius: 60,
        titleStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final entries = Provider.of<EmotionData>(context).allEntries;
    final dailyMoodCounts = _countMoodOccurrencesToday(entries);
    final weeklyMoodSpots = _generateMoodSpotsForPastDays(entries, 7);
    final monthlyMoodSpots = _generateMoodSpotsForPastDays(entries, 30);
    final textTheme = Theme.of(context).textTheme;

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text('Statistiche', style: textTheme.titleLarge),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text('Giornata', style: textTheme.titleMedium),
            
            if (dailyMoodCounts.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Nessuna emozione registrata oggi.',
                  style: textTheme.bodyMedium,
                ),
              )
            else
              Column(
                children: [
                  SizedBox(
                    height: 250,
                    child: Stack(
                      children: [
                        PieChart(
                          PieChartData(
                            sections: _buildPieChartSections(dailyMoodCounts),
                            sectionsSpace: 0,
                            centerSpaceRadius: 60,
                            startDegreeOffset: -90,
                            borderData: FlBorderData(show: false),
                            pieTouchData: PieTouchData(
                              touchCallback: (FlTouchEvent event, pieTouchResponse) {
                                if (pieTouchResponse == null || pieTouchResponse.touchedSection == null) return;
                                final index = pieTouchResponse.touchedSection!.touchedSectionIndex;
                                final moodKey = dailyMoodCounts.keys.elementAt(index);
                                final localPosition = event is FlTapUpEvent ? event.localPosition : null;

                                if (localPosition != null) {
                                  setState(() {
                                    _touchedMood = moodKey;
                                    _touchPosition = localPosition;
                                  });

                                  Future.delayed(const Duration(seconds: 2), () {
                                    if (mounted) {
                                      setState(() {
                                        _touchedMood = null;
                                        _touchPosition = null;
                                      });
                                    }
                                  });
                                }
                              },
                            ),
                          ),
                        ),
                        if (_touchedMood != null && _touchPosition != null)
                          Positioned(
                            left: _touchPosition!.dx - 40,
                            top: _touchPosition!.dy - 40,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.black87,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Emozione: ${_touchedMood![0].toUpperCase()}${_touchedMood!.substring(1)}',
                                style: textTheme.bodySmall?.copyWith(color: Colors.white),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: dailyMoodCounts.entries.map((entry) {
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: getColorForMood(entry.key),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${entry.key[0].toUpperCase()}${entry.key.substring(1)}: ${entry.value}',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ],
              ),

            const SizedBox(height: 24),

            Text('Ultimi 7 giorni', style: textTheme.titleMedium),
            if (weeklyMoodSpots.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Nessun dato negli ultimi 7 giorni', style: textTheme.bodyMedium),
              )
            else
              SizedBox(
                height: 200,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: LineChart(_buildChartDataWithColors(weeklyMoodSpots, 7)),
                ),
              ),

            const SizedBox(height: 24),

            Text('Ultimo mese', style: textTheme.titleMedium),
            if (monthlyMoodSpots.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Nessun dato negli ultimi 30 giorni', style: textTheme.bodyMedium),
              )
            else
              SizedBox(
                height: 200,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: LineChart(_buildChartDataWithColors(monthlyMoodSpots, 30)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}