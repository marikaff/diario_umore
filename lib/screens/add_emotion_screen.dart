import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../models/emotion_entry.dart';
import '../data/emotion_data.dart';

class AddEmotionScreen extends StatefulWidget {
  final DateTime selectedDate;
  const AddEmotionScreen({super.key, required this.selectedDate});

  @override
  State<AddEmotionScreen> createState() => _AddEmotionScreenState();
}

class _AddEmotionScreenState extends State<AddEmotionScreen> {
  String? _selectedMood;
  final List<String> _secondaryEmotions = [];
  String _sleepQuality = 'Normale';
  final TextEditingController _descriptionController = TextEditingController();

  final List<Map<String, dynamic>> _moods = [
    {'emoji': '😄', 'label': 'Felicissimo'},
    {'emoji': '🙂', 'label': 'Felice'},
    {'emoji': '😐', 'label': 'Neutrale'},
    {'emoji': '😔', 'label': 'Triste'},
    {'emoji': '😭', 'label': 'Tristissimo'},
  ];

  final List<String> _availableSecondaryEmotions = [
    'Felicità',
    'Eccitazione',
    'Relax',
    'Sorpresa',    
    'Gratitudine',    
    'Noia',    
    'Stanchezza',   
    'Stress',   
    'Ansia',     
    'Paura',     
    'Rabbia',
    'Frustrazione',    
    'Disperazione',
  ];

  void _toggleSecondaryEmotion(String emotion) {
    setState(() {
      if (_secondaryEmotions.contains(emotion)) {
        _secondaryEmotions.remove(emotion);
      } else {
        _secondaryEmotions.add(emotion);
      }
    });
  }

  void _showAlert(String message) {
    showCupertinoDialog(
      context: context,
      builder: (_) => CupertinoAlertDialog(
        title: const Text('Attenzione'),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            child: const Text('OK'),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  void _saveEmotion() {
    if (_selectedMood == null) {
      _showAlert('Seleziona uno stato d\'animo');
      return;
    }

    // Salviamo ESATTAMENTE sulla data passata, aggiungendo solo l'ora corrente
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
      description: _descriptionController.text,
    );

    Provider.of<EmotionData>(context, listen: false).addEntry(entry);
    Navigator.pop(context);
  }

  void _showSleepQualityPicker() {
    showCupertinoModalPopup(
      context: context,
      builder: (_) => Container(
        height: 250,
        color: CupertinoColors.systemBackground.resolveFrom(context),
        child: CupertinoPicker(
          backgroundColor: CupertinoColors.systemBackground.resolveFrom(context),
          itemExtent: 32,
          scrollController: FixedExtentScrollController(
            initialItem: ['Bene', 'Normale', 'Male'].indexOf(_sleepQuality),
          ),
          onSelectedItemChanged: (index) {
            setState(() {
              _sleepQuality = ['Bene', 'Normale', 'Male'][index];
            });
          },
          children: ['Bene', 'Normale', 'Male'].map((s) => Center(child: Text(s))).toList(),
        ),
      ),
    );
  }

  Widget _buildSecondaryEmotionChip(String emotion) {
    final isSelected = _secondaryEmotions.contains(emotion);
    return GestureDetector(
      onTap: () => _toggleSecondaryEmotion(emotion),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? CupertinoColors.activeBlue : CupertinoColors.systemGrey4,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          emotion,
          style: TextStyle(
            color: isSelected ? CupertinoColors.white : CupertinoColors.black,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('Aggiungi Emozione'),
        leading: CupertinoNavigationBarBackButton(
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Come ti senti?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: _moods.map((mood) {
                  final isSelected = _selectedMood == mood['label'];
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedMood = mood['label'];
                      });
                    },
                    child: Column(
                      children: [
                        Text(
                          mood['emoji'],
                          style: const TextStyle(fontSize: 40),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          mood['label'],
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            color: isSelected ? CupertinoColors.activeBlue : CupertinoColors.label,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              const Text('Emozioni secondarie:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                children: _availableSecondaryEmotions.map(_buildSecondaryEmotionChip).toList(),
              ),
              const SizedBox(height: 24),
              const Text('Come hai dormito?', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              CupertinoButton(
                color: CupertinoColors.systemGrey4,
                onPressed: _showSleepQualityPicker,
                child: Text(_sleepQuality, style: const TextStyle(color: CupertinoColors.black)),
              ),
              const SizedBox(height: 24),
              const Text('Descrizione (opzionale)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              CupertinoTextField(
                controller: _descriptionController,
                placeholder: 'Scrivi qualcosa...',
                maxLines: 3,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: CupertinoColors.systemGrey6,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(height: 32),
              Center(
                child: CupertinoButton.filled(
                  onPressed: _saveEmotion,
                  child: const Text('Salva Emozione'),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}