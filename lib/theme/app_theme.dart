import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryColor = Color(0xFF007AFF); // Blu iOS
  static const Color secondaryColor = Color(0xFF34C759); // Verde iOS
  static const Color backgroundColor = Color(0xFFF2F2F7); // Grigio chiaro
  static const Color surfaceColor = CupertinoColors.systemBackground;
  static const Color errorColor = Color(0xFFFF3B30); // Rosso iOS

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

  static CupertinoThemeData get cupertinoTheme {
    return CupertinoThemeData(
      brightness: Brightness.light,
      primaryColor: primaryColor,
      barBackgroundColor: surfaceColor,
      scaffoldBackgroundColor: backgroundColor,
      textTheme: CupertinoTextThemeData(
        navTitleTextStyle: headlineStyle.copyWith(fontSize: 20),
        textStyle: bodyStyle,
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.cupertinoTheme,
      home: SafeArea(
        child: CupertinoPageScaffold(
          navigationBar: CupertinoNavigationBar(
            middle: Text('App iOS Style'),
          ),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                CupertinoButton.filled(
                  onPressed: () {},
                  child: Text('Pulsante iOS'),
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
                  onValueChanged: (value) {
                    // gestisci valore
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
