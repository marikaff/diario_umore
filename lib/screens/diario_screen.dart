import 'package:flutter/cupertino.dart';

class DiarioScreen extends StatelessWidget {
  final moodController = TextEditingController();

  DiarioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text("Il mio umore"),
      ),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            Text("Come ti senti oggi?"),
            SizedBox(height: 10),
            CupertinoTextField(
              controller: moodController,
              placeholder: "Scrivi il tuo umore...",
            ),
            SizedBox(height: 20),
            CupertinoButton.filled(
              child: Text("Salva"),
              onPressed: () {
                showCupertinoDialog(
                  context: context,
                  builder: (context) => CupertinoAlertDialog(
                    title: Text("Umore salvato!"),
                    actions: [
                      CupertinoDialogAction(
                        child: Text("OK"),
                        onPressed: () => Navigator.pop(context),
                      )
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
