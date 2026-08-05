import 'package:flutter/cupertino.dart';
import 'package:share_plus/share_plus.dart';

import '../database/database_helper.dart';
import '../models/emotion_entry.dart';
import '../utils/mood_colors.dart';
import '../theme/app_theme.dart';

class ShareReportScreen extends StatefulWidget {
  const ShareReportScreen({super.key});

  @override
  State<ShareReportScreen> createState() => _ShareReportScreenState();
}

class _ShareReportScreenState extends State<ShareReportScreen> {
  bool _loading = true;
  List<DateTime> _last7Days = [];
  Map<String, List<EmotionEntry>> _entriesByDay = {};

  static const List<String> _giorniSettimana = [
    'Lunedì', 'Martedì', 'Mercoledì', 'Giovedì', 'Venerdì', 'Sabato', 'Domenica'
  ];
  static const List<String> _mesi = [
    'gennaio', 'febbraio', 'marzo', 'aprile', 'maggio', 'giugno',
    'luglio', 'agosto', 'settembre', 'ottobre', 'novembre', 'dicembre'
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  String _dayKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

  Future<void> _loadData() async {
    final all = await DatabaseHelper.instance.getAllEmotions();

    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);

    // Ultimi 7 giorni, dal più vecchio al più recente (oggi incluso)
    final days = List.generate(
      7,
      (i) => todayOnly.subtract(Duration(days: 6 - i)),
    );

    final Map<String, List<EmotionEntry>> grouped = {};
    for (final day in days) {
      grouped[_dayKey(day)] = [];
    }

    for (final entry in all) {
      final entryDayOnly = DateTime(entry.date.year, entry.date.month, entry.date.day);
      final key = _dayKey(entryDayOnly);
      if (grouped.containsKey(key)) {
        grouped[key]!.add(entry);
      }
    }

    // Ordina le emozioni di ogni giorno per orario
    for (final key in grouped.keys) {
      grouped[key]!.sort((a, b) => a.date.compareTo(b.date));
    }

    setState(() {
      _last7Days = days;
      _entriesByDay = grouped;
      _loading = false;
    });
  }

  String _formatGiornoCompleto(DateTime d) {
    final nomeGiorno = _giorniSettimana[d.weekday - 1];
    final nomeMese = _mesi[d.month - 1];
    return '$nomeGiorno ${d.day} $nomeMese';
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  //  TESTO DA CONDIVIDERE 

  String _buildReportText() {
    final buffer = StringBuffer();
    buffer.writeln('📔 Diario dell\'Umore — Riepilogo ultimi 7 giorni');
    if (_last7Days.isNotEmpty) {
      final start = _last7Days.first;
      final end = _last7Days.last;
      buffer.writeln(
          'Dal ${start.day.toString().padLeft(2, '0')}/${start.month.toString().padLeft(2, '0')}/${start.year} '
          'al ${end.day.toString().padLeft(2, '0')}/${end.month.toString().padLeft(2, '0')}/${end.year}');
    }
    buffer.writeln();

    for (final day in _last7Days) {
      final entries = _entriesByDay[_dayKey(day)] ?? [];
      buffer.writeln('──────────────────────');
      buffer.writeln(_formatGiornoCompleto(day).toUpperCase());
      buffer.writeln('──────────────────────');

      if (entries.isEmpty) {
        buffer.writeln('Emozioni assenti per questa giornata.');
      } else {
        for (final entry in entries) {
          buffer.writeln('${_formatTime(entry.date)} — ${entry.primaryMood}');
          if (entry.secondaryEmotions.isNotEmpty) {
            buffer.writeln('  Emozioni secondarie: ${entry.secondaryEmotions.join(', ')}');
          }
          buffer.writeln('  Sonno: ${entry.sleepQuality}');
          if (entry.description != null && entry.description!.trim().isNotEmpty) {
            buffer.writeln('  Nota: "${entry.description!.trim()}"');
          }
        }
      }
      buffer.writeln();
    }

    buffer.writeln('Generato con l\'app Diario dell\'Umore.');
    return buffer.toString();
  }

  Future<void> _share() async {
    final text = _buildReportText();
    await Share.share(text, subject: 'Diario dell\'Umore — Riepilogo settimanale');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = CupertinoTheme.of(context).brightness == Brightness.dark;
    final labelColor = isDark ? DarkColors.label : LightColors.label;
    final secondaryColor = isDark ? DarkColors.secondaryLabel : LightColors.secondaryLabel;
    final cardColor = isDark ? DarkColors.card : LightColors.card;

    return CupertinoPageScaffold(
      backgroundColor: isDark ? DarkColors.background : LightColors.background,
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Condividi con lo psicologo'),
      ),
      child: SafeArea(
        child: _loading
            ? const Center(child: CupertinoActivityIndicator())
            : Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      itemCount: _last7Days.length,
                      itemBuilder: (context, index) {
                        final day = _last7Days[index];
                        final entries = _entriesByDay[_dayKey(day)] ?? [];

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _formatGiornoCompleto(day),
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: labelColor,
                                ),
                              ),
                              const SizedBox(height: 10),
                              if (entries.isEmpty)
                                Text(
                                  'Emozioni assenti',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontStyle: FontStyle.italic,
                                    color: secondaryColor,
                                  ),
                                )
                              else
                                ...entries.map((entry) {
                                  final color = getColorForMood(entry.primaryMood);
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              entry.primaryMood,
                                              style: TextStyle(
                                                fontSize: 17,
                                                fontWeight: FontWeight.bold,
                                                color: color,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              _formatTime(entry.date),
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: secondaryColor,
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (entry.secondaryEmotions.isNotEmpty)
                                          Padding(
                                            padding: const EdgeInsets.only(top: 2),
                                            child: Text(
                                              'Emozioni secondarie: ${entry.secondaryEmotions.join(', ')}',
                                              style: TextStyle(fontSize: 13, color: secondaryColor),
                                            ),
                                          ),
                                        Padding(
                                          padding: const EdgeInsets.only(top: 2),
                                          child: Text(
                                            'Sonno: ${entry.sleepQuality}',
                                            style: TextStyle(fontSize: 13, color: secondaryColor),
                                          ),
                                        ),
                                        if (entry.description != null &&
                                            entry.description!.trim().isNotEmpty)
                                          Padding(
                                            padding: const EdgeInsets.only(top: 2),
                                            child: Text(
                                              '"${entry.description!.trim()}"',
                                              style: TextStyle(
                                                fontSize: 13,
                                                fontStyle: FontStyle.italic,
                                                color: secondaryColor,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  );
                                }),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: SizedBox(
                      width: double.infinity,
                      child: CupertinoButton.filled(
                        onPressed: _share,
                        child: const Text('Condividi'),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}