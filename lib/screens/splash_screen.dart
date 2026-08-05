import 'package:flutter/cupertino.dart';

/// Schermata mostrata durante l'avvio dell'app, mentre viene controllato
/// se esiste già un profilo salvato. Come si attiva
/// mostra il logo animato e non appena il nome utente è
/// disponibile — un saluto personalizzato in base all'ora del giorno.
class SplashScreen extends StatefulWidget {
  /// Nome dell'utente, se l'utente si è gia registrato. Finché è `null`
  /// viene mostrato solo il logo, in attesa che il controllo sul database
  /// finisca.
  final String? nome;

  const SplashScreen({super.key, this.nome});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _logoController;
  late final AnimationController _greetingController;
  late final AnimationController _pencilController;

  @override
  void initState() {
    super.initState();

    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();

    _greetingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _pencilController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    if (widget.nome != null) {
      _greetingController.forward();
    }
  }

  @override
  void didUpdateWidget(covariant SplashScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Il nome è appena diventato disponibile: mostra il saluto.
    if (oldWidget.nome == null && widget.nome != null) {
      _greetingController.forward();
    }
  }

  @override
  void dispose() {
    _logoController.dispose();
    _greetingController.dispose();
    _pencilController.dispose();
    super.dispose();
  }

  /// Restituisce il saluto adatto all'ora corrente.
  String _salutoOrario() {
    final ora = DateTime.now().hour;
    if (ora >= 5 && ora < 12) return 'Buongiorno';
    if (ora >= 12 && ora < 18) return 'Buon pomeriggio';
    return 'Buonasera';
  }

  @override
  Widget build(BuildContext context) {
    final nome = widget.nome;

    return CupertinoPageScaffold(
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // --- Logo animato ---
                ScaleTransition(
                  scale: CurvedAnimation(
                    parent: _logoController,
                    curve: Curves.easeOutBack,
                  ),
                  child: FadeTransition(
                    opacity: CurvedAnimation(
                      parent: _logoController,
                      curve: const Interval(0.0, 0.6),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: Image.asset(
                        'assets/icon.png',
                        width: 96,
                        height: 96,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 36),

                // --- Saluto (compare quando il nome è disponibile) ---
                FadeTransition(
                  opacity: _greetingController,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.12),
                      end: Offset.zero,
                    ).animate(
                      CurvedAnimation(
                        parent: _greetingController,
                        curve: Curves.easeOut,
                      ),
                    ),
                    child: nome == null
                        ? const SizedBox(height: 118)
                        : Column(
                            children: [
                              Text(
                                'BENTORNATO',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 2,
                                  color: CupertinoColors.secondaryLabel
                                      .resolveFrom(context),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                '${_salutoOrario()}, $nome',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: CupertinoColors.label
                                      .resolveFrom(context),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Come stai oggi?',
                                style: TextStyle(
                                  fontSize: 17,
                                  color: CupertinoColors.secondaryLabel
                                      .resolveFrom(context),
                                ),
                              ),
                              const SizedBox(height: 28),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  RotationTransition(
                                    turns: Tween<double>(
                                      begin: -0.04,
                                      end: 0.04,
                                    ).animate(_pencilController),
                                    child: Icon(
                                      CupertinoIcons.pencil,
                                      size: 16,
                                      color: CupertinoColors.activeBlue
                                          .resolveFrom(context),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Disegna il tuo umore di oggi',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontStyle: FontStyle.italic,
                                      color: CupertinoColors.activeBlue
                                          .resolveFrom(context),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
