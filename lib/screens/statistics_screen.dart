import 'package:flutter/cupertino.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../data/emotion_data.dart';
import '../models/emotion_entry.dart';
import '../utils/mood_colors.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  
  // Mappa i nomi delle emozioni in valori numerici per il grafico
  int _mapMoodToValue(String mood) {
    final lowerMood = mood.toLowerCase();
    if (lowerMood.contains('felicissimo')) return 5;
    if (lowerMood.contains('felice')) return 4;
    if (lowerMood.contains('neutro')) return 3;
    if (lowerMood.contains('triste')) return 2;
    if (lowerMood.contains('tristissimo')) return 1;
    return 3;
  }

  // Restituisce l'iniziale del giorno
  String _getDayLabel(DateTime date) {
    List<String> days = ['L', 'M', 'M', 'G', 'V', 'S', 'D'];
    return days[date.weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    final emotionData = Provider.of<EmotionData>(context);
    final entries = emotionData.allEntries;
    
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Statistiche'),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // 1. DISTRIBUZIONE DI OGGI
            _buildSectionTitle('Distribuzione Oggi'),
            _buildChartCard(
              height: 280,
              child: _buildPieChart(entries),
            ),
            
            const SizedBox(height: 32),

            // 2. ANDAMENTO SETTIMANALE
            _buildSectionTitle('Andamento ultimi 7 giorni'),
            _buildChartCard(
              height: 250,
              child: LineChart(_buildLineChartData(entries)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: CupertinoColors.secondaryLabel,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildChartCard({required double height, required Widget child}) {
    return Container(
      height: height,
      padding: const EdgeInsets.fromLTRB(10, 20, 20, 10),
      decoration: BoxDecoration(
        color: CupertinoColors.tertiarySystemBackground.resolveFrom(context),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: CupertinoColors.systemGrey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: child,
    );
  }

  LineChartData _buildLineChartData(List<EmotionEntry> entries) {
    final now = DateTime.now();
    List<DateTime> last7Days = List.generate(7, (i) => now.subtract(Duration(days: 6 - i)));
    
    List<FlSpot> spots = [];
    for (int i = 0; i < 7; i++) {
      final dayEntries = entries.where((e) => 
        e.date.year == last7Days[i].year && 
        e.date.month == last7Days[i].month && 
        e.date.day == last7Days[i].day).toList();
      
      if (dayEntries.isNotEmpty) {
        final avg = dayEntries.map((e) => _mapMoodToValue(e.primaryMood)).reduce((a, b) => a + b) / dayEntries.length;
        spots.add(FlSpot(i.toDouble(), avg));
      } else {
        spots.add(FlSpot(i.toDouble(), 3)); 
      }
    }

    return LineChartData(
      lineTouchData: LineTouchData(
        touchTooltipData: LineTouchTooltipData(
          // Uso tooltipBgColor per compatibilità massima
          tooltipBgColor: CupertinoColors.activeBlue,
          tooltipRoundedRadius: 12,
          tooltipPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
            return touchedBarSpots.map((barSpot) {
              final val = barSpot.y;
              String emoji = '';
              if (val >= 4.5) emoji = '😄';
              else if (val >= 3.5) emoji = '🙂';
              else if (val >= 2.5) emoji = '😐';
              else if (val >= 1.5) emoji = '😔';
              else emoji = '😭';

              return LineTooltipItem(
                '$emoji ${val.toStringAsFixed(1)}',
                const TextStyle(
                  color: CupertinoColors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              );
            }).toList();
          },
        ),
        handleBuiltInTouches: true,
      ),
      gridData: FlGridData(show: false),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: 1,
            reservedSize: 35,
            getTitlesWidget: (val, _) {
              if (val == 1) return const Text('😭', style: TextStyle(fontSize: 18));
              if (val == 3) return const Text('😐', style: TextStyle(fontSize: 18));
              if (val == 5) return const Text('😄', style: TextStyle(fontSize: 18));
              return const SizedBox();
            },
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (val, _) {
              int index = val.toInt();
              if (index >= 0 && index < 7) {
                return Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(_getDayLabel(last7Days[index]), 
                    style: const TextStyle(color: CupertinoColors.secondaryLabel, fontWeight: FontWeight.bold, fontSize: 12)),
                );
              }
              return const SizedBox();
            },
          ),
        ),
      ),
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          curveSmoothness: 0.35,
          color: CupertinoColors.activeBlue,
          barWidth: 5,
          isStrokeCapRound: true,
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
              radius: 6,
              color: CupertinoColors.white,
              strokeWidth: 3,
              strokeColor: CupertinoColors.activeBlue,
            ),
          ),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              colors: [CupertinoColors.activeBlue.withOpacity(0.3), CupertinoColors.activeBlue.withOpacity(0.0)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
      ],
      minX: 0,
      maxX: 6,
      minY: 1,
      maxY: 5,
    );
  }

  Widget _buildPieChart(List<EmotionEntry> entries) {
    final now = DateTime.now();
    final todayEntries = entries.where((e) => 
      e.date.year == now.year && e.date.month == now.month && e.date.day == now.day).toList();

    if (todayEntries.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('😶', style: TextStyle(fontSize: 40)),
            SizedBox(height: 8),
            Text('Nessun dato per oggi', style: TextStyle(color: CupertinoColors.secondaryLabel)),
          ],
        ),
      );
    }

    Map<String, int> counts = {};
    for (var e in todayEntries) {
      counts[e.primaryMood] = (counts[e.primaryMood] ?? 0) + 1;
    }

    return PieChart(
      PieChartData(
        sectionsSpace: 3,
        centerSpaceRadius: 40,
        sections: counts.entries.map((entry) {
          return PieChartSectionData(
            color: getColorForMood(entry.key),
            value: entry.value.toDouble(),
            title: '${entry.value}',
            radius: 60,
            titleStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: CupertinoColors.white),
          );
        }).toList(),
      ),
    );
  }
}