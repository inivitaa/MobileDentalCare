
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDB('dentalcare.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    
  return await openDatabase(
    path,
    version: 3,
    onCreate: _createDB,
    onUpgrade: (db, oldVersion, newVersion) async {
      if (oldVersion < 2) {
        await db.execute(
          'ALTER TABLE reservations ADD COLUMN nomor_antrian TEXT',
        );
      }

      if (oldVersion < 3) {
        await db.execute(
          'ALTER TABLE reservations ADD COLUMN harga TEXT',
        );
      }
    },
  );

  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        noHp TEXT NOT NULL,
        password TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE reservations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        dokter TEXT NOT NULL,
        layanan TEXT NOT NULL,
        tanggal TEXT NOT NULL,
        jam TEXT NOT NULL,
        status TEXT NOT NULL,
        nomor_antrian TEXT,
        harga TEXT
      )
    ''');
  }
}
