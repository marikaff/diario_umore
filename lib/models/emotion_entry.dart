import 'package:flutter/material.dart';

class EmotionEntry {
  final DateTime date;
  final String primaryMood;
  final List<String> secondaryEmotions;
  final String sleepQuality;
  final String? description;

  EmotionEntry({
    required this.date,
    required this.primaryMood,
    required this.secondaryEmotions,
    required this.sleepQuality,
    this.description,
  });
}

// Rappresenta una singola "emozione registrata" con tutti i campi: data, umore primario, emozioni secondarie, sonno, descrizione.
// È una classe che contiene i dati di ogni emozione aggiunta.