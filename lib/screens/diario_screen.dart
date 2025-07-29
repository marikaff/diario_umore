import 'package:flutter/material.dart';

class DiarioScreen extends StatelessWidget {
  final moodController = TextEditingController();

  DiarioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Il mio umore")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            Text("Come ti senti oggi?"),
            TextField(
              controller: moodController,
              decoration: InputDecoration(hintText: "Scrivi il tuo umore..."),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // Qui poi salveremo su Firebase
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Umore salvato!")),
                );
              },
              child: Text("Salva"),
            ),
          ],
        ),
      ),
    );
  }
}