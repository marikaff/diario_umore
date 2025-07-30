import 'package:flutter/cupertino.dart';
import 'main_tab_scaffold.dart'; // path corretto

void main() {
  runApp(const DiarioUmoreApp());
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
