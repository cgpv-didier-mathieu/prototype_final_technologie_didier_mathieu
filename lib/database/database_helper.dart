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

    return await openDatabase(chemin, version: 1, onCreate: _creerTables);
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
        position TEXT NOT NULL
      )
    ''');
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
}
