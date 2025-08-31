import 'dart:async';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../models/event_item.dart';

class DbService {
  DbService._();
  static final DbService I = DbService._();

  Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, 'learnmate.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (d, v) async {
        await d.execute('''
        CREATE TABLE events(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          date_key TEXT NOT NULL,      -- 'yyyy-MM-dd'
          title TEXT NOT NULL,
          note TEXT NOT NULL,
          created_at INTEGER NOT NULL, -- epoch ms
          updated_at INTEGER NOT NULL  -- epoch ms
        );
        ''');
        await d.execute(
          'CREATE INDEX IF NOT EXISTS idx_events_date ON events(date_key);',
        );
      },
    );
  }

  // CRUD
  Future<int> insert(EventItem e) async {
    final database = await db;
    return database.insert(
      'events',
      e.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> update(EventItem e) async {
    final database = await db;
    return database.update(
      'events',
      e.toMap(),
      where: 'id = ?',
      whereArgs: [e.id],
    );
  }

  Future<int> delete(int id) async {
    final database = await db;
    return database.delete('events', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<EventItem>> byDateKey(String dateKey) async {
    final database = await db;
    final rows = await database.query(
      'events',
      where: 'date_key = ?',
      whereArgs: [dateKey],
      orderBy: 'updated_at DESC',
    );
    return rows.map((m) => EventItem.fromMap(m)).toList();
  }

  Future<List<EventItem>> inRange(String startKey, String endKey) async {
    final database = await db;
    final rows = await database.query(
      'events',
      where: 'date_key BETWEEN ? AND ?',
      whereArgs: [startKey, endKey],
      orderBy: 'date_key ASC, updated_at DESC',
    );
    return rows.map((m) => EventItem.fromMap(m)).toList();
  }
}
