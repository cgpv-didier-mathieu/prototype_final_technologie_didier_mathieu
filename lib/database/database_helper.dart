import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/joueur.dart';

class DatabaseHelper {
  // Instance unique de la base de données
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  // Obtenir la base de données
  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('hockey_manager.db');

    return _database!;
  }

  // Créer le fichier de base de données
  Future<Database> _initDB(String fileName) async {
    final chemin = join(await getDatabasesPath(), fileName);

    return await openDatabase(
      chemin,
      version: 3,
      onCreate: _creerTables,
      onUpgrade: _mettreAJourBase,
    );
  }

  // Créer la table des joueurs
  Future<void> _creerTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE joueurs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        prenom TEXT NOT NULL,
        numero INTEGER NOT NULL,
        age INTEGER NOT NULL,
        position TEXT NOT NULL,
        matchsJoues INTEGER NOT NULL DEFAULT 0,
        buts INTEGER NOT NULL DEFAULT 0,
        passes INTEGER NOT NULL DEFAULT 0,
        victoires INTEGER NOT NULL DEFAULT 0,
        defaites INTEGER NOT NULL DEFAULT 0,
        butsAccordes INTEGER NOT NULL DEFAULT 0,
        arrets INTEGER NOT NULL DEFAULT 0,
        tirsRecus INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  // Ajouter les nouvelles colonnes aux bases existantes
  Future<void> _mettreAJourBase(
    Database db,
    int ancienneVersion,
    int nouvelleVersion,
  ) async {
    if (ancienneVersion < 2) {
      await db.execute(
        'ALTER TABLE joueurs ADD COLUMN matchsJoues INTEGER NOT NULL DEFAULT 0',
      );

      await db.execute(
        'ALTER TABLE joueurs ADD COLUMN buts INTEGER NOT NULL DEFAULT 0',
      );

      await db.execute(
        'ALTER TABLE joueurs ADD COLUMN passes INTEGER NOT NULL DEFAULT 0',
      );
    }
    if (ancienneVersion < 3) {
      await db.execute(
        'ALTER TABLE joueurs ADD COLUMN victoires INTEGER NOT NULL DEFAULT 0',
      );
      await db.execute(
        'ALTER TABLE joueurs ADD COLUMN defaites INTEGER NOT NULL DEFAULT 0',
      );
      await db.execute(
        'ALTER TABLE joueurs ADD COLUMN butsAccordes INTEGER NOT NULL DEFAULT 0',
      );
      await db.execute(
        'ALTER TABLE joueurs ADD COLUMN arrets INTEGER NOT NULL DEFAULT 0',
      );
      await db.execute(
        'ALTER TABLE joueurs ADD COLUMN tirsRecus INTEGER NOT NULL DEFAULT 0',
      );
    }
  }

  // Ajouter un joueur
  Future<int> ajouterJoueur(Joueur joueur) async {
    final db = await instance.database;

    return await db.insert('joueurs', joueur.toMap());
  }

  // Récupérer tous les joueurs
  Future<List<Joueur>> obtenirJoueurs() async {
    final db = await instance.database;

    final resultats = await db.query('joueurs');

    return resultats.map((map) => Joueur.fromMap(map)).toList();
  }

  // Modifier un joueur
  Future<int> modifierJoueur(Joueur joueur) async {
    final db = await instance.database;

    return await db.update(
      'joueurs',
      joueur.toMap(),
      where: 'id = ?',
      whereArgs: [joueur.id],
    );
  }

  // Supprimer un joueur
  Future<int> supprimerJoueur(int id) async {
    final db = await instance.database;

    return await db.delete('joueurs', where: 'id = ?', whereArgs: [id]);
  }
}
