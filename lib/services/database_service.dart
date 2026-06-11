import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user_model.dart';
import '../models/workout_model.dart';
import '../models/weight_entry_model.dart';

class DatabaseService {
  static Database? _db;

  //SINGLETON 
  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDatabase();
    return _db!;
  }

  Future<Database> _initDatabase() async {
    return await openDatabase(
      join(await getDatabasesPath(), 'fitlife.db'),
      version: 1,
      onCreate: _onCreate,
    );
  }

  // CRÉATION DES TABLES 
  Future<void> _onCreate(Database db, int version) async {
    // Table users
    await db.execute('''
      CREATE TABLE users (
        id       INTEGER PRIMARY KEY AUTOINCREMENT,
        name     TEXT    NOT NULL,
        email    TEXT    NOT NULL UNIQUE,
        password TEXT    NOT NULL,
        age      INTEGER,
        weight   REAL,
        height   REAL,
        goal     TEXT
      )
    ''');

    // Table workouts
    await db.execute('''
      CREATE TABLE workouts (
        id               INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id          INTEGER NOT NULL,
        title            TEXT    NOT NULL,
        type             TEXT    NOT NULL,
        duration_minutes INTEGER NOT NULL,
        calories_burned  INTEGER,
        date             TEXT    NOT NULL,
        notes            TEXT,
        FOREIGN KEY (user_id) REFERENCES users(id)
      )
    ''');

    // Table weight_entries
    await db.execute('''
      CREATE TABLE weight_entries (
        id      INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        weight  REAL    NOT NULL,
        date    TEXT    NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id)
      )
    ''');
  }



  // Créer un utilisateur (Register)
  Future<User> createUser(User user) async {
    try {
      final db = await database;
      final id = await db.insert('users', user.toJson());
      return user.copyWith(id: id);
    } catch (e) {
      throw Exception('Erreur création utilisateur : $e');
    }
  }

  // Récupérer un utilisateur par email + password (Login)
  Future<User?> getUserByEmailAndPassword(String email, String password) async {
    try {
      final db = await database;
      final rows = await db.query(
        'users',
        where: 'email = ? AND password = ?',
        whereArgs: [email, password],
        limit: 1,
      );
      if (rows.isEmpty) return null;
      return User.fromJson(rows.first);
    } catch (e) {
      throw Exception('Erreur login : $e');
    }
  }

  // Vérifier si un email existe déjà (Register)
  Future<bool> emailExists(String email) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  // Récupérer un utilisateur par id (Profil)
  Future<User?> getUserById(int id) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return User.fromJson(rows.first);
  }

  // Mettre à jour le profil
  Future<void> updateUser(User user) async {
    try {
      final db = await database;
      await db.update(
        'users',
        user.toJson(),
        where: 'id = ?',
        whereArgs: [user.id],
      );
    } catch (e) {
      throw Exception('Erreur mise à jour profil : $e');
    }
  }


  // Créer une séance
  Future<Workout> createWorkout(Workout workout) async {
    try {
      final db = await database;
      final id = await db.insert('workouts', workout.toJson());
      return workout.copyWith(id: id);
    } catch (e) {
      throw Exception('Erreur création séance : $e');
    }
  }

  // Lire toutes les séances d'un utilisateur
  Future<List<Workout>> getWorkoutsByUser(int userId) async {
    try {
      final db = await database;
      final rows = await db.query(
        'workouts',
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'date DESC',
      );
      return rows.map((row) => Workout.fromJson(row)).toList();
    } catch (e) {
      throw Exception('Erreur lecture séances : $e');
    }
  }

  // Mettre à jour une séance
  Future<void> updateWorkout(Workout workout) async {
    try {
      final db = await database;
      await db.update(
        'workouts',
        workout.toJson(),
        where: 'id = ?',
        whereArgs: [workout.id],
      );
    } catch (e) {
      throw Exception('Erreur mise à jour séance : $e');
    }
  }

  // Supprimer une séance
  Future<void> deleteWorkout(int id) async {
    try {
      final db = await database;
      await db.delete(
        'workouts',
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw Exception('Erreur suppression séance : $e');
    }
  }


  // Ajouter une entrée de poids
  Future<WeightEntry> createWeightEntry(WeightEntry entry) async {
    try {
      final db = await database;
      final id = await db.insert('weight_entries', entry.toJson());
      return WeightEntry(
        id:     id,
        userId: entry.userId,
        weight: entry.weight,
        date:   entry.date,
      );
    } catch (e) {
      throw Exception('Erreur ajout poids : $e');
    }
  }

  // Lire l'historique de poids d'un utilisateur
  Future<List<WeightEntry>> getWeightEntriesByUser(int userId) async {
    try {
      final db = await database;
      final rows = await db.query(
        'weight_entries',
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'date ASC',
      );
      return rows.map((row) => WeightEntry.fromJson(row)).toList();
    } catch (e) {
      throw Exception('Erreur lecture poids : $e');
    }
  }

  // Supprimer une entrée de poids
  Future<void> deleteWeightEntry(int id) async {
    try {
      final db = await database;
      await db.delete(
        'weight_entries',
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw Exception('Erreur suppression poids : $e');
    }
  }
}