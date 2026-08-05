import 'package:flutter/cupertino.dart';
import 'dart:math';
import '../database/database_helper.dart';
import '../models/emotion_entry.dart';

class AddEmotionScreen extends StatefulWidget {
  final DateTime selectedDate;

  const AddEmotionScreen({
    super.key,
    required this.selectedDate,
  });

  @override
  State<AddEmotionScreen> createState() => _AddEmotionScreenState();
}

class _AddEmotionScreenState extends State<AddEmotionScreen> {

  String? _selectedMood;
  final List<String> _secondaryEmotions = [];
  String _sleepQuality = 'Normale';
  final TextEditingController _descriptionController = TextEditingController();

  // ==================== FRASI MOTIVAZIONALI IN CIMA ====================
  static const List<String> _frasi = [
    'Ogni emozione che senti è valida. 💙',
    'Prenditi cura di te, un giorno alla volta. 🌱',
    'Registrare come ti senti è già un gesto di cura. ✨',
    'Sei più forte di quello che pensi. 💪',
    'Le emozioni passano, tu rimani. 🌊',
    'Oggi conta. Sei qui, e questo è già tanto. 🌟',
    'Ascoltarti è il primo passo per stare meglio. 🎯',
    'Ogni giorno è una nuova possibilità. 🌅',
    'Il solo fatto che sei qui, vuol dire che ti vuoi bene. 🫂',
  ];

  // ==================== MESSAGGI POST-SALVATAGGIO PER MOOD ====================
  static const Map<String, List<String>> _messaggiMood = {
    'Felicissimo': [
      'Che energia! Continua così, sei una forza! 🚀',
      'Fantastico! Giorni così vanno vissuti al massimo. 🌟',
      'Sei al top! Ricordati di questo momento nei giorni grigi. ⭐',
    ],
    'Felice': [
      'Ottimo! Vai alla grande, continua così. 😊',
      'Belle sensazioni! Goditi ogni momento. 🌈',
      'Bene! Un sorriso al giorno fa sempre bene. 😄',
    ],
    'Neutrale': [
      'Va bene così. Anche i giorni tranquilli hanno il loro valore. 🌿',
      'Non ogni giorno deve essere straordinario. Ci sei, e conta. 🙂',
      'La calma è una forza. Prenditi il tuo tempo. ☁️',
    ],
    'Triste': [
      'Non scoraggiarti, i momenti difficili passano. 🌦️',
      'Svagati un po\': fai una passeggiata, ascolta musica. 🎵',
      'È ok non stare bene. Prenditi cura di te oggi. 🫂',
      'Anche i giorni grigi fanno parte del viaggio. Sei in buone mani. 💙',
    ],
    'Tristissimo': [
      'Mi dispiace che tu stia passando un momento difficile. Sei forte. 💙',
      'Non devi affrontare tutto da solo. Parla con qualcuno di cui ti fidi. 🫂',
      'Un passo alla volta. Anche solo alzarsi dal letto oggi è già tanto. 🌱',
      'Prova a fare una piccola cosa per te: una tisana, un po\' d\'aria fresca. 🍃',
    ],
  };

  late final String _fraseDelGiorno;

  // ==================== MOODS ====================
  final List<Map<String, dynamic>> _moods = [
    {'emoji': '😄', 'label': 'Felicissimo'},
    {'emoji': '🙂', 'label': 'Felice'},
    {'emoji': '😐', 'label': 'Neutrale'},
    {'emoji': '😔', 'label': 'Triste'},
    {'emoji': '😭', 'label': 'Tristissimo'},
  ];

  // ==================== EMOZIONI SECONDARIE ====================
  final List<String> _availableSecondary = [
    'Felicità', 'Eccitazione', 'Relax', 'Sorpresa', 'Gratitudine',
    'Noia', 'Stanchezza', 'Stress', 'Ansia', 'Paura', 'Rabbia',
    'Frustrazione', 'Disperazione', 'Solitudine',
  ];

