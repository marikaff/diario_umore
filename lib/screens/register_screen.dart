import 'package:flutter/material.dart';

class RegisterScreen extends StatefulWidget {
  RegisterScreen({super.key});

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
      // qui puoi aggiungere la logica di registrazione
      Navigator.pushReplacementNamed(context, '/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Registrati")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: "Nome"),
                      validator: (val) => val == null || val.isEmpty ? 'Inserisci il nome' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: surnameController,
                      decoration: const InputDecoration(labelText: "Cognome"),
                      validator: (val) => val == null || val.isEmpty ? 'Inserisci il cognome' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: ageController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: "Età"),
                      validator: (val) {
                        if (val == null || val.isEmpty) return 'Inserisci l\'età';
                        final age = int.tryParse(val);
                        if (age == null || age <= 0 || age > 120) return 'Età non valida';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: gender,
                      hint: const Text("Sesso"),
                      items: genders
                          .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                          .toList(),
                      onChanged: (val) {
                        setState(() {
                          gender = val;
                        });
                      },
                      validator: (val) => val == null ? 'Seleziona il sesso' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: emailController,
                decoration: const InputDecoration(labelText: "Email"),
                keyboardType: TextInputType.emailAddress,
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Inserisci email';
                  if (!val.contains('@')) return 'Email non valida';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: passwordController,
                decoration: const InputDecoration(labelText: "Password"),
                obscureText: true,
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Inserisci password';
                  if (val.length < 6) return 'Minimo 6 caratteri';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: confirmPasswordController,
                decoration: const InputDecoration(labelText: "Conferma Password"),
                obscureText: true,
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Conferma la password';
                  if (val != passwordController.text) return 'Le password non coincidono';
                  return null;
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _register,
                  child: const Text("Registrati"),
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text("Hai già un account? Accedi"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
