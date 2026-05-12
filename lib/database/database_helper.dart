import 'package:agenda_nusantara/model/task.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('agenda_nusantara.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        due_date TEXT NOT NULL,
        category TEXT NOT NULL,
        is_done INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL
      )
    ''');

    // Insert default user
    await db.insert('users', {'username': 'user', 'password': 'user'});
  }

  // ── Tasks CRUD ────────────────────────────────────────────────────────────

  Future<int> insertTask(Task task) async {
    final db = await database;
    return await db.insert('tasks', task.toMap());
  }

  Future<List<Task>> getAllTasks() async {
    final db = await database;
    final result = await db.query('tasks', orderBy: 'due_date ASC');
    return result.map((e) => Task.fromMap(e)).toList();
  }

  Future<int> updateTaskDone(int id, bool isDone) async {
    final db = await database;
    return await db.update(
      'tasks',
      {'is_done': isDone ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<Map<String, int>> getTaskStats() async {
    final db = await database;
    final done = Sqflite.firstIntValue(await db
            .rawQuery('SELECT COUNT(*) FROM tasks WHERE is_done = 1')) ??
        0;
    final notDone = Sqflite.firstIntValue(await db
            .rawQuery('SELECT COUNT(*) FROM tasks WHERE is_done = 0')) ??
        0;
    return {'done': done, 'notDone': notDone};
  }

  /// Returns tasks completed grouped by date (last 7 days)
  Future<Map<String, int>> getTasksCompletedPerDay() async {
    final db = await database;
    final results = await db.rawQuery('''
      SELECT due_date, COUNT(*) as count
      FROM tasks
      WHERE is_done = 1
      GROUP BY due_date
      ORDER BY due_date DESC
      LIMIT 7
    ''');
    return {for (var r in results) r['due_date'] as String: r['count'] as int};
  }

  // ── Users ──────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>?> getUser() async {
    final db = await database;
    final result = await db.query('users', limit: 1);
    if (result.isEmpty) return null;
    return result.first;
  }

  Future<bool> validateLogin(String username, String password) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );
    return result.isNotEmpty;
  }

  Future<bool> changePassword(String currentPass, String newPass) async {
    final db = await database;
    final user = await getUser();
    if (user == null || user['password'] != currentPass) return false;
    await db.update(
      'users',
      {'password': newPass},
      where: 'id = ?',
      whereArgs: [user['id']],
    );
    return true;
  }

  Future close() async {
    final db = await database;
    db.close();
  }
}
