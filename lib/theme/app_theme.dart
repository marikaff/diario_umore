import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class AppTheme {
  // Colori principali (stile iOS)
  static const Color primaryColor = Color(0xFF007AFF); // Blu iOS
  static const Color secondaryColor = Color(0xFF34C759); // Verde iOS
  static const Color backgroundColor = Color(0xFFF2F2F7); // Grigio chiaro iOS
  static const Color surfaceColor = CupertinoColors.systemBackground;
  static const Color errorColor = Color(0xFFFF3B30); // Rosso iOS

  // Testi (stile iOS)
  static const TextStyle headlineStyle = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: CupertinoColors.label,
    letterSpacing: -0.5,
  );

  static const TextStyle bodyStyle = TextStyle(
    fontSize: 17,
    color: CupertinoColors.label,
    height: 1.4,
  );

  static ThemeData get materialTheme {
    return ThemeData(
      useMaterial3: false, // Disabilita Material 3 per avvicinarsi a iOS
      brightness: Brightness.light,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: backgroundColor,
      appBarTheme: AppBarTheme(
        backgroundColor: surfaceColor,
        foregroundColor: CupertinoColors.label,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: headlineStyle.copyWith(fontSize: 20),
      ),
      // Altri elementi del tema Material...
    );
  }

  static CupertinoThemeData get cupertinoTheme {
    return CupertinoThemeData(
      brightness: Brightness.light,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: backgroundColor,
      barBackgroundColor: surfaceColor,
      textTheme: CupertinoTextThemeData(
        navTitleTextStyle: headlineStyle.copyWith(fontSize: 20),
        textStyle: bodyStyle,
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CupertinoApp(
      theme: AppTheme.cupertinoTheme,
      home: SafeArea( // Aggiunto SafeArea per evitare overflow
        child: CupertinoPageScaffold(
          navigationBar: CupertinoNavigationBar(
            middle: Text('App iOS Style'),
          ),
          child: SingleChildScrollView( // Aggiunto per evitare overflow
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                // Esempi di componenti Cupertino
                CupertinoButton(
                  onPressed: () {},
                  child: Text('Pulsante iOS'),
                  color: AppTheme.primaryColor,
                ),
                SizedBox(height: 20),
                CupertinoTextField(
                  placeholder: 'Input stile iOS',
                  padding: EdgeInsets.all(12),
                ),
                SizedBox(height: 20),
                CupertinoSlidingSegmentedControl<int>(
                  groupValue: 0,
                  children: {
                    0: Text('Opzione 1'),
                    1: Text('Opzione 2'),
                  },
                  onValueChanged: (value) {},
                ),
                // Aggiungi altri widget qui
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Per risolvere "bottom overflowed by 2.0 pixels":
// 1. Usa SingleChildScrollView come contenitore principale
// 2. Aggiungi SafeArea
// 3. Specifica padding appropriato
// 4. Assicurati che i widget figli abbiano dimensioni finite