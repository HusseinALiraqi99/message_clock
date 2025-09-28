import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static Database? _db;

  static Future<Database> initDB() async {
    if (_db != null) return _db!;
    String path = join(await getDatabasesPath(), "reminder.db");

    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE reminders(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            message TEXT,
            time TEXT
          )
        ''');
      },
    );
    return _db!;
  }

  static Future<int> insert(Map<String, dynamic> data) async {
    final db = await initDB();
    return await db.insert("reminders", data);
  }

  static Future<List<Map<String, dynamic>>> getAll() async {
    final db = await initDB();
    return await db.query("reminders");
  }
}
