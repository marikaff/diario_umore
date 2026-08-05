import 'package:flutter/cupertino.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/emotion_entry.dart';
import '../utils/mood_colors.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  List<EmotionEntry> _allEntries = [];
  bool _advancedOpen = false;
  bool _loading = true;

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
      _loading = false;
    });
  }

  int _moodScore(String mood) {
    switch (mood.toLowerCase()) {
      case 'felicissimo': return 5;
      case 'felice':      return 4;
      case 'neutrale':    return 3;
      case 'triste':      return 2;
      case 'tristissimo': return 1;
      default:            return 3;
    }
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

  List<EmotionEntry> _entriesForDay(DateTime day) => _allEntries.where((e) =>
      e.date.year == day.year &&
      e.date.month == day.month &&
      e.date.day == day.day).toList();

  List<EmotionEntry> _entriesLastNDays(int n) {
    final cutoff = DateTime.now().subtract(Duration(days: n - 1));
    final from = DateTime(cutoff.year, cutoff.month, cutoff.day);
    return _allEntries.where((e) {
      final d = DateTime(e.date.year, e.date.month, e.date.day);
      return !d.isBefore(from);
    }).toList();
  }

  double _avgScore(List<EmotionEntry> entries) {
    if (entries.isEmpty) return 0;
    return entries.map((e) => _moodScore(e.primaryMood)).reduce((a, b) => a + b) /
        entries.length;
  }

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';


  LineChartData _buildLineChart(int days, BuildContext context) {
    final now = DateTime.now();
    final dates = List.generate(days, (i) => now.subtract(Duration(days: days - 1 - i)));

    final spots = <FlSpot>[];
    for (int i = 0; i < days; i++) {
      final dayEntries = _entriesForDay(dates[i]);
      final score = dayEntries.isEmpty ? 3.0 : _avgScore(dayEntries);
      spots.add(FlSpot(i.toDouble(), score));
    }

    final step = days <= 7 ? 1 : (days <= 14 ? 2 : 5);
    final gridColor = CupertinoColors.systemGrey5.resolveFrom(context);
    final labelColor = CupertinoColors.secondaryLabel.resolveFrom(context);
    final activeBlue = CupertinoColors.activeBlue.resolveFrom(context);

    return LineChartData(
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: 1,
        getDrawingHorizontalLine: (_) => FlLine(
          color: gridColor,
          strokeWidth: 1,
        ),
      ),
      borderData: FlBorderData(show: false),
      minX: 0,
      maxX: (days - 1).toDouble(),
      minY: 1,
      maxY: 5,
      titlesData: FlTitlesData(
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 32,
            interval: 1,
            getTitlesWidget: (value, _) {
              var map = {1.0: '😭', 2.0: '😔', 3.0: '😐', 4.0: '🙂', 5.0: '😄'};
              return map.containsKey(value)
                  ? Text(map[value]!, style: const TextStyle(fontSize: 13))
                  : const SizedBox();
            },
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: step.toDouble(),
            getTitlesWidget: (value, _) {
              final i = value.toInt();
              if (i < 0 || i >= days || i % step != 0) return const SizedBox();
              return Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  _formatDate(dates[i]),
                  style: TextStyle(fontSize: 10, color: labelColor),
                ),
              );
            },
          ),
        ),
      ),
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          curveSmoothness: 0.3,
          barWidth: 3,
          color: activeBlue,
          dotData: FlDotData(
            show: days <= 7,
            getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
              radius: 4,
              color: activeBlue,
              strokeColor: CupertinoColors.white,
              strokeWidth: 2,
            ),
          ),
          belowBarData: BarAreaData(
            show: true,
            color: activeBlue.withOpacity(0.08),
          ),
        ),
      ],
    );
  }


  Widget _buildPieChart(List<EmotionEntry> entries, BuildContext context) {
    if (entries.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('😶', style: TextStyle(fontSize: 32)),
            const SizedBox(height: 8),
            Text(
              'Nessuna emozione ancora oggi',
              style: TextStyle(
                color: CupertinoColors.secondaryLabel.resolveFrom(context),
                fontSize: 13,
              ),
            ),
          ],
        ),
      );
    }

    final map = <String, int>{};
    for (var e in entries) {
      map[e.primaryMood] = (map[e.primaryMood] ?? 0) + 1;
    }

    return Row(
      children: [
        Expanded(
          flex: 3,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 32,
              sections: map.entries.map((e) {
                return PieChartSectionData(
                  value: e.value.toDouble(),
                  color: getColorForMood(e.key),
                  radius: 52,
                  title: '${e.value}',
                  titleStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: CupertinoColors.white,
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 2,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: map.entries.map((e) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: getColorForMood(e.key),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${_emojiForMood(e.key)} ${e.key}',
                        style: TextStyle(
                          fontSize: 12,
                          color: CupertinoColors.label.resolveFrom(context),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }


  Widget _buildWellbeingIndex(double avg, BuildContext context) {
    if (avg == 0) return const SizedBox();

    Color color;
    String label;
    if (avg >= 4.0) {
      color = const Color(0xFF6FCF97);
      label = 'Ottimo';
    } else if (avg >= 3.0) {
      color = const Color(0xFF7FDBFF);
      label = 'Nella media';
    } else {
      color = const Color(0xFFFF8A80);
      label = 'Difficile';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Text(
            avg.toStringAsFixed(1),
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color),
          ),
          Text(
            ' / 5',
            style: TextStyle(
              fontSize: 14,
              color: CupertinoColors.secondaryLabel.resolveFrom(context),
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              label,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildAdvancedStats(List<EmotionEntry> entries30, BuildContext context) {
    if (entries30.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          'Nessun dato negli ultimi 30 giorni.',
          style: TextStyle(color: CupertinoColors.secondaryLabel.resolveFrom(context)),
        ),
      );
    }

    final freq = <String, int>{};
    for (var e in entries30) {
      freq[e.primaryMood] = (freq[e.primaryMood] ?? 0) + 1;
    }
    final moodFrequente = freq.entries.reduce((a, b) => a.value >= b.value ? a : b).key;

    final now = DateTime.now();
    final days30 = List.generate(30, (i) => now.subtract(Duration(days: 29 - i)));
    DateTime? giornoFelice;
    DateTime? giornoDifficile;
    double maxAvg = 0, minAvg = 6;

    for (var d in days30) {
      final dayE = _entriesForDay(d);
      if (dayE.isEmpty) continue;
      final avg = _avgScore(dayE);
      if (avg > maxAvg) { maxAvg = avg; giornoFelice = d; }
      if (avg < minAvg) { minAvg = avg; giornoDifficile = d; }
    }

    final giorniConDati = days30.where((d) => _entriesForDay(d).isNotEmpty).length;
    final mediaGiornaliera = giorniConDati > 0
        ? (entries30.length / giorniConDati).toStringAsFixed(1)
        : '-';

    return Column(
      children: [
        _buildStatRow('🏆', 'Emozione più frequente',
            '${_emojiForMood(moodFrequente)} $moodFrequente', context),
        _buildDivider(context),
        _buildStatRow('☀️', 'Giorno più felice',
            giornoFelice != null ? _formatDate(giornoFelice) : '-', context),
        _buildDivider(context),
        _buildStatRow('🌧️', 'Giorno più difficile',
            giornoDifficile != null ? _formatDate(giornoDifficile) : '-', context),
        _buildDivider(context),
        _buildStatRow('📊', 'Emozioni totali (30gg)', '${entries30.length}', context),
        _buildDivider(context),
        _buildStatRow('📅', 'Media inserimenti al giorno', '$mediaGiornaliera / giorno', context),
        _buildDivider(context),
        _buildStatRow('💙', 'Indice benessere (30gg)',
            '${_avgScore(entries30).toStringAsFixed(1)} / 5', context),
      ],
    );
  }

  Widget _buildStatRow(String icon, String label, String value, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: CupertinoColors.label.resolveFrom(context),
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: CupertinoColors.label.resolveFrom(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider(BuildContext context) => Divider(
        height: 1,
        indent: 46,
        color: CupertinoColors.separator.resolveFrom(context),
      );


  Widget _buildSectionTitle(String title, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: CupertinoColors.secondaryLabel.resolveFrom(context),
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _buildCard({required Widget child, double? height, required BuildContext context}) {
    return Container(
      height: height,
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CupertinoColors.secondarySystemGroupedBackground.resolveFrom(context),
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const CupertinoPageScaffold(
        navigationBar: CupertinoNavigationBar(middle: Text('Statistiche')),
        child: Center(child: CupertinoActivityIndicator()),
      );
    }

    final oggi = _entriesForDay(DateTime.now());
    final last7 = _entriesLastNDays(7);
    final last30 = _entriesLastNDays(30);
    final avgOggi = _avgScore(oggi);
    final avg30 = _avgScore(last30);

    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground.resolveFrom(context),
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Statistiche'),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [


            _buildSectionTitle('Oggi', context),
            _buildCard(
              height: 180,
              context: context,
              child: _buildPieChart(oggi, context),
            ),

            if (avgOggi > 0) ...[
              const SizedBox(height: 8),
              _buildWellbeingIndex(avgOggi, context),
            ],

            const SizedBox(height: 24),

            _buildSectionTitle('Ultimi 7 giorni', context),
            _buildCard(
              height: 220,
              context: context,
              child: last7.isEmpty
                  ? Center(
                      child: Text(
                        'Nessun dato negli ultimi 7 giorni',
                        style: TextStyle(
                          color: CupertinoColors.secondaryLabel.resolveFrom(context),
                        ),
                      ),
                    )
                  : LineChart(_buildLineChart(7, context)),
            ),

            const SizedBox(height: 24),


            _buildSectionTitle('Ultimi 30 giorni', context),
            _buildCard(
              height: 220,
              context: context,
              child: last30.isEmpty
                  ? Center(
                      child: Text(
                        'Nessun dato negli ultimi 30 giorni',
                        style: TextStyle(
                          color: CupertinoColors.secondaryLabel.resolveFrom(context),
                        ),
                      ),
                    )
                  : LineChart(_buildLineChart(30, context)),
            ),

            if (avg30 > 0) ...[
              const SizedBox(height: 8),
              _buildWellbeingIndex(avg30, context),
            ],

            const SizedBox(height: 24),


            GestureDetector(
              onTap: () => setState(() => _advancedOpen = !_advancedOpen),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: CupertinoColors.secondarySystemGroupedBackground.resolveFrom(context),
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(16),
                    topRight: const Radius.circular(16),
                    bottomLeft: Radius.circular(_advancedOpen ? 0 : 16),
                    bottomRight: Radius.circular(_advancedOpen ? 0 : 16),
                  ),
                ),
                child: Row(
                  children: [
                    const Text('📈', style: TextStyle(fontSize: 18)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'STATISTICHE AVANZATE',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: CupertinoColors.secondaryLabel.resolveFrom(context),
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    AnimatedRotation(
                      turns: _advancedOpen ? 0.5 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        CupertinoIcons.chevron_down,
                        size: 16,
                        color: CupertinoColors.secondaryLabel.resolveFrom(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            AnimatedCrossFade(
              firstChild: const SizedBox(width: double.infinity),
              secondChild: Container(
                decoration: BoxDecoration(
                  color: CupertinoColors.secondarySystemGroupedBackground.resolveFrom(context),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                  ),
                ),
                child: _buildAdvancedStats(last30, context),
              ),
              crossFadeState: _advancedOpen
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 250),
            ),
          ],
        ),
      ),
    );
  }
}
