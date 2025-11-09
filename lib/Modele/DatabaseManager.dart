import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'Redacteur.dart';

class DatabaseManager {
  static Database? _database;

  
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  
  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'magazine.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }


  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE redacteurs(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        prenom TEXT NOT NULL,
        email TEXT NOT NULL
      )
    ''');
  }

  
  Future<List<Redacteur>> getAllRedacteurs() async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query('redacteurs');
    return List.generate(maps.length, (i) {
      return Redacteur.fromMap(maps[i]);
    });
  }

  
  Future<int> insertRedacteur(Redacteur redacteur) async {
    Database db = await database;
    return await db.insert('redacteurs', redacteur.toMap());
  }

 
  Future<int> updateRedacteur(Redacteur redacteur) async {
    Database db = await database;
    return await db.update(
      'redacteurs',
      redacteur.toMap(),
      where: 'id = ?',
      whereArgs: [redacteur.id],
    );
  }

 
  Future<int> deleteRedacteur(int id) async {
    Database db = await database;
    return await db.delete(
      'redacteurs',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
