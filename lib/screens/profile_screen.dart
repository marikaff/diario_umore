import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../database/database_helper.dart';
import '../utils/settings_service.dart';
import 'welcome_screen.dart';
import '../theme/app_theme.dart';
import 'share_report_screen.dart';

// notifiche
final FlutterLocalNotificationsPlugin _notifPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> initNotifications() async {
  const ios = DarwinInitializationSettings(
    requestAlertPermission: true,
    requestBadgePermission: true,
    requestSoundPermission: true,
  );
  await _notifPlugin.initialize(
    const InitializationSettings(iOS: ios, macOS: ios),
  );
}

// Orari fissati per 1/2/3/4 promemoria al giorno
const _scheduleHours = {
  1: [20],
  2: [10, 20],
  3: [9, 14, 20],
  4: [9, 12, 17, 21],
};

Future<void> scheduleReminders(int count) async {
  // Cancella tutti i promemoria esistenti
  for (int i = 0; i < 4; i++) {
    await _notifPlugin.cancel(i);
  }
  if (count == 0) return;

  final hours = _scheduleHours[count]!;
  for (int i = 0; i < hours.length; i++) {
    await _notifPlugin.periodicallyShowWithDuration(
      i,
      'Diario dell\'Umore 📔',
      'Come ti senti in questo momento?',
      const Duration(days: 1),
      NotificationDetails(
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
    );
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final SettingsService _service = SettingsService();

  // Profilo
  String _nome = '';
  DateTime _dataNascita = DateTime(2000, 1, 1);
  String _sesso = 'Maschio';

  // Impostazioni
  int _tema = 0;
  int _promemoria = 0; // 0 = disattivo, 1/2/3/4 = volte al giorno

  bool _isDark = false;
  bool _loading = true;
  bool _editingNome = false;
  final TextEditingController _nomeController = TextEditingController();
  final List<String> _opzioniSesso = ['Maschio', 'Femmina', 'Preferisco non dirlo'];

  @override
  void initState() {
    super.initState();
    initNotifications();
    _loadAll();
  }

  Future<void> _loadAll() async {
    final profilo = await DatabaseHelper.instance.getProfilo();
    final settings = await _service.load();

    setState(() {
      if (profilo != null) {
        _nome = profilo['nome'] ?? '';
        _dataNascita = DateTime.tryParse(profilo['data_nascita'] ?? '') ?? DateTime(2000);
        _sesso = profilo['sesso'] ?? 'Maschio';
        _nomeController.text = _nome;
      }
      _promemoria = settings.notifications; // 0,1,2,3,4
      _loading = false;
    });
  }

  // nome

  Future<void> _saveNome() async {
    final nuovoNome = _nomeController.text.trim();
    if (nuovoNome.isEmpty) return;
    await DatabaseHelper.instance.updateProfilo('nome', nuovoNome);
    setState(() {
      _nome = nuovoNome;
      _editingNome = false;
    });
  }

  //data di nascita

  void _showDatePicker() {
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
                border: Border(bottom: BorderSide(color: CupertinoColors.separator)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Data di nascita',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: const Text('Salva'),
                    onPressed: () async {
                      Navigator.pop(context);
                      await DatabaseHelper.instance.updateProfilo(
                          'data_nascita', _dataNascita.toIso8601String());
                    },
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
                onDateTimeChanged: (date) => setState(() => _dataNascita = date),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // sesso/genere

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
                border: Border(bottom: BorderSide(color: CupertinoColors.separator)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Sesso',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: const Text('Salva'),
                    onPressed: () async {
                      Navigator.pop(context);
                      await DatabaseHelper.instance.updateProfilo('sesso', _sesso);
                    },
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
                onSelectedItemChanged: (i) =>
                    setState(() => _sesso = _opzioniSesso[i]),
                children: _opzioniSesso
                    .map((s) => Center(child: Text(s, style: const TextStyle(fontSize: 17))))
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  //tema

  void _showTemaPicker() {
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
                border: Border(bottom: BorderSide(color: CupertinoColors.separator)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Tema',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: const Text('Conferma'),
                    onPressed: () async {
                      Navigator.pop(context);
                      themeNotifier.value = _tema;
                      await _service.setDarkMode(_tema == 2);
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              child: CupertinoPicker(
                backgroundColor: CupertinoColors.systemBackground.resolveFrom(context),
                itemExtent: 36,
                scrollController: FixedExtentScrollController(initialItem: _tema),
                onSelectedItemChanged: (i) => setState(() => _tema = i),
                children: const [
                  Center(child: Text('🌐  Sistema', style: TextStyle(fontSize: 17))),
                  Center(child: Text('☀️  Chiaro',  style: TextStyle(fontSize: 17))),
                  Center(child: Text('🌙  Scuro',   style: TextStyle(fontSize: 17))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  //promemoria
  void _showPromemoriaPickerSheet() {
    int tempVal = _promemoria;
    showCupertinoModalPopup(
      context: context,
      builder: (_) => Container(
        height: 320,
        color: CupertinoColors.systemBackground.resolveFrom(context),
        child: Column(
          children: [
            // barra superiore
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: CupertinoColors.separator)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Promemoria',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: const Text('Conferma'),
                    onPressed: () async {
                      Navigator.pop(context);
                      setState(() => _promemoria = tempVal);
                      await _service.setNotifications(tempVal);
                      await scheduleReminders(tempVal);
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              child: CupertinoPicker(
                backgroundColor: CupertinoColors.systemBackground.resolveFrom(context),
                itemExtent: 44,
                scrollController:
                    FixedExtentScrollController(initialItem: tempVal),
                onSelectedItemChanged: (i) => tempVal = i,
                children: const [
                  Center(child: Text('Disattivato',     style: TextStyle(fontSize: 17))),
                  Center(child: Text('1×  —  20:00',    style: TextStyle(fontSize: 17))),
                  Center(child: Text('2×  —  10:00 · 20:00',            style: TextStyle(fontSize: 17))),
                  Center(child: Text('3×  —  9:00 · 14:00 · 20:00',     style: TextStyle(fontSize: 17))),
                  Center(child: Text('4×  —  9:00 · 12:00 · 17:00 · 21:00', style: TextStyle(fontSize: 17))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  //cancella dati/cache

  void _confirmDeleteFirst() {
    showCupertinoDialog(
      context: context,
      builder: (_) => CupertinoAlertDialog(
        title: const Text('Cancella tutti i dati'),
        content: const Text(
            'Stai per eliminare tutte le emozioni, il profilo e le impostazioni. '
            'Questa operazione è irreversibile.'),
        actions: [
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () {
              Navigator.pop(context);
              _confirmDeleteSecond();
            },
            child: const Text('Continua'),
          ),
          CupertinoDialogAction(
            child: const Text('Annulla'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteSecond() {
    showCupertinoDialog(
      context: context,
      builder: (_) => CupertinoAlertDialog(
        title: const Text('Sei sicuro?'),
        content: const Text(
            'Ultima conferma: tutti i dati verranno eliminati definitivamente '
            'e l\'app tornerà allo stato iniziale.'),
        actions: [
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () async {
              Navigator.pop(context);
              await scheduleReminders(0);
              await DatabaseHelper.instance.clearAllData();
              if (!mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                CupertinoPageRoute(builder: (_) => const WelcomeScreen()),
                (_) => false,
              );
            },
            child: const Text('Elimina tutto'),
          ),
          CupertinoDialogAction(
            child: const Text('Annulla'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  //condividi

  void _confirmShare() {
    showCupertinoDialog(
      context: context,
      builder: (_) => CupertinoAlertDialog(
        title: const Text('Condividi dati'),
        content: const Text(
            'Vuoi condividere i dati delle emozioni delle ultime 7 giornate '
            'con qualcuno (ad esempio il tuo psicologo)?'),
        actions: [
          CupertinoDialogAction(
            child: const Text('Annulla'),
            onPressed: () => Navigator.pop(context),
          ),
          CupertinoDialogAction(
            child: const Text('Continua'),
            onPressed: () {
              Navigator.pop(context);
              Navigator.of(context).push(
                CupertinoPageRoute(builder: (_) => const ShareReportScreen()),
              );
            },
          ),
        ],
      ),
    );
  }

  // ==================== HELPERS UI ====================

  String _formatData(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  String get _temaLabel {
    switch (_tema) {
      case 1: return '☀️  Chiaro';
      case 2: return '🌙  Scuro';
      default: return '🌐  Sistema';
    }
  }

  String get _promemorialabel {
    switch (_promemoria) {
      case 1: return '1× al giorno';
      case 2: return '2× al giorno';
      case 3: return '3× al giorno';
      case 4: return '4× al giorno';
      default: return 'Disattivato';
    }
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: _isDark ? DarkColors.secondaryLabel : LightColors.secondaryLabel,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _buildCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: _isDark ? DarkColors.card : LightColors.card,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildRow({
    required String icon,
    required String label,
    required Widget trailing,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 14),
            Expanded(
              child: Text(label,
                  style: TextStyle(
                      fontSize: 16,
                      color: _isDark ? DarkColors.label : LightColors.label)),
            ),
            trailing,
          ],
        ),
      ),
    );
  }

  Widget _buildSeparator() =>
      const Divider(height: 1, indent: 52, color: CupertinoColors.separator);


  @override
  Widget build(BuildContext context) {
    _isDark = CupertinoTheme.of(context).brightness == Brightness.dark;
    final secondaryColor = _isDark ? DarkColors.secondaryLabel : LightColors.secondaryLabel;
    final labelColor = _isDark ? DarkColors.label : LightColors.label;

    if (_loading) {
      return CupertinoPageScaffold(
        navigationBar: const CupertinoNavigationBar(middle: Text('Profilo')),
        backgroundColor: _isDark ? DarkColors.background : LightColors.background,
        child: const Center(child: CupertinoActivityIndicator()),
      );
    }

    return CupertinoPageScaffold(
      backgroundColor: _isDark ? DarkColors.background : LightColors.background,
      navigationBar: const CupertinoNavigationBar(middle: Text('Profilo')),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [

            // ========== AVATAR + NOME ==========
            const SizedBox(height: 24),
            Center(
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: CupertinoColors.activeBlue.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Text('👤', style: TextStyle(fontSize: 38)),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                _nome.isNotEmpty ? _nome : 'Utente',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: labelColor,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Center(
              child: Text(
                _sesso,
                style: TextStyle(fontSize: 14, color: secondaryColor),
              ),
            ),

            // ========== DATI PERSONALI ==========
            _buildSectionLabel('Dati personali'),
            _buildCard([

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    const Text('✏️', style: TextStyle(fontSize: 20)),
                    const SizedBox(width: 14),
                    Text('Nome', style: TextStyle(fontSize: 16, color: labelColor)),
                    const Spacer(),
                    if (_editingNome) ...[
                      SizedBox(
                        width: 130,
                        child: CupertinoTextField(
                          controller: _nomeController,
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: CupertinoColors.systemGrey6,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          autofocus: true,
                          textCapitalization: TextCapitalization.words,
                          onSubmitted: (_) => _saveNome(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      CupertinoButton(
                        padding: EdgeInsets.zero,
                        onPressed: _saveNome,
                        child: const Text('Salva', style: TextStyle(fontSize: 14)),
                      ),
                    ] else ...[
                      Text(_nome,
                          style: TextStyle(fontSize: 15, color: secondaryColor)),
                      const SizedBox(width: 8),
                      CupertinoButton(
                        padding: EdgeInsets.zero,
                        onPressed: () => setState(() => _editingNome = true),
                        child: const Icon(CupertinoIcons.pencil,
                            size: 18, color: CupertinoColors.activeBlue),
                      ),
                    ],
                  ],
                ),
              ),

              _buildSeparator(),

              _buildRow(
                icon: '🎂',
                label: 'Data di nascita',
                trailing: Row(children: [
                  Text(_formatData(_dataNascita),
                      style: TextStyle(fontSize: 15, color: secondaryColor)),
                  const SizedBox(width: 4),
                  Icon(CupertinoIcons.chevron_right, size: 14, color: secondaryColor),
                ]),
                onTap: _showDatePicker,
              ),

              _buildSeparator(),

              _buildRow(
                icon: '🧬',
                label: 'Sesso',
                trailing: Row(children: [
                  Text(_sesso, style: TextStyle(fontSize: 15, color: secondaryColor)),
                  const SizedBox(width: 4),
                  Icon(CupertinoIcons.chevron_right, size: 14, color: secondaryColor),
                ]),
                onTap: _showSessoPicker,
              ),
            ]),

            //  IMPOSTAZIONI 
            _buildSectionLabel('Impostazioni'),
            _buildCard([

              _buildRow(
                icon: '🎨',
                label: 'Tema',
                trailing: Row(children: [
                  Text(_temaLabel, style: TextStyle(fontSize: 15, color: secondaryColor)),
                  const SizedBox(width: 4),
                  Icon(CupertinoIcons.chevron_right, size: 14, color: secondaryColor),
                ]),
                onTap: _showTemaPicker,
              ),

              _buildSeparator(),

              _buildRow(
                icon: '🔔',
                label: 'Promemoria',
                trailing: Row(children: [
                  Text(
                    _promemorialabel,
                    style: TextStyle(
                      fontSize: 15,
                      color: _promemoria > 0
                          ? CupertinoColors.activeBlue
                          : secondaryColor,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(CupertinoIcons.chevron_right, size: 14, color: secondaryColor),
                ]),
                onTap: _showPromemoriaPickerSheet,
              ),
            ]),

            _buildSectionLabel('Condividi'),
            _buildCard([
              _buildRow(
                icon: '📤',
                label: 'Condividi con lo psicologo',
                trailing: Icon(CupertinoIcons.chevron_right,
                    size: 14, color: secondaryColor),
                onTap: _confirmShare,
              ),
            ]),

            _buildSectionLabel('Zona pericolo'),
            _buildCard([
              _buildRow(
                icon: '🗑️',
                label: 'Cancella tutti i dati',
                trailing: const Icon(CupertinoIcons.chevron_right,
                    size: 14, color: CupertinoColors.systemRed),
                onTap: _confirmDeleteFirst,
              ),
            ]),

            const SizedBox(height: 8),
            Center(
              child: Text(
                'Diario dell\'Umore • v1.0',
                style: TextStyle(fontSize: 12, color: secondaryColor),
              ),
            ),
          ],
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
