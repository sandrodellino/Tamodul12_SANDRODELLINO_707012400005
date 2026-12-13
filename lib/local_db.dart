import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'models.dart';

class LocalDb {
  LocalDb._();
  static final LocalDb instance = LocalDb._();
  Database? _db;

  Future<Database> get _database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'posyandu.db');
    return openDatabase(path, version: 1, onCreate: (db, _) {
      return db.execute('''
        CREATE TABLE catatan(
          id TEXT PRIMARY KEY,
          user_id TEXT NOT NULL,
          judul TEXT NOT NULL,
          isi TEXT NOT NULL,
          created_at TEXT NOT NULL,
          synced INTEGER NOT NULL DEFAULT 0,
          deleted INTEGER NOT NULL DEFAULT 0
        )''');
    });
  }

  Future<List<Catatan>> list(String userId) async {
    final db = await _database;
    final rows = await db.query('catatan',
        where: 'user_id = ? AND deleted = 0',
        whereArgs: [userId],
        orderBy: 'created_at DESC');
    return rows.map(Catatan.fromMap).toList();
  }

  Future<void> upsert(Catatan c) async {
    final db = await _database;
    await db.insert('catatan', c.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> insertIgnore(Catatan c) async {
    final db = await _database;
    await db.insert('catatan', c.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<void> setDeleted(String id, bool deleted) async {
    final db = await _database;
    await db.update('catatan', {'deleted': deleted ? 1 : 0, 'synced': 0},
        where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Catatan>> pending(String userId) async {
    final db = await _database;
    final rows = await db.query('catatan',
        where: 'user_id = ? AND synced = 0', whereArgs: [userId]);
    return rows.map(Catatan.fromMap).toList();
  }

  Future<void> markSynced(String id) async {
    final db = await _database;
    await db.update('catatan', {'synced': 1}, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> purge(String id) async {
    final db = await _database;
    await db.delete('catatan', where: 'id = ?', whereArgs: [id]);
  }
}
