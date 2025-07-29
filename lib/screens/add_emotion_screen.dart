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
    return Scaffold(
      appBar: AppBar(title: const Text('Aggiungi Emozione')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Come ti senti oggi?', style: TextStyle(fontSize: 18)),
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
                        style: TextStyle(fontSize: 32, color: isSelected ? Colors.blue : Colors.black),
                      ),
                      Text(
                        mood['label'],
                        style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            const Text('Emozioni secondarie:', style: TextStyle(fontSize: 16)),
            Wrap(
              spacing: 8,
              children: _availableSecondaryEmotions.map((emotion) {
                final isSelected = _secondaryEmotions.contains(emotion);
                return FilterChip(
                  label: Text(emotion),
                  selected: isSelected,
                  onSelected: (_) => _toggleSecondaryEmotion(emotion),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            const Text('Come hai dormito?', style: TextStyle(fontSize: 16)),
            DropdownButton<String>(
              value: _sleepQuality,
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
            const Text('Descrizione (opzionale)', style: TextStyle(fontSize: 16)),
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
              ),
            )
          ],
        ),
      ),
    );
  }
}
