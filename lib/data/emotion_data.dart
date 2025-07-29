import '../models/emotion_entry.dart';

class EmotionData {
  static final EmotionData _instance = EmotionData._internal();
  final List<EmotionEntry> _entries = [];

  EmotionData._internal();

  factory EmotionData() => _instance;

  void addEntry(EmotionEntry entry) {
    _entries.add(entry);
  }

  List<EmotionEntry> getEntriesForDay(DateTime day) {
    return _entries.where((entry) =>
        entry.date.year == day.year &&
        entry.date.month == day.month &&
        entry.date.day == day.day).toList();
  }

  List<EmotionEntry> get allEntries => _entries;
}

// È una classe (di solito singleton o simile) che mantiene una lista in memoria di tutte le emozioni aggiunte.
// Funge da storage temporaneo di tutte le emozioni raccolte.