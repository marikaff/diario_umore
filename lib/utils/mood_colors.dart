import 'package:flutter/material.dart';

Color getColorForMood(String mood) {
  switch (mood.toLowerCase()) {
    case 'felicissimo':
      return const Color.fromARGB(255, 39, 198, 45);
    case 'felice':
      return const Color.fromARGB(255, 93, 127, 53);
    case 'neutro':
      return const Color.fromARGB(255, 59, 255, 245);
    case 'triste':
      return const Color.fromARGB(255, 201, 121, 16);
    case 'tristissimo':
      return const Color.fromARGB(255, 175, 37, 37);
    default:
      return const Color.fromARGB(255, 66, 129, 224);
  }
}
