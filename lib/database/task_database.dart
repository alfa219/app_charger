import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class TaskDatabase {
  static final TaskDatabase instance = TaskDatabase._internal();
  static Database? _database;

  TaskDatabase._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'ev_booking.db');

    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE bookings (
        id          TEXT PRIMARY KEY,
        station_id  TEXT NOT NULL,
        station_name TEXT NOT NULL,
        user_id     TEXT NOT NULL,
        user_name   TEXT NOT NULL,
        start_time  INTEGER NOT NULL,
        end_time    INTEGER NOT NULL,
        connector_type TEXT NOT NULL,
        status      TEXT NOT NULL DEFAULT 'active'
      )
    ''');
  }

  // Migration dasar: onUpgrade dipanggil saat versi DB naik
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Contoh migration v1 -> v2: tambah kolom notes
      await db.execute(
        'ALTER TABLE bookings ADD COLUMN notes TEXT',
      );
    }
  }

  Future<void> close() async {
    final db = await database;
    db.close();
  }
}
