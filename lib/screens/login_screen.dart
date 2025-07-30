import 'package:flutter/cupertino.dart';

class LoginScreen extends StatelessWidget {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text("Login"),
      ),
      child: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/background.png',
                fit: BoxFit.cover,
              ),
            ),
            Container(
              color: CupertinoColors.systemBackground.resolveFrom(context).withOpacity(0.7),
            ),
            Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CupertinoTextField(
                    controller: emailController,
                    placeholder: "Email",
                    padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  ),
                  SizedBox(height: 16),
                  CupertinoTextField(
                    controller: passwordController,
                    placeholder: "Password",
                    obscureText: true,
                    padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  ),
                  SizedBox(height: 24),
                  CupertinoButton.filled(
                    onPressed: () {
                      Navigator.pushReplacementNamed(context, '/home');
                    },
                    child: Text("Accedi"),
                  ),
                  SizedBox(height: 12),
                  CupertinoButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/register');
                    },
                    child: Text("Non hai un account? Registrati"),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
