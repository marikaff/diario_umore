import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../data/emotion_data.dart';
import '../models/emotion_entry.dart';
import '../utils/mood_colors.dart';

// Classe helper esterna, fuori da qualsiasi altra classe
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

  // Correzione: switch/case corretto in Dart
  static int _mapMoodToValue(String mood) {
    switch (mood.toLowerCase()) {
      case 'felicissimo':
        return 5;
      case 'felice':
        return 4;
      case 'neutro':
        return 3;
      case 'triste':
        return 2;
      case 'tristissimo':
        return 1;
      default:
        return 3;
    }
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

  LineChartData _buildChartDataWithColors(List<MoodSpot> moodSpots) {
    return LineChartData(
      titlesData: FlTitlesData(
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (value, _) {
              return Text(value.toInt().toString());
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: 1,
            getTitlesWidget: (value, _) {
              final labels = {1: '😢', 2: '🙁', 3: '😐', 4: '😊', 5: '😁'};
              return Text(labels[value.toInt()] ?? '');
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
                radius: 5,
                color: color,
                strokeWidth: 2,
                strokeColor: Colors.white,
              );
            },
          ),
          color: Colors.grey, // colore linea
          belowBarData: BarAreaData(show: false),
        ),
      ],
    );
  }

  // NUOVA FUNZIONE per preparare dati grafico a torta della giornata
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

  // Costruisce le sezioni del grafico a torta in base ai dati di count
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
    final entries = EmotionData().allEntries;
    final dailyMoodCounts = _countMoodOccurrencesToday(entries);
    final weeklyMoodSpots = _generateMoodSpotsForPastDays(entries, 7);
    final monthlyMoodSpots = _generateMoodSpotsForPastDays(entries, 30);
    final textTheme = Theme.of(context).textTheme;

    return CupertinoPageScaffold(
      // Corretto nome parametro: navigationBar
      navigationBar: CupertinoNavigationBar(middle: Text('Statistiche', style: textTheme.titleLarge)),
      /*
      ! quando profile funziona e ho collegato fire base mettere questo!!!!!!!!!
      CupertinoNavigationBar: CupertinoNavigationBar(
        title: const Text('Statistiche'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          )
        ],
      ),
      */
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
              SizedBox(
                height: 250,
                child: Stack(
                  children: [
                    PieChart(
                      PieChartData(
                        sections: _buildPieChartSections(dailyMoodCounts),
                        sectionsSpace: 3,
                        centerSpaceRadius: 40,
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

            const SizedBox(height: 24),

            Text('Ultimi 7 giorni', style: textTheme.titleMedium),
            SizedBox(height: 200, child: LineChart(_buildChartDataWithColors(weeklyMoodSpots))),

            const SizedBox(height: 24),

            Text('Ultimo mese', style: textTheme.titleMedium),
            SizedBox(height: 200, child: LineChart(_buildChartDataWithColors(monthlyMoodSpots))),
          ],
        ),
      ),
    );
  }

}



