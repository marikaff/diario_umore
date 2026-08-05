import 'package:flutter/cupertino.dart';
import 'screens/welcome_screen.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DiarioUmoreApp());
}

class DiarioUmoreApp extends StatelessWidget {
  const DiarioUmoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: themeNotifier,
      builder: (context, themeIndex, _) {
        // themeIndex: 0=sistema, 1=chiaro, 2=scuro
        CupertinoThemeData theme;
        if (themeIndex == 2) {
          theme = AppTheme.dark;
        } else if (themeIndex == 1) {
          theme = AppTheme.light;
        } else {
          // sistema, quello del dispositivo
          final isDark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
          theme = isDark ? AppTheme.dark : AppTheme.light;
        }

        return CupertinoApp(
          debugShowCheckedModeBanner: false,
          theme: theme,
          home: const WelcomeScreen(),
        );
      },
    );
  }
}