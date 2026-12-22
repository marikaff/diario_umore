# **🌿 Diario dell’Umore**

**Diario dell’Umore** è un’applicazione mobile sviluppata in Flutter e Dart come progetto di tesi triennale in Informatica.

L’applicazione nasce con l’obiettivo di aiutare gli utenti a prendere consapevolezza del proprio benessere emotivo attraverso la registrazione quotidiana delle emozioni, il monitoraggio dell’umore e la consultazione di statistiche personali.

Attraverso un’interfaccia semplice e intuitiva, permette di tenere traccia del proprio stato emotivo nel tempo, individuando eventuali cambiamenti e ricorrenze.

---

## **✨ Funzionalità principali**

### **📝 Diario delle emozioni**

- Registrazione quotidiana del proprio stato d’animo.
- Scelta tra 5 livelli di umore, rappresentati da emoji.
- Possibilità di aggiungere emozioni secondarie.
- Registrazione della qualità del sonno.
- Inserimento di note personali per descrivere la giornata.
- Messaggi motivazionali personalizzati in base all’umore selezionato.

### **📅 Calendario emotivo**

- Visualizzazione mensile delle registrazioni.
- Colorazione delle giornate in base all’umore prevalente.
- Consultazione delle emozioni associate a ciascuna giornata.
- Accesso rapido allo storico personale.

### **📊 Statistiche e monitoraggio**

- Grafico a linee per visualizzare l’andamento dell’umore nel tempo.
- Grafico a torta per rappresentare la distribuzione degli stati emotivi.
- Analisi dei dati registrati per individuare eventuali tendenze.
- Monitoraggio della continuità di compilazione attraverso un sistema di streak.

### **👤 Profilo e personalizzazione**

- Creazione del profilo al primo avvio.
- Inserimento e modifica dei dati personali.
- Personalizzazione del tema dell’applicazione.
- Supporto alla modalità chiara, scura e di sistema.
- Impostazione di promemoria giornalieri.
- Possibilità di eliminare i dati salvati.

### **📤 Condivisione dei report**

- Generazione di un riepilogo delle emozioni registrate negli ultimi 7 giorni.
- Condivisione del report attraverso il pannello nativo del dispositivo.

### **📚 Guida e risorse**

- Sezione informativa dedicata alla consapevolezza emotiva.
- Risorse e riferimenti per approfondire il tema del benessere psicologico.
- Collegamenti a servizi e piattaforme di supporto.

---

## **🛠️ Tecnologie utilizzate**

|**Tecnologia**|**Utilizzo**|
|---|---|
|Flutter|Framework per lo sviluppo dell’applicazione mobile|
|Dart|Linguaggio di programmazione|
|SQLite|Database locale per la persistenza dei dati|
|Sqflite|Integrazione di SQLite in Flutter|
|Provider|Gestione dello stato dell’applicazione|
|TableCalendar|Visualizzazione del calendario emotivo|
|FL Chart|Realizzazione di grafici e statistiche|
|Shared Preferences|Persistenza delle preferenze|
|Flutter Local Notifications|Gestione delle notifiche locali|
|Share Plus|Condivisione dei report|

---

## **🏗️ Architettura del progetto**

L’applicazione è organizzata in moduli distinti per separare la gestione dei dati, la logica applicativa e l’interfaccia utente.

```text
lib/
│
├── main.dart
│
├── data/
│   └── emotion_data.dart
│
├── database/
│   └── database_helper.dart
│
├── models/
│   ├── emotion_entry.dart
│   └── settings.dart
│
├── screens/
│   ├── welcome_screen.dart
│   ├── splash_screen.dart
│   ├── home_screen.dart
│   ├── guide_screen.dart
│   ├── calendar_screen.dart
│   ├── add_emotion_screen.dart
│   ├── statistics_screen.dart
│   ├── profile_screen.dart
│   └── share_report_screen.dart
│
├── theme/
│   └── app_theme.dart
│
└── utils/
    ├── mood_colors.dart
    └── settings_service.dart
```

### **Gestione dei dati**

L’applicazione utilizza un database SQLite locale per memorizzare:

- Profilo utente.
- Registrazioni delle emozioni.
- Impostazioni e preferenze.

L’accesso ai dati è centralizzato attraverso `DatabaseHelper`, che gestisce le operazioni di lettura, inserimento, aggiornamento ed eliminazione.

Non è previsto un backend remoto: i dati vengono conservati direttamente sul dispositivo dell’utente.

---

## **🚀 Installazione e avvio**

### **Prerequisiti**

Per eseguire il progetto sono necessari:

- Flutter SDK.
- Dart SDK (incluso in Flutter).
- Android Studio oppure Xcode per l’esecuzione su dispositivi mobili.
- Un emulatore oppure un dispositivo fisico.

### **1. Clonare il repository**

```bash
git clone https://github.com/marikaff/diario_umore.git
```

### **2. Accedere alla cartella del progetto**

```bash
cd diario_umore
```

### **3. Installare le dipendenze**

```bash
flutter pub get
```

### **4. Avviare l’applicazione**

```bash
flutter run
```

In alternativa, per eseguire il progetto su iOS, è possibile aprire il workspace:

```bash
open ios/Runner.xcworkspace
```

Da Xcode sarà possibile selezionare un simulatore o un dispositivo fisico e avviare l’applicazione.

---

## **🎯 Obiettivo del progetto**

Il progetto è stato realizzato nell’ambito della tesi triennale in Informatica con l’obiettivo di applicare le competenze acquisite durante il percorso universitario allo sviluppo di un’applicazione mobile completa.

In particolare, il lavoro ha permesso di approfondire:

- Sviluppo mobile multipiattaforma con Flutter e Dart.
- Progettazione e gestione di database relazionali.
- Persistenza dei dati attraverso SQLite.
- Gestione dello stato e aggiornamento dinamico dell’interfaccia.
- Visualizzazione e rappresentazione grafica dei dati.
- Progettazione dell’esperienza utente (UI/UX).
- Integrazione di funzionalità native del dispositivo.

Diario dell’Umore vuole essere uno strumento di supporto alla consapevolezza emotiva e al monitoraggio personale, senza sostituire in alcun modo il parere o il supporto di professionisti della salute mentale.

---

## **👩‍💻 Autrice**

**Marika Foti**

Progetto realizzato per la tesi di laurea triennale in Informatica.

Università della Calabria (UniCal).

---

_Made with Flutter & Dart 💙_
