import 'package:flutter/cupertino.dart';
import 'package:diario_umore/models/emotion_entry.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';


final ValueNotifier<int> emotionsChangedNotifier = ValueNotifier<int>(0);

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('app.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {

    // ================= PROFILO =================
    await db.execute('''
      CREATE TABLE profilo(
        id INTEGER PRIMARY KEY,
        nome TEXT NOT NULL,
        data_nascita TEXT NOT NULL,
        sesso TEXT NOT NULL
      )
    ''');

    // ================= SETTINGS =================
    await db.execute('''
      CREATE TABLE settings(
        id INTEGER PRIMARY KEY,
        darkMode INTEGER,
        password TEXT,
        biometrics INTEGER,
        notifications INTEGER
      )
    ''');

    // ================= EMOTIONS =================
    await db.execute('''
      CREATE TABLE emotion_entries(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        primaryMood TEXT NOT NULL,
        secondaryEmotions TEXT,
        sleepQuality TEXT,
        description TEXT
      )
    ''');

    // default settings
    await db.insert('settings', {
      'id': 1,
      'darkMode': 0,
      'password': null,
      'biometrics': 0,
      'notifications': 0
    });
  }

  // ================= PROFILO =================

  /// Restituisce il profilo salvato, o null se non esiste ancora.
  Future<Map<String, dynamic>?> getProfilo() async {
    final db = await database;
    final res = await db.query('profilo', where: 'id = 1');
    return res.isNotEmpty ? res.first : null;
  }

  /// Salva il profilo (insert al primo avvio).
  Future<void> saveProfilo({
    required String nome,
    required String dataNascita,
    required String sesso,
  }) async {
    final db = await database;
    await db.insert(
      'profilo',
      {'id': 1, 'nome': nome, 'data_nascita': dataNascita, 'sesso': sesso},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Aggiorna un singolo campo del profilo.
  Future<void> updateProfilo(String key, dynamic value) async {
    final db = await database;
    await db.update('profilo', {key: value}, where: 'id = 1');
  }

  // ================= SETTINGS =================

  Future<Map<String, dynamic>> getSettings() async {
    final db = await database;
    final res = await db.query('settings', where: 'id = 1');
    return res.isNotEmpty
        ? res.first
        : {'darkMode': 0, 'password': null, 'biometrics': 0, 'notifications': 0};
  }

  Future<void> updateSetting(String key, dynamic value) async {
    final db = await database;
    await db.update('settings', {key: value}, where: 'id = 1');
  }

  // ================= EMOTIONS =================

  Future<void> insertEmotion(EmotionEntry entry) async {
    final db = await database;
    await db.insert(
      'emotion_entries',
      entry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    emotionsChangedNotifier.value++; // avvisa calendario/statistiche di aggiornarsi
  }

  Future<List<EmotionEntry>> getAllEmotions() async {
    final db = await database;
    final result = await db.query('emotion_entries', orderBy: 'date DESC');
    return result.map((e) => EmotionEntry.fromMap(e)).toList();
  }

  // ================= RESET =================

  Future<void> clearAllData() async {
    final db = await database;
    await db.delete('emotion_entries');
    await db.delete('profilo');
    await db.update('settings', {
      'darkMode': 0,
      'password': null,
      'biometrics': 0,
      'notifications': 0
    }, where: 'id = 1');
    emotionsChangedNotifier.value++; // avvisa calendario/statistiche di aggiornarsi
  }
}