class EmotionEntry {
  final int? id;
  final DateTime date;
  final String primaryMood;
  final List<String> secondaryEmotions;
  final String sleepQuality;
  final String? description;

  EmotionEntry({
    this.id,
    required this.date,
    required this.primaryMood,
    required this.secondaryEmotions,
    required this.sleepQuality,
    this.description,
  });

  //salvataggio db
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'primaryMood': primaryMood,
      'secondaryEmotions': secondaryEmotions.join(','), // lista -> stringa
      'sleepQuality': sleepQuality,
      'description': description,
    };
  }

  // lettura db
  factory EmotionEntry.fromMap(Map<String, dynamic> map) {
    return EmotionEntry(
      id: map['id'],
      date: DateTime.parse(map['date']),
      primaryMood: map['primaryMood'],
      secondaryEmotions: map['secondaryEmotions'] != null &&
              map['secondaryEmotions'].toString().isNotEmpty
          ? map['secondaryEmotions'].toString().split(',')
          : [],
      sleepQuality: map['sleepQuality'],
      description: map['description'],
    );
  }
}