  @override
  void initState() {
    super.initState();
    _fraseDelGiorno = _frasi[Random().nextInt(_frasi.length)];
  }

  // ==================== STREAK ====================
  Future<int> _calcolaStreak() async {
    final db = await DatabaseHelper.instance.database;
    final result = await db.query('emotion_entries', orderBy: 'date DESC');
    if (result.isEmpty) return 1;

    final entries = result.map((e) => EmotionEntry.fromMap(e)).toList();
    final giorni = <String>{};
    for (var e in entries) {
      giorni.add('${e.date.year}-${e.date.month}-${e.date.day}');
    }

    int streak = 0;
    DateTime check = DateTime.now();
    while (true) {
      final key = '${check.year}-${check.month}-${check.day}';
      if (giorni.contains(key)) {
        streak++;
        check = check.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }

  // ==================== SALVATAGGIO ====================
  Future<void> _saveEmotion() async {
    if (_selectedMood == null) {
      showCupertinoDialog(
        context: context,
        builder: (_) => CupertinoAlertDialog(
          title: const Text('Attenzione'),
          content: const Text('Seleziona uno stato d\'animo prima di salvare.'),
          actions: [
            CupertinoDialogAction(
              child: const Text('OK'),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      );
      return;
    }

    final now = DateTime.now();
    final dateToSave = DateTime(
      widget.selectedDate.year,
      widget.selectedDate.month,
      widget.selectedDate.day,
      now.hour,
      now.minute,
    );

    final entry = EmotionEntry(
      date: dateToSave,
      primaryMood: _selectedMood!,
      secondaryEmotions: _secondaryEmotions,
      sleepQuality: _sleepQuality,
      description: _descriptionController.text.trim(),
    );

    await DatabaseHelper.instance.insertEmotion(entry);

    if (!mounted) return;

    final streak = await _calcolaStreak();
    final messaggi = _messaggiMood[_selectedMood!] ?? _messaggiMood['Neutrale']!;
    final messaggio = messaggi[Random().nextInt(messaggi.length)];

    if (!mounted) return;
    _showSuccessDialog(messaggio, streak);
  }

  void _showSuccessDialog(String messaggio, int streak) {
    showCupertinoDialog(
      context: context,
      builder: (_) => CupertinoAlertDialog(
        title: Text(_selectedMood == 'Tristissimo' || _selectedMood == 'Triste'
            ? 'Ci siamo 💙'
            : 'Ottimo! 🎉'),
        content: Column(
          children: [
            const SizedBox(height: 8),
            Text(
              messaggio,
              style: const TextStyle(fontSize: 15),
            ),
            if (streak >= 2) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: CupertinoColors.systemOrange.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🔥', style: TextStyle(fontSize: 20)),
                    const SizedBox(width: 8),
                    Text(
                      '$streak giorni consecutivi!',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: CupertinoColors.systemOrange,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        actions: [
          CupertinoDialogAction(
            child: const Text('Grazie'),
            onPressed: () {
              Navigator.pop(context);
              _reset();
            },
          ),
        ],
      ),
    );
  }

  void _reset() {
    setState(() {
      _selectedMood = null;
      _secondaryEmotions.clear();
      _sleepQuality = 'Normale';
      _descriptionController.clear();
    });
  }

  // sonno
  void _showSleepPicker() {
    showCupertinoModalPopup(
      context: context,
      builder: (_) => Container(
        height: 260,
        color: CupertinoColors.systemBackground.resolveFrom(context),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: CupertinoColors.separator.resolveFrom(context))),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Qualità del sonno',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: const Text('Conferma'),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Expanded(
              child: CupertinoPicker(
                backgroundColor: CupertinoColors.systemBackground.resolveFrom(context),
                itemExtent: 36,
                scrollController: FixedExtentScrollController(
                  initialItem: ['Bene', 'Normale', 'Male'].indexOf(_sleepQuality),
                ),
                onSelectedItemChanged: (i) =>
                    setState(() => _sleepQuality = ['Bene', 'Normale', 'Male'][i]),
                children: ['Bene', 'Normale', 'Male']
                    .map((s) => Center(child: Text(s, style: const TextStyle(fontSize: 18))))
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== UI ====================
  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Come stai?'),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ---- Frase motivazionale ----
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: CupertinoColors.activeBlue.resolveFrom(context).withOpacity(0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: CupertinoColors.activeBlue.resolveFrom(context).withOpacity(0.2),
                  ),
                ),
                child: Text(
                  _fraseDelGiorno,
                  style: TextStyle(
                    fontSize: 14,
                    color: CupertinoColors.activeBlue.resolveFrom(context),
                    fontStyle: FontStyle.italic,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

              const SizedBox(height: 28),

              // ---- Mood primario ----
              Text(
                'COME TI SENTI?',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: CupertinoColors.secondaryLabel.resolveFrom(context),
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: _moods.map((mood) {
                  final isSelected = _selectedMood == mood['label'];
                  return GestureDetector(
                    onTap: () => setState(() => _selectedMood = mood['label']),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? CupertinoColors.activeBlue.resolveFrom(context).withOpacity(0.12)
                            : CupertinoColors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected
                              ? CupertinoColors.activeBlue.resolveFrom(context)
                              : CupertinoColors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(mood['emoji'],
                              style: TextStyle(fontSize: isSelected ? 38 : 32)),
                          const SizedBox(height: 4),
                          Text(
                            mood['label'],
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: isSelected
                                  ? CupertinoColors.activeBlue.resolveFrom(context)
                                  : CupertinoColors.secondaryLabel.resolveFrom(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 28),

              // ---- Emozioni secondarie ----
              Text(
                'EMOZIONI SECONDARIE',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: CupertinoColors.secondaryLabel.resolveFrom(context),
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 12),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _availableSecondary.map((emotion) {
                  final isSelected = _secondaryEmotions.contains(emotion);
                  return GestureDetector(
                    onTap: () => setState(() {
                      if (isSelected) {
                        _secondaryEmotions.remove(emotion);
                      } else {
                        _secondaryEmotions.add(emotion);
                      }
                    }),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? CupertinoColors.activeBlue.resolveFrom(context)
                            : CupertinoColors.systemGrey6.resolveFrom(context),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        emotion,
                        style: TextStyle(
                          fontSize: 13,
                          color: isSelected
                              ? CupertinoColors.white
                              : CupertinoColors.label.resolveFrom(context),
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 28),

              // ---- Qualità del sonno ----
              Text(
                'COME HAI DORMITO?',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: CupertinoColors.secondaryLabel.resolveFrom(context),
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 12),

              GestureDetector(
                onTap: _showSleepPicker,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: CupertinoColors.systemGrey6.resolveFrom(context),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Text(
                        _sleepQuality == 'Bene'
                            ? 'Bene'
                            : _sleepQuality == 'Normale'
                                ? 'Normale'
                                : 'Male',
                        style: const TextStyle(fontSize: 16),
                      ),
                      const Spacer(),
                      Icon(CupertinoIcons.chevron_down,
                          size: 16,
                          color: CupertinoColors.secondaryLabel.resolveFrom(context)),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // ---- Nota / descrizione ----
              Text(
                'NOTA (OPZIONALE)',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: CupertinoColors.secondaryLabel.resolveFrom(context),
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 12),

              CupertinoTextField(
                controller: _descriptionController,
                placeholder: 'Com\'è andata oggi? Cosa hai in mente?',
                maxLines: 4,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: CupertinoColors.systemGrey6.resolveFrom(context),
                  borderRadius: BorderRadius.circular(12),
                ),
                style: const TextStyle(fontSize: 15, height: 1.5),
              ),

              const SizedBox(height: 36),

              // ---- Pulsante salva ----
              SizedBox(
                width: double.infinity,
                child: CupertinoButton.filled(
                  onPressed: _saveEmotion,
                  borderRadius: BorderRadius.circular(14),
                  child: const Text(
                    'Salva',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }
}