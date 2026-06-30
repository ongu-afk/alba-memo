import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/alba.dart';
import '../models/record.dart';
import '../models/sticker_model.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  Database? _db;

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final String path = p.join(await getDatabasesPath(), 'alba_memo.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE albas (
        id          TEXT PRIMARY KEY,
        name        TEXT NOT NULL,
        cover_photo TEXT,
        start_date  TEXT NOT NULL,
        theme_color INTEGER NOT NULL,
        created_at  TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE records (
        id          TEXT PRIMARY KEY,
        alba_id     TEXT NOT NULL,
        photo       TEXT,
        title       TEXT NOT NULL,
        category    TEXT NOT NULL,
        memo        TEXT,
        created_at  TEXT NOT NULL,
        FOREIGN KEY (alba_id) REFERENCES albas(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE stickers (
        id        TEXT PRIMARY KEY,
        screen_id TEXT NOT NULL,
        type      TEXT NOT NULL,
        x         REAL NOT NULL,
        y         REAL NOT NULL,
        scale     REAL NOT NULL DEFAULT 1.0,
        rotation  REAL NOT NULL DEFAULT 0.0
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_records_alba_id ON records (alba_id)',
    );
    await db.execute(
      'CREATE INDEX idx_stickers_screen_id ON stickers (screen_id)',
    );
  }

  // ─────────────────────────────────────────
  // Alba CRUD
  // ─────────────────────────────────────────

  Future<List<Alba>> getAlbas() async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT a.*, COUNT(r.id) AS record_count
      FROM albas a
      LEFT JOIN records r ON r.alba_id = a.id
      GROUP BY a.id
      ORDER BY a.created_at DESC
    ''');
    return rows.map((row) {
      final count = (row['record_count'] as int?) ?? 0;
      return Alba.fromMap(row, recordCount: count);
    }).toList();
  }

  Future<Alba?> getAlba(String id) async {
    final db = await database;
    final rows = await db.query('albas', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return Alba.fromMap(rows.first);
  }

  Future<void> insertAlba(Alba alba) async {
    final db = await database;
    await db.insert(
      'albas',
      alba.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateAlba(Alba alba) async {
    final db = await database;
    await db.update(
      'albas',
      alba.toMap(),
      where: 'id = ?',
      whereArgs: [alba.id],
    );
  }

  Future<void> deleteAlba(String id) async {
    final db = await database;
    await db.delete('records', where: 'alba_id = ?', whereArgs: [id]);
    await db.delete('stickers', where: 'screen_id = ?', whereArgs: [id]);
    await db.delete('albas', where: 'id = ?', whereArgs: [id]);
  }

  // ─────────────────────────────────────────
  // Record CRUD
  // ─────────────────────────────────────────

  Future<List<Record>> getRecords(
    String albaId, {
    String? category,
    String? query,
  }) async {
    final db = await database;
    final conditions = <String>['alba_id = ?'];
    final args = <dynamic>[albaId];

    if (category != null && category != '전체') {
      conditions.add('category = ?');
      args.add(category);
    }
    if (query != null && query.isNotEmpty) {
      conditions.add('(title LIKE ? OR memo LIKE ?)');
      args.add('%$query%');
      args.add('%$query%');
    }

    final rows = await db.query(
      'records',
      where: conditions.join(' AND '),
      whereArgs: args,
      orderBy: 'created_at DESC',
    );
    return rows.map(Record.fromMap).toList();
  }

  Future<void> insertRecord(Record record) async {
    final db = await database;
    await db.insert(
      'records',
      record.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateRecord(Record record) async {
    final db = await database;
    await db.update(
      'records',
      record.toMap(),
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  Future<void> deleteRecord(String id) async {
    final db = await database;
    await db.delete('records', where: 'id = ?', whereArgs: [id]);
  }

  // ─────────────────────────────────────────
  // Sticker CRUD
  // ─────────────────────────────────────────

  Future<List<StickerModel>> getStickers(String screenId) async {
    final db = await database;
    final rows = await db.query(
      'stickers',
      where: "screen_id = ? AND type NOT LIKE 'brick%'",
      whereArgs: [screenId],
    );
    return rows.map(StickerModel.fromMap).toList();
  }

  Future<void> upsertSticker(StickerModel sticker) async {
    final db = await database;
    await db.insert(
      'stickers',
      sticker.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteSticker(String id) async {
    final db = await database;
    await db.delete('stickers', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteStickersForScreen(String screenId) async {
    final db = await database;
    await db.delete(
      'stickers',
      where: 'screen_id = ?',
      whereArgs: [screenId],
    );
  }
}
