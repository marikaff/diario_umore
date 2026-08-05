import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';


// SCRITTA CON AI, da riguardare


class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  void _openUrl(BuildContext context, String url) {
    showCupertinoModalPopup(
      context: context,
      builder: (_) => CupertinoActionSheet(
        title: const Text('Apri nel browser'),
        message: Text(url),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annulla'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground.resolveFrom(context),
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Guida'),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [

            // ── COS'È IL DIARIO ──
            const _SectionHeader(icon: '📖', title: "Cos'è il diario dell'umore"),
            _InfoCard(children: [
              const _InfoText(
                "Il diario dell'umore è uno strumento semplice per monitorare come ti senti ogni giorno. "
                "Registrare le proprie emozioni aiuta a riconoscere schemi ricorrenti, "
                "capire i propri trigger emotivi e migliorare il benessere psicologico nel tempo.",
              ),
            ]),

            // ── BENEFICI ──
            const _SectionHeader(icon: '✨', title: 'Benefici del monitoraggio emotivo'),
            _InfoCard(children: [
              const _BulletItem(text: 'Maggiore consapevolezza di sé e delle proprie reazioni'),
              const _Divider(),
              const _BulletItem(text: "Riduzione dello stress grazie all'elaborazione scritta"),
              const _Divider(),
              const _BulletItem(text: 'Riconoscimento precoce di periodi difficili'),
              const _Divider(),
              const _BulletItem(text: 'Supporto alla terapia psicologica e ai colloqui medici'),
              const _Divider(),
              const _BulletItem(text: "Miglioramento graduale dell'umore nel lungo periodo"),
            ]),

            // ── COME FUNZIONA ──
            const _SectionHeader(icon: '📱', title: "Come funziona l'app"),
            _InfoCard(children: [
              const _StepItem(
                number: '1',
                title: "Aggiungi un'emozione",
                desc: 'Tocca il tab "Aggiungi" e scegli come ti senti tra le 5 emozioni. '
                      'Puoi aggiungere una nota personale. Data e ora vengono salvate automaticamente.',
              ),
              const _Divider(),
              const _StepItem(
                number: '2',
                title: 'Calendario',
                desc: 'Ogni giorno viene colorato in base all\'umore prevalente. '
                      'Tocca una data per vedere la cronologia dettagliata della giornata.',
              ),
              const _Divider(),
              const _StepItem(
                number: '3',
                title: 'Statistiche',
                desc: 'Analizza l\'andamento degli ultimi 7 o 30 giorni, consulta '
                      'l\'indice di benessere e il grafico dell\'umore nel tempo.',
              ),
              const _Divider(),
              const _StepItem(
                number: '4',
                title: 'Promemoria',
                desc: 'Attiva il promemoria dal Profilo per ricevere una notifica '
                      'se dimentichi di registrare l\'umore.',
              ),
            ]),

            // ── LE 5 EMOZIONI ──
            const _SectionHeader(icon: '🎨', title: 'Le 5 emozioni'),
            _InfoCard(children: [
              const _EmotionRow(emoji: '😄', label: 'Felicissimo', score: '5', color: Color(0xFF6FCF97)),
              const _Divider(),
              const _EmotionRow(emoji: '🙂', label: 'Felice',      score: '4', color: Color(0xFF95D5B2)),
              const _Divider(),
              const _EmotionRow(emoji: '😐', label: 'Neutro',      score: '3', color: Color(0xFF7FDBFF)),
              const _Divider(),
              const _EmotionRow(emoji: '😔', label: 'Triste',      score: '2', color: Color(0xFFFFB74D)),
              const _Divider(),
              const _EmotionRow(emoji: '😢', label: 'Tristissimo', score: '1', color: Color(0xFFFF8A80)),
            ]),

            // ── ANSIA E PANICO ──
            const _SectionHeader(icon: '🧘', title: 'Gestire ansia e momenti difficili'),
            _InfoCard(children: [
              const _InfoText(
                'Tecniche basate su linee guida del Ministero della Salute '
                'e pratiche di psicologia cognitivo-comportamentale.',
              ),
              const _Divider(),
              const _TipItem(
                title: 'Respirazione diaframmatica',
                desc: 'Inspira per 4 secondi, trattieni per 2, espira per 6. '
                      'Ripeti per 5 minuti. Calma il sistema nervoso autonomo.',
              ),
              const _Divider(),
              const _TipItem(
                title: 'Tecnica 5-4-3-2-1',
                desc: 'Nomina 5 cose che vedi, 4 che puoi toccare, 3 che senti, '
                      '2 che puoi annusare, 1 che puoi assaporare. '
                      'Riporta l\'attenzione al presente durante un attacco di panico.',
              ),
              const _Divider(),
              const _TipItem(
                title: 'Movimento leggero',
                desc: 'Una passeggiata di 10 minuti riduce il cortisolo '
                      "e migliora l'umore grazie al rilascio di endorfine.",
              ),
              const _Divider(),
              const _TipItem(
                title: 'Scrivi i pensieri',
                desc: "Metti su carta i pensieri negativi ricorrenti. "
                      "Estrometterli dalla mente riduce la loro intensità emotiva.",
              ),
            ]),

            // ── SUPPORTO ──
            const _SectionHeader(icon: '🔗', title: 'Supporto psicologico'),
            _InfoCard(children: [
              _LinkItem(
                icon: '💬',
                title: 'Serenis',
                subtitle: 'Psicologi online certificati',
                url: 'serenis.it',
                onTap: () => _openUrl(context, 'https://www.serenis.it'),
              ),
              const _Divider(),
              _LinkItem(
                icon: '🧠',
                title: 'Unobravo',
                subtitle: 'Psicoterapia online accessibile',
                url: 'unobravo.com',
                onTap: () => _openUrl(context, 'https://www.unobravo.com'),
              ),
              const _Divider(),
              _LinkItem(
                icon: '🏥',
                title: 'Ministero della Salute',
                subtitle: 'Risorse ufficiali su salute mentale',
                url: 'salute.gov.it',
                onTap: () => _openUrl(context, 'https://www.salute.gov.it'),
              ),
            ]),

            // ── EMERGENZA ──
            const _SectionHeader(icon: '🆘', title: 'In caso di emergenza'),
            const _EmergencyCard(),

            const SizedBox(height: 12),
            Center(
              child: Text(
                'Le informazioni hanno scopo informativo\ne non sostituiscono il parere di un professionista.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  color: CupertinoColors.secondaryLabel.resolveFrom(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
// WIDGET INTERNI
// ─────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String icon;
  final String title;
  const _SectionHeader({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 15)),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              title.toUpperCase(),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: CupertinoColors.secondaryLabel.resolveFrom(context),
                letterSpacing: 0.7,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final List<Widget> children;
  const _InfoCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: CupertinoColors.secondarySystemGroupedBackground.resolveFrom(context),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(children: children),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();
  @override
  Widget build(BuildContext context) => Divider(
        height: 1,
        indent: 16,
        color: CupertinoColors.separator.resolveFrom(context),
      );
}

class _InfoText extends StatelessWidget {
  final String text;
  const _InfoText(this.text);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 15,
          color: CupertinoColors.label.resolveFrom(context),
          height: 1.5,
        ),
      ),
    );
  }
}

