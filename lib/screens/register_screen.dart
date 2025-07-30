import 'package:flutter/cupertino.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController surnameController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  String? gender;
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  final List<String> genders = ['Maschio', 'Femmina', 'Altro'];

  void _register() {
    if (_formKey.currentState!.validate()) {
      Navigator.pushReplacementNamed(context, '/home');
    }
  }

  void _showGenderPicker() {
    showCupertinoModalPopup(
      context: context,
      builder: (_) => Container(
        height: 250,
        color: CupertinoColors.systemBackground.resolveFrom(context),
        child: CupertinoPicker(
          backgroundColor: CupertinoColors.systemBackground.resolveFrom(context),
          itemExtent: 32,
          scrollController: FixedExtentScrollController(
            initialItem: gender == null ? 0 : genders.indexOf(gender!),
          ),
          onSelectedItemChanged: (index) {
            setState(() {
              gender = genders[index];
            });
          },
          children: genders.map((g) => Center(child: Text(g))).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text("Registrati"),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: CupertinoTextField(
                        controller: nameController,
                        placeholder: "Nome",
                        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CupertinoTextField(
                        controller: surnameController,
                        placeholder: "Cognome",
                        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CupertinoTextField(
                        controller: ageController,
                        placeholder: "Età",
                        keyboardType: TextInputType.number,
                        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: _showGenderPicker,
                        child: AbsorbPointer(
                          child: CupertinoTextField(
                            placeholder: "Sesso",
                            controller: TextEditingController(text: gender ?? ''),
                            padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                            suffix: Icon(CupertinoIcons.chevron_down),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                CupertinoTextField(
                  controller: emailController,
                  placeholder: "Email",
                  keyboardType: TextInputType.emailAddress,
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                ),
                const SizedBox(height: 12),
                CupertinoTextField(
                  controller: passwordController,
                  placeholder: "Password",
                  obscureText: true,
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                ),
                const SizedBox(height: 12),
                CupertinoTextField(
                  controller: confirmPasswordController,
                  placeholder: "Conferma Password",
                  obscureText: true,
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: CupertinoButton.filled(
                    onPressed: _register,
                    child: const Text("Registrati"),
                  ),
                ),
                CupertinoButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text("Hai già un account? Accedi"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
