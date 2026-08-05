import 'package:flutter/cupertino.dart';
import '../utils/settings_service.dart';

// NON USATA!!!!!!!!!!!!!!!!!!!!!!
// !!!!!!!!!!!!!
// !!!!!!!!!!!!!!!!!!!!!!!!
// !!!!!!!!!!!!!!!!!!!!
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final SettingsService service = SettingsService();

  String? savedPassword;

  @override
  void initState() {
    super.initState();
    loadPassword();
  }

  void loadPassword() async {
    final settings = await service.load();
    savedPassword = settings.password;
  }

  void login() async {
    // se non c'è password salvata, entra direttamente
    if (savedPassword == null) {
      Navigator.pushReplacementNamed(context, '/home');
      return;
    }

    if (passwordController.text == savedPassword) {
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      showCupertinoDialog(
        context: context,
        builder: (_) => const CupertinoAlertDialog(
          title: Text("Errore"),
          content: Text("Password errata"),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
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
              color: CupertinoColors.systemBackground
                  .resolveFrom(context)
                  .withOpacity(0.7),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CupertinoTextField(
                    controller: passwordController,
                    placeholder: "Password",
                    obscureText: true,
                    padding: const EdgeInsets.all(12),
                  ),

                  const SizedBox(height: 24),

                  CupertinoButton.filled(
                    onPressed: login,
                    child: const Text("Accedi"),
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