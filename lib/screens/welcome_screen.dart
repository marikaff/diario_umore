import 'package:flutter/cupertino.dart';
import '../database/database_helper.dart';
import 'home_screen.dart';
import 'splash_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool _loading = true;
  String? _nomeUtente;

  // Campi form primo avvio
  final TextEditingController _nomeController = TextEditingController();
  DateTime _dataNascita = DateTime(2000, 1, 1);
  String _sesso = 'Maschio';

  final List<String> _opzioniSesso = ['Maschio', 'Femmina', 'Preferisco non dirlo'];

  @override
  void initState() {
    super.initState();
    _checkProfilo();
  }

  /// Controlla se il profilo esiste già nel db
  Future<void> _checkProfilo() async {
    final profilo = await DatabaseHelper.instance.getProfilo();
    if (!mounted) return;

    if (profilo != null) {
      // Profilo già esistente → mostra il saluto personalizzato e poi va a guide
      setState(() => _nomeUtente = profilo['nome'] as String);
      await Future.delayed(const Duration(milliseconds: 1500));
      if (!mounted) return;
      _goToHome();
    } else {
      setState(() => _loading = false);
    }
  }

  void _goToHome() {
    Navigator.pushReplacement(
      context,
      CupertinoPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  /// Mostra il picker per la data di nascita
  void _showDatePicker() {
    showCupertinoModalPopup(
      context: context,
      builder: (_) => Container(
        height: 280,
        color: CupertinoColors.systemBackground.resolveFrom(context),
        child: Column(
          children: [
            // Barra con pulsante Conferma
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: CupertinoColors.separator),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Data di nascita',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: CupertinoColors.label,
                    ),
                  ),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: const Text('Conferma'),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Expanded(
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.date,
                initialDateTime: _dataNascita,
                maximumDate: DateTime.now(),
                minimumDate: DateTime(1900),
                onDateTimeChanged: (date) {
                  setState(() => _dataNascita = date);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Mostra il picker per il sesso
  void _showSessoPicker() {
    showCupertinoModalPopup(
      context: context,
      builder: (_) => Container(
        height: 280,
        color: CupertinoColors.systemBackground.resolveFrom(context),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: CupertinoColors.separator),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Sesso',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: CupertinoColors.label,
                    ),
                  ),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: const Text('Conferma'),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Expanded(
              child: CupertinoPicker(
                backgroundColor: CupertinoColors.systemBackground.resolveFrom(context),
                itemExtent: 36,
                scrollController: FixedExtentScrollController(
                  initialItem: _opzioniSesso.indexOf(_sesso),
                ),
                onSelectedItemChanged: (index) {
                  setState(() => _sesso = _opzioniSesso[index]);
                },
                children: _opzioniSesso
                    .map((s) => Center(child: Text(s)))
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Salva il profilo nel DB e va alla Home
  Future<void> _salva() async {
    final nome = _nomeController.text.trim();

    if (nome.isEmpty) {
      showCupertinoDialog(
        context: context,
        builder: (_) => CupertinoAlertDialog(
          title: const Text('Attenzione'),
          content: const Text('Inserisci il tuo nome per continuare.'),
          actions: [
            CupertinoDialogAction(
              child: const Text('OK'),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      );
      return;
    }

    await DatabaseHelper.instance.saveProfilo(
      nome: nome,
      dataNascita: _dataNascita.toIso8601String(),
      sesso: _sesso,
    );

    if (!mounted) return;
    _goToHome();
  }

  String _formatData(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return SplashScreen(nome: _nomeUtente);
    }

    return CupertinoPageScaffold(
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),

              // Titolo
              const Text(
                'Benvenuto 👋',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: CupertinoColors.label,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Dicci qualcosa su di te per iniziare.',
                style: TextStyle(
                  fontSize: 16,
                  color: CupertinoColors.secondaryLabel,
                ),
              ),

              const SizedBox(height: 48),

              // --- Nome ---
              const Text(
                'Nome',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: CupertinoColors.secondaryLabel,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              CupertinoTextField(
                controller: _nomeController,
                placeholder: 'Es. Marco',
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: CupertinoColors.systemGrey6,
                  borderRadius: BorderRadius.circular(12),
                ),
                style: const TextStyle(fontSize: 17),
                textCapitalization: TextCapitalization.words,
              ),

              const SizedBox(height: 28),

              // --- Data di nascita ---
              const Text(
                'Data di nascita',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: CupertinoColors.secondaryLabel,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _showDatePicker,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: CupertinoColors.systemGrey6,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _formatData(_dataNascita),
                        style: const TextStyle(fontSize: 17),
                      ),
                      const Icon(
                        CupertinoIcons.calendar,
                        color: CupertinoColors.secondaryLabel,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // --- Sesso ---
              const Text(
                'Sesso',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: CupertinoColors.secondaryLabel,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _showSessoPicker,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: CupertinoColors.systemGrey6,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _sesso,
                        style: const TextStyle(fontSize: 17),
                      ),
                      const Icon(
                        CupertinoIcons.chevron_down,
                        color: CupertinoColors.secondaryLabel,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 56),

              // --- Pulsante Continua ---
              SizedBox(
                width: double.infinity,
                child: CupertinoButton.filled(
                  onPressed: _salva,
                  borderRadius: BorderRadius.circular(14),
                  child: const Text(
                    'Continua',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nomeController.dispose();
    super.dispose();
  }
}