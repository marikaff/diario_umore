// Avvia l'app: È il punto di ingresso che lancia l'interfaccia utente sul telefono.

// Gestisce i dati: Configura il "Provider" per permettere a tutta l'app di ricordare e condividere le emozioni inserite.

// Imposta lo stile: Definisce il look dell'app come un'app nativa iOS (stile Cupertino) e imposta la navigazione principale.



import 'package:diario_umore/screens/login_screen.dart';
import 'package:flutter/cupertino.dart';
import 'main_tab_scaffold.dart';
import 'package:provider/provider.dart';
import 'package:diario_umore/data/emotion_data.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => EmotionData(),
      child: const DiarioUmoreApp(),
    ),
  );
}

class DiarioUmoreApp extends StatelessWidget {
  const DiarioUmoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const CupertinoApp(
      title: 'Diario dell\'Umore',
      home: MainTabScaffold(),
      debugShowCheckedModeBanner: false,
    );
  }
}