class _BulletItem extends StatelessWidget {
  final String text;
  const _BulletItem({required this.text});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('•  ',
              style: TextStyle(
                fontSize: 15,
                color: CupertinoColors.activeBlue.resolveFrom(context),
              )),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 15,
                color: CupertinoColors.label.resolveFrom(context),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepItem extends StatelessWidget {
  final String number;
  final String title;
  final String desc;
  const _StepItem({required this.number, required this.title, required this.desc});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: CupertinoColors.activeBlue.resolveFrom(context),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number,
                style: const TextStyle(
                  color: CupertinoColors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: CupertinoColors.label.resolveFrom(context),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  desc,
                  style: TextStyle(
                    fontSize: 13,
                    color: CupertinoColors.secondaryLabel.resolveFrom(context),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmotionRow extends StatelessWidget {
  final String emoji;
  final String label;
  final String score;
  final Color color;
  const _EmotionRow({
    required this.emoji,
    required this.label,
    required this.score,
    required this.color,
  });
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                color: CupertinoColors.label.resolveFrom(context),
              ),
            ),
          ),
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            'Punteggio: $score',
            style: TextStyle(
              fontSize: 13,
              color: CupertinoColors.secondaryLabel.resolveFrom(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _TipItem extends StatelessWidget {
  final String title;
  final String desc;
  const _TipItem({required this.title, required this.desc});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: CupertinoColors.label.resolveFrom(context),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            desc,
            style: TextStyle(
              fontSize: 13,
              color: CupertinoColors.secondaryLabel.resolveFrom(context),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _LinkItem extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;
  final String url;
  final VoidCallback onTap;
  const _LinkItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.url,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: CupertinoColors.activeBlue.resolveFrom(context),
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: CupertinoColors.secondaryLabel.resolveFrom(context),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              CupertinoIcons.chevron_right,
              size: 14,
              color: CupertinoColors.secondaryLabel.resolveFrom(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmergencyCard extends StatelessWidget {
  const _EmergencyCard();
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFF3B30).withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFF3B30).withOpacity(0.3)),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const Text('📞', style: TextStyle(fontSize: 28)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Telefono Amico',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFFF3B30),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '800 274 274 — Gratuito, disponibile 24h',
                  style: TextStyle(
                    fontSize: 13,
                    color: CupertinoColors.secondaryLabel.resolveFrom(context),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'In caso di crisi o emergenza psicologica',
                  style: TextStyle(
                    fontSize: 12,
                    color: CupertinoColors.secondaryLabel.resolveFrom(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
