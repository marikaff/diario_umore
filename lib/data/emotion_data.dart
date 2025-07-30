import 'package:flutter/material.dart';
import '../models/emotion_entry.dart';

class EmotionData with ChangeNotifier {
  static final EmotionData _instance = EmotionData._internal();
  final List<EmotionEntry> _entries = [];

  EmotionData._internal();

  factory EmotionData() => _instance;

  void addEntry(EmotionEntry entry) {
    _entries.add(entry);
    notifyListeners(); // Aggiunto per notificare i listener
  }

  List<EmotionEntry> getEntriesForDay(DateTime day) {
    return _entries.where((entry) =>
        entry.date.year == day.year &&
        entry.date.month == day.month &&
        entry.date.day == day.day).toList();
  }

  List<EmotionEntry> get allEntries => _entries;
}