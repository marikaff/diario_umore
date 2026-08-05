# Diario dell'Umore — Panoramica tecnica

## Cos'è l'app

**Diario dell'Umore** è un'app mobile (Flutter) che permette all'utente di registrare
ogni giorno il proprio stato d'animo, aggiungere emozioni secondarie, la qualità del
sonno e una nota testuale. I dati inseriti vengono salvati in un database locale e
successivamente mostrati sotto forma di calendario colorato e di statistiche/grafici
sull'andamento dell'umore nel tempo.

Non è un'app con backend/server: tutto (profilo utente, impostazioni, voci del diario)
è salvato **localmente sul dispositivo** tramite database SQLite.

## Flusso di esecuzione

1. **Avvio (`main.dart`)**
   Viene lanciata `DiarioUmoreApp`, una `CupertinoApp` (stile iOS) che sceglie il tema
   (chiaro/scuro/sistema) e imposta come schermata iniziale `WelcomeScreen`.

2. **Controllo profilo (`WelcomeScreen` → `SplashScreen`)**
   All'avvio l'app interroga il database (`DatabaseHelper.getProfilo()`) per capire se
   esiste già un profilo utente:
   - **Se esiste**: viene mostrata una breve `SplashScreen` con saluto personalizzato
     (es. "Buongiorno, Marco") e dopo ~1.5s si passa automaticamente alla `HomeScreen`.
   - **Se non esiste** (primo avvio): viene mostrato un piccolo form di onboarding
     (nome, data di nascita, sesso) che, al salvataggio, crea il profilo nel DB e apre
     la `HomeScreen`.

3. **Home a schede (`HomeScreen`)**
   È il cuore dell'app: una `CupertinoTabScaffold` con 5 tab in basso:
   - **Guida** → informazioni educative sul diario dell'umore
   - **Calendario** → vista mensile con i mood registrati
   - **Aggiungi (+)** → form per registrare l'emozione del giorno
   - **Statistiche** → grafici sull'andamento dell'umore
   - **Profilo** → dati utente, tema, promemoria, reset dati

4. **Registrazione di un'emozione (`AddEmotionScreen`)**
   L'utente sceglie un mood primario (5 livelli, con emoji), eventuali emozioni
   secondarie, qualità del sonno e una nota libera. Al salvataggio:
   - viene creato un oggetto `EmotionEntry` e scritto nella tabella `emotion_entries`
     del database (`DatabaseHelper.insertEmotion`);
   - viene calcolato lo "streak" (giorni consecutivi di compilazione);
   - viene mostrato un messaggio motivazionale diverso in base al mood scelto.
   - un `ValueNotifier` globale (`emotionsChangedNotifier`) avvisa Calendario e
     Statistiche che i dati sono cambiati, così si ricaricano automaticamente.

5. **Consultazione (`CalendarScreen` / `StatisticsScreen`)**
   - Il **Calendario** legge tutte le voci dal DB e colora ogni giorno in base al
     mood dominante di quella giornata; toccando un giorno si apre un pannello con il
     dettaglio delle emozioni registrate.
   - Le **Statistiche** calcolano un punteggio numerico per ogni mood (da 1 a 5) e lo
     usano per generare un grafico a linee dell'andamento nel tempo, oltre a un grafico
     a torta con la distribuzione dei mood.

6. **Profilo e impostazioni (`ProfileScreen`)**
   Permette di modificare nome/data di nascita/sesso, cambiare tema (chiaro/scuro/
   sistema), impostare promemoria giornalieri (notifiche locali) e cancellare tutti i
   dati salvati.

7. **Condivisione report (`ShareReportScreen`)**
   Genera un riepilogo testuale delle emozioni degli ultimi 7 giorni e lo condivide
   tramite il pannello di condivisione nativo del sistema operativo.

> Nota: nel progetto sono presenti anche `LoginScreen` e `RegisterScreen`, ma non utilizzate




## Architettura del codice (struttura cartelle `lib/`)

```
lib/
├── main.dart                    # entry point, tema, avvio app
├── main_tab_scaffold.dart       # scaffold a tab alternativo (non usato dal flusso principale)
├── data/
│   └── emotion_data.dart
├── database/
│   └── database_helper.dart     # accesso al DB SQLite (profilo, settings, emozioni)
├── models/
│   ├── emotion_entry.dart       # modello di una voce del diario
│   └── settings.dart            # modello delle impostazioni utente
├── screens/                     # tutte le schermate (vedi file separato)
├── theme/
│   └── app_theme.dart           # temi chiaro/scuro in stile Cupertino
└── utils/
    ├── mood_colors.dart         # colori associati a ciascun mood
    └── settings_service.dart    # wrapper per leggere/scrivere le impostazioni
```