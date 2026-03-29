import 'package:flutter/cupertino.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/models.dart'; // contient Dossier, Note, Media

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('smart_notes.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2, // ⚠️ incrémente la version si tu modifies le schéma
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  /// Création des tables
  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS dossiers(
        idDossier TEXT PRIMARY KEY,
        nomDossier TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS notes(
        idNote TEXT PRIMARY KEY,
        titre TEXT NOT NULL,
        contenu TEXT,
        dateCreation TEXT,
        dateModification TEXT,
        statutSynchro INTEGER DEFAULT 0,
        idCompte TEXT NOT NULL,
        idDossier TEXT,
        nomDossier TEXT,
        FOREIGN KEY (idDossier) REFERENCES dossiers(idDossier)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS media(
        idMedia TEXT PRIMARY KEY,
        nomFichier TEXT NOT NULL,
        typeFichier TEXT NOT NULL,
        cheminAcces TEXT NOT NULL,
        taille INTEGER NOT NULL,
        idNote TEXT NOT NULL,
        FOREIGN KEY (idNote) REFERENCES notes(idNote)
      )
    ''');
  }

  /// Mise à jour du schéma
  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < newVersion) {
      // Supprimer et recréer les tables si nécessaire
      await db.execute('DROP TABLE IF EXISTS dossiers');
      await db.execute('DROP TABLE IF EXISTS notes');
      await db.execute('DROP TABLE IF EXISTS media');
      await _createDB(db, newVersion);
    }
  }

  // ---------------- DOSSIERS ----------------
  Future<void> insertDossier(Dossier dossier) async {
    final db = await instance.database;
    await db.insert(
      'dossiers',
      dossier.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Dossier>> getDossiers() async {
    final db = await instance.database;
    final result = await db.query('dossiers');
    return result.map((map) => Dossier.fromMap(map)).toList();
  }

  // ---------------- NOTES ----------------
  Future<void> insertNote(Note note) async {
    final db = await instance.database;
    await db.insert(
      'notes',
      note.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateNote(Note note) async {
    final db = await instance.database;
    return await db.update(
      'notes',
      note.toMap(),
      where: 'idNote = ?',
      whereArgs: [note.idNote],
    );
  }

  Future<int> deleteNote(String idNote) async {
    final db = await instance.database;
    return await db.delete(
      'notes',
      where: 'idNote = ?',
      whereArgs: [idNote],
    );
  }

  Future<List<Note>> getNotes() async {
    final db = await instance.database;
    final result = await db.rawQuery('''
      SELECT notes.*, dossiers.nomDossier
      FROM notes
      LEFT JOIN dossiers
      ON notes.idDossier = dossiers.idDossier
      ORDER BY dateCreation DESC
    ''');
    return result.map((map) => Note.fromMap(map)).toList();
  }

  Future<List<Note>> getNotesNonSynchro() async {
    final db = await instance.database;
    final result = await db.query(
      'notes',
      where: 'statutSynchro = ?',
      whereArgs: [0],
    );
    return result.map((map) => Note.fromMap(map)).toList();
  }

  Future<List<Note>> getNotesByUser(String idCompte) async {
    final db = await instance.database;
    final result = await db.rawQuery('''
      SELECT notes.*, dossiers.nomDossier
      FROM notes
      LEFT JOIN dossiers
      ON notes.idDossier = dossiers.idDossier
      WHERE notes.idCompte = ?
      ORDER BY dateCreation DESC
    ''', [idCompte]);

    return result.map((map) => Note.fromMap(map)).toList();
  }

  // ---------------- MEDIA ----------------
  Future<void> insertMedia(Media media) async {
    final db = await instance.database;
    await db.insert(
      'media',
      media.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> deleteMedia(String idMedia) async {
    final db = await instance.database;
    return await db.delete(
      'media',
      where: 'idMedia = ?',
      whereArgs: [idMedia],
    );
  }

  Future<List<Media>> getMediaByNote(String idNote) async {
    final db = await instance.database;
    final result = await db.query(
      'media',
      where: 'idNote = ?',
      whereArgs: [idNote],
    );
    return result.map((map) => Media.fromMap(map)).toList();
  }

  // ---------------- RESET ----------------
  Future<void> deleteAllNotes() async {
    final db = await instance.database;
    await db.delete('notes');
    await db.delete('media');
    await db.delete('dossiers');
    debugPrint("Toutes les notes, médias et dossiers ont été supprimés.");
  }

  /// Réinitialisation complète de la base
  Future<void> resetDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'smart_notes.db');
    await deleteDatabase(path);
    _database = null; // force réinitialisation
    debugPrint("Base de données réinitialisée.");
  }
}