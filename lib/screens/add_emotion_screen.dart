import 'package:flutter/material.dart';
import '../models/emotion_entry.dart';
import '../data/emotion_data.dart';

class AddEmotionScreen extends StatefulWidget {
  const AddEmotionScreen({super.key});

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
    'Rabbia',
    'Ansia',
    'Relax',
    'Eccitazione',
    'Paura',
    'Sorpresa',
    'Frustrazione',
    'Gratitudine',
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

  void _saveEmotion() {
    if (_selectedMood == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seleziona uno stato d\'animo')),
      );
      return;
    }

    final entry = EmotionEntry(
      date: DateTime.now(),
      primaryMood: _selectedMood!,
      secondaryEmotions: _secondaryEmotions,
      sleepQuality: _sleepQuality,
      description: _descriptionController.text,
    );

    EmotionData().addEntry(entry);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Aggiungi Emozione')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Come ti senti oggi?', style: textTheme.titleMedium),
            const SizedBox(height: 8),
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
                        style: TextStyle(
                          fontSize: 32,
                          color: isSelected ? colorScheme.primary : Colors.black,
                        ),
                      ),
                      Text(
                        mood['label'],
                        style: TextStyle(
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected ? colorScheme.primary : null,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            Text('Emozioni secondarie:', style: textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _availableSecondaryEmotions.map((emotion) {
                final isSelected = _secondaryEmotions.contains(emotion);
                return FilterChip(
                  label: Text(emotion),
                  selected: isSelected,
                  selectedColor: colorScheme.primary.withOpacity(0.2),
                  onSelected: (_) => _toggleSecondaryEmotion(emotion),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            Text('Come hai dormito?', style: textTheme.titleSmall),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _sleepQuality,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
              items: ['Bene', 'Normale', 'Male'].map((s) {
                return DropdownMenuItem(value: s, child: Text(s));
              }).toList(),
              onChanged: (val) {
                setState(() {
                  _sleepQuality = val!;
                });
              },
            ),
            const SizedBox(height: 24),
            Text('Descrizione (opzionale)', style: textTheme.titleSmall),
            const SizedBox(height: 8),
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                hintText: 'Scrivi qualcosa...',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 32),
            Center(
              child: ElevatedButton.icon(
                onPressed: _saveEmotion,
                icon: const Icon(Icons.save),
                label: const Text('Salva Emozione'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  foregroundColor: colorScheme.onPrimary,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  textStyle: textTheme.titleMedium,
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
