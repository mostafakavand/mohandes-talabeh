import 'dart:convert';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/models.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const _dbName = 'chelle_habits.db';
  static const _dbVersion = 1;

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbDir = await getDatabasesPath();
    final path = p.join(dbDir, _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE habits (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            category TEXT NOT NULL DEFAULT 'عمومی',
            small_bite TEXT NOT NULL,
            special_bite TEXT NOT NULL,
            emergency_bite TEXT NOT NULL,
            created_at TEXT NOT NULL,
            is_archived INTEGER NOT NULL DEFAULT 0,
            next_chelle_pending INTEGER NOT NULL DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE chelle_cycles (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            habit_id INTEGER NOT NULL,
            cycle_number INTEGER NOT NULL,
            attempt_number INTEGER NOT NULL,
            start_date TEXT NOT NULL,
            end_date TEXT,
            status TEXT NOT NULL,
            small_bite TEXT NOT NULL,
            special_bite TEXT NOT NULL,
            emergency_bite TEXT NOT NULL,
            created_at TEXT NOT NULL,
            FOREIGN KEY (habit_id) REFERENCES habits (id) ON DELETE CASCADE
          )
        ''');

        await db.execute('''
          CREATE TABLE habit_logs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            habit_id INTEGER NOT NULL,
            cycle_id INTEGER NOT NULL,
            date_key TEXT NOT NULL,
            bite_type TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            UNIQUE (cycle_id, date_key),
            FOREIGN KEY (habit_id) REFERENCES habits (id) ON DELETE CASCADE,
            FOREIGN KEY (cycle_id) REFERENCES chelle_cycles (id) ON DELETE CASCADE
          )
        ''');

        await db.execute('''
          CREATE TABLE app_settings (
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL
          )
        ''');

        await db.insert('app_settings', {
          'key': 'settings_json',
          'value': jsonEncode(const AppSettings().toJson()),
        });
      },
    );
  }

  // -------------------- Habits (جدول الف) --------------------

  Future<List<Habit>> getHabits() async {
    final db = await database;
    final rows = await db.query('habits', orderBy: 'id ASC');
    return rows.map(Habit.fromMap).toList();
  }

  Future<Set<int>> getPendingNextChelleHabitIds() async {
    final db = await database;
    final rows = await db.query(
      'habits',
      columns: ['id'],
      where: 'next_chelle_pending = 1',
    );
    return rows.map((e) => e['id'] as int).toSet();
  }

  Future<void> setHabitNextChellePending(int habitId, bool pending) async {
    final db = await database;
    await db.update(
      'habits',
      {'next_chelle_pending': pending ? 1 : 0},
      where: 'id = ?',
      whereArgs: [habitId],
    );
  }

  Future<int> insertHabit(Habit habit) async {
    final db = await database;
    return db.insert('habits', habit.toMap());
  }

  Future<void> updateHabit(Habit habit) async {
    final db = await database;
    await db.update(
      'habits',
      habit.toMap(),
      where: 'id = ?',
      whereArgs: [habit.id],
    );
  }

  Future<void> deleteHabit(int id) async {
    final db = await database;
    await db.delete('habits', where: 'id = ?', whereArgs: [id]);
  }

  // -------------------- Chelle Cycles --------------------

  Future<List<ChelleCycle>> getCycles() async {
    final db = await database;
    final rows = await db.query('chelle_cycles', orderBy: 'id ASC');
    return rows.map(ChelleCycle.fromMap).toList();
  }

  Future<int> insertCycle(ChelleCycle cycle) async {
    final db = await database;
    return db.insert('chelle_cycles', cycle.toMap());
  }

  Future<void> updateCycle(ChelleCycle cycle) async {
    final db = await database;
    await db.update(
      'chelle_cycles',
      cycle.toMap(),
      where: 'id = ?',
      whereArgs: [cycle.id],
    );
  }

  Future<void> deleteCycle(int cycleId) async {
    final db = await database;
    await db.delete('chelle_cycles', where: 'id = ?', whereArgs: [cycleId]);
  }

  // -------------------- Habit Logs --------------------

  Future<List<HabitLog>> getLogs() async {
    final db = await database;
    final rows = await db.query('habit_logs', orderBy: 'date_key ASC, id ASC');
    return rows.map(HabitLog.fromMap).toList();
  }

  Future<void> upsertLog(HabitLog log) async {
    final db = await database;
    await db.insert(
      'habit_logs',
      log.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteLog(int cycleId, String dateKey) async {
    final db = await database;
    await db.delete(
      'habit_logs',
      where: 'cycle_id = ? AND date_key = ?',
      whereArgs: [cycleId, dateKey],
    );
  }

  // -------------------- Settings --------------------

  Future<AppSettings> getSettings() async {
    final db = await database;
    final rows = await db.query(
      'app_settings',
      where: 'key = ?',
      whereArgs: ['settings_json'],
    );
    if (rows.isEmpty) return const AppSettings();
    try {
      final decoded = jsonDecode(rows.first['value'] as String) as Map<String, dynamic>;
      return AppSettings.fromJson(decoded);
    } catch (_) {
      return const AppSettings();
    }
  }

  Future<void> saveSettings(AppSettings settings) async {
    final db = await database;
    await db.insert(
      'app_settings',
      {
        'key': 'settings_json',
        'value': jsonEncode(settings.toJson()),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // -------------------- Backup & Restore (JSON) --------------------

  Future<String> exportBackupJson() async {
    final db = await database;
    final habits = await db.query('habits', orderBy: 'id ASC');
    final cycles = await db.query('chelle_cycles', orderBy: 'id ASC');
    final logs = await db.query('habit_logs', orderBy: 'id ASC');
    final settings = await getSettings();

    final payload = {
      'app': 'mohandes_talabeh',
      'backup_version': 1,
      'exported_at': DateTime.now().toIso8601String(),
      'settings': settings.toJson(),
      'habits': habits,
      'chelle_cycles': cycles,
      'habit_logs': logs,
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  Future<void> importBackupJson(String jsonString) async {
    final dynamic decoded = jsonDecode(jsonString);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('فرمت فایل پشتیبان معتبر نیست.');
    }
    final appId = decoded['app'];
    if ((appId != 'mohandes_talabeh' &&
            appId != 'manhaj_ahd' &&
            appId != 'chelle_habits') ||
        decoded['habits'] is! List ||
        decoded['chelle_cycles'] is! List ||
        decoded['habit_logs'] is! List) {
      throw const FormatException(
        'ساختار فایل پشتیبان متعلق به برنامه مهندس طلبه نیست.',
      );
    }

    final habits = (decoded['habits'] as List).cast<Map<String, dynamic>>();
    final cycles = (decoded['chelle_cycles'] as List).cast<Map<String, dynamic>>();
    final logs = (decoded['habit_logs'] as List).cast<Map<String, dynamic>>();
    final settingsMap = decoded['settings'] as Map<String, dynamic>?;

    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('habit_logs');
      await txn.delete('chelle_cycles');
      await txn.delete('habits');

      for (final h in habits) {
        await txn.insert('habits', {
          'id': h['id'],
          'title': h['title'],
          'category': h['category'] ?? 'عمومی',
          'small_bite': h['small_bite'],
          'special_bite': h['special_bite'],
          'emergency_bite': h['emergency_bite'],
          'created_at': h['created_at'],
          'is_archived': h['is_archived'] ?? 0,
          'next_chelle_pending': h['next_chelle_pending'] ?? 0,
        });
      }

      for (final c in cycles) {
        await txn.insert('chelle_cycles', {
          'id': c['id'],
          'habit_id': c['habit_id'],
          'cycle_number': c['cycle_number'],
          'attempt_number': c['attempt_number'],
          'start_date': c['start_date'],
          'end_date': c['end_date'],
          'status': c['status'],
          'small_bite': c['small_bite'],
          'special_bite': c['special_bite'],
          'emergency_bite': c['emergency_bite'],
          'created_at': c['created_at'],
        });
      }

      for (final l in logs) {
        await txn.insert('habit_logs', {
          'id': l['id'],
          'habit_id': l['habit_id'],
          'cycle_id': l['cycle_id'],
          'date_key': l['date_key'],
          'bite_type': l['bite_type'],
          'updated_at': l['updated_at'],
        });
      }

      if (settingsMap != null) {
        await txn.insert(
          'app_settings',
          {
            'key': 'settings_json',
            'value': jsonEncode(AppSettings.fromJson(settingsMap).toJson()),
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }
}
