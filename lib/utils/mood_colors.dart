import 'package:flutter/cupertino.dart';

Color getColorForMood(String mood) {
  switch (mood.toLowerCase()) {
    case 'felicissimo':
      return const Color(0xFF6FCF97); // verde pastello medio
    case 'felice':
      return const Color(0xFF95D5B2); // verde chiaro ma definito
    case 'neutro':
      return const Color(0xFF7FDBFF); // azzurro pastello brillante
    case 'triste':
      return const Color(0xFFFFB74D); // arancione pastello medio
    case 'tristissimo':
      return const Color(0xFFFF8A80); // rosso pastello medio
    default:
      return const Color(0xFF90CAF9); // blu pastello medio
  }
}
