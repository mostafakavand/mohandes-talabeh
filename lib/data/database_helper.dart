import 'dart:convert';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/extended_models.dart';
import '../models/models.dart';
import '../utils/jalali_utils.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const _dbName = 'chelle_habits.db';
  static const _dbVersion = 6;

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
            final_bite TEXT NOT NULL DEFAULT '',
            created_at TEXT NOT NULL,
            is_archived INTEGER NOT NULL DEFAULT 0,
            next_chelle_pending INTEGER NOT NULL DEFAULT 0,
            initial_failures INTEGER NOT NULL DEFAULT 0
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
            baseline_day INTEGER NOT NULL DEFAULT 1,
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
            note TEXT,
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

        await _createV2Tables(db);
        await _createV4Tables(db, seedDefaultReminder: true);
        await _createV6Tables(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createV2Tables(db);
        }
        if (oldVersion < 3) {
          try {
            await db.execute(
              'ALTER TABLE habits ADD COLUMN initial_failures INTEGER NOT NULL DEFAULT 0',
            );
          } catch (_) {}
          try {
            await db.execute(
              'ALTER TABLE chelle_cycles ADD COLUMN baseline_day INTEGER NOT NULL DEFAULT 1',
            );
          } catch (_) {}
        }
        if (oldVersion < 4) {
          await _createV4Tables(db, seedDefaultReminder: false);
          final existingSettingsRows = await db.query(
            'app_settings',
            where: 'key = ?',
            whereArgs: ['settings_json'],
          );
          var hour = 22;
          var minute = 0;
          var enabled = true;
          if (existingSettingsRows.isNotEmpty) {
            try {
              final decoded = jsonDecode(
                existingSettingsRows.first['value'] as String,
              ) as Map<String, dynamic>;
              final s = AppSettings.fromJson(decoded);
              hour = s.notificationHour;
              minute = s.notificationMinute;
              enabled = s.notificationEnabled;
            } catch (_) {}
          }
          final countRows = await db.rawQuery(
            'SELECT COUNT(*) AS cnt FROM custom_reminders',
          );
          final cnt = (countRows.first['cnt'] as int?) ?? 0;
          if (cnt == 0) {
            await db.insert('custom_reminders', {
              'title': 'یادآور شبانه مهندس طلبه',
              'body': 'قبل از پایان شب وضعیت عادت‌های امروزت رو ثبت کن 🌙',
              'hour': hour,
              'minute': minute,
              'enabled': enabled ? 1 : 0,
              'created_at': DateTime.now().toIso8601String(),
            });
          }
        }
        if (oldVersion < 5) {
          try {
            await db.execute('ALTER TABLE habit_logs ADD COLUMN note TEXT');
          } catch (_) {}
        }
        if (oldVersion < 6) {
          for (final stmt in [
            "ALTER TABLE habits ADD COLUMN final_bite TEXT NOT NULL DEFAULT ''",
            'ALTER TABLE cycle_analyses ADD COLUMN early_special INTEGER NOT NULL DEFAULT 0',
            'ALTER TABLE cycle_analyses ADD COLUMN early_emergency INTEGER NOT NULL DEFAULT 0',
            'ALTER TABLE cycle_analyses ADD COLUMN excessive_special INTEGER NOT NULL DEFAULT 0',
            'ALTER TABLE cycle_analyses ADD COLUMN excessive_emergency INTEGER NOT NULL DEFAULT 0',
          ]) {
            try {
              await db.execute(stmt);
            } catch (_) {}
          }
          await _createV6Tables(db);
        }
      },
    );
  }

  Future<void> _createV6Tables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS musharatah_entries (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        week_start_key TEXT NOT NULL,
        topic_title TEXT NOT NULL,
        small_bite TEXT NOT NULL DEFAULT '',
        day_index INTEGER NOT NULL,
        cond_fajr INTEGER NOT NULL DEFAULT 0,
        cond_zuhr INTEGER NOT NULL DEFAULT 0,
        cond_maghrib INTEGER NOT NULL DEFAULT 0,
        calc_zuhr_done INTEGER NOT NULL DEFAULT 0,
        calc_zuhr_note TEXT NOT NULL DEFAULT '',
        calc_maghrib_done INTEGER NOT NULL DEFAULT 0,
        calc_maghrib_note TEXT NOT NULL DEFAULT '',
        calc_sleep_done INTEGER NOT NULL DEFAULT 0,
        calc_sleep_note TEXT NOT NULL DEFAULT '',
        updated_at TEXT NOT NULL,
        UNIQUE (week_start_key, topic_title, day_index)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS mastery_tracks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        habit_id INTEGER,
        track_type TEXT NOT NULL,
        title TEXT NOT NULL,
        final_bite TEXT NOT NULL,
        special_bite TEXT NOT NULL DEFAULT '',
        emergency_bite TEXT NOT NULL DEFAULT 'ندارد',
        start_date TEXT NOT NULL,
        attempt_number INTEGER NOT NULL DEFAULT 1,
        status TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS mastery_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        track_id INTEGER NOT NULL,
        day_number INTEGER NOT NULL,
        date_key TEXT NOT NULL,
        bite_type TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        UNIQUE (track_id, day_number),
        FOREIGN KEY (track_id) REFERENCES mastery_tracks (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS finance_expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        amount_toman INTEGER NOT NULL DEFAULT 0,
        date_key TEXT NOT NULL,
        decision TEXT NOT NULL,
        note TEXT NOT NULL DEFAULT '',
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS quarterly_plans (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        quarter_title TEXT NOT NULL,
        date_key TEXT NOT NULL,
        god_json TEXT NOT NULL,
        business_json TEXT NOT NULL,
        recreation_json TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS yearly_plan_rows (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        calendar_type TEXT NOT NULL,
        year_label TEXT NOT NULL,
        title TEXT NOT NULL,
        months_json TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS yearly_reviews (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        year_label TEXT NOT NULL UNIQUE,
        god_victories TEXT NOT NULL DEFAULT '',
        god_defeats TEXT NOT NULL DEFAULT '',
        livelihood_victories TEXT NOT NULL DEFAULT '',
        livelihood_defeats TEXT NOT NULL DEFAULT '',
        halal_victories TEXT NOT NULL DEFAULT '',
        halal_defeats TEXT NOT NULL DEFAULT '',
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS daily_plan_tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date_key TEXT NOT NULL,
        slot TEXT NOT NULL,
        title TEXT NOT NULL,
        predicted_time TEXT NOT NULL DEFAULT '',
        actual_time TEXT NOT NULL DEFAULT '',
        status TEXT NOT NULL DEFAULT 'pending',
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS daily_plan_reflections (
        date_key TEXT PRIMARY KEY,
        done_analysis TEXT NOT NULL DEFAULT '',
        deleted_analysis TEXT NOT NULL DEFAULT '',
        later_analysis TEXT NOT NULL DEFAULT '',
        day_summary TEXT NOT NULL DEFAULT '',
        updated_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _createV4Tables(
    Database db, {
    required bool seedDefaultReminder,
  }) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS custom_reminders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        body TEXT NOT NULL,
        hour INTEGER NOT NULL,
        minute INTEGER NOT NULL,
        enabled INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL
      )
    ''');

    if (seedDefaultReminder) {
      await db.insert('custom_reminders', {
        'title': 'یادآور شبانه مهندس طلبه',
        'body': 'قبل از پایان شب وضعیت عادت‌های امروزت رو ثبت کن 🌙',
        'hour': 22,
        'minute': 0,
        'enabled': 1,
        'created_at': DateTime.now().toIso8601String(),
      });
    }
  }

  Future<void> _createV2Tables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS cycle_analyses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        habit_id INTEGER NOT NULL,
        cycle_id INTEGER NOT NULL,
        milestone_day INTEGER NOT NULL,
        strengths TEXT NOT NULL,
        weaknesses TEXT NOT NULL,
        early_special INTEGER NOT NULL DEFAULT 0,
        early_emergency INTEGER NOT NULL DEFAULT 0,
        excessive_special INTEGER NOT NULL DEFAULT 0,
        excessive_emergency INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        UNIQUE (cycle_id, milestone_day),
        FOREIGN KEY (habit_id) REFERENCES habits (id) ON DELETE CASCADE,
        FOREIGN KEY (cycle_id) REFERENCES chelle_cycles (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS motivation_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date_key TEXT NOT NULL,
        item_title TEXT NOT NULL,
        checked_at TEXT NOT NULL,
        UNIQUE (date_key, item_title)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS satan_tactics_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        habit_id INTEGER NOT NULL,
        tactic_name TEXT NOT NULL,
        solution_text TEXT NOT NULL,
        date_key TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (habit_id) REFERENCES habits (id) ON DELETE CASCADE
      )
    ''');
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

  /// ثبت سریع «لقمه کوچک» برای همه عادت‌های فعالِ ثبت‌نشده در تاریخ مشخص (مورد استفاده در اکشن نوتیفیکیشن)
  Future<int> markAllUnloggedDateAsSmall([String? targetDateKey]) async {
    final dKey = targetDateKey ?? JalaliUtils.todayKey();
    final cycles = await getCycles();
    final logs = await getLogs();
    final loggedCycleIds = logs
        .where((l) => l.dateKey == dKey)
        .map((l) => l.cycleId)
        .toSet();
    final nowIso = DateTime.now().toIso8601String();
    var count = 0;
    for (final c in cycles) {
      if (c.status != CycleStatus.active || c.id == null) continue;
      if (c.startDate.compareTo(dKey) > 0) continue;
      if (loggedCycleIds.contains(c.id)) continue;
      await upsertLog(HabitLog(
        habitId: c.habitId,
        cycleId: c.id!,
        dateKey: dKey,
        biteType: BiteType.small,
        updatedAt: nowIso,
      ));
      count++;
    }
    return count;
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

  // -------------------- Cycle Analyses (تحلیل روز ۱۰، ۲۰ و ۳۰) --------------------

  Future<List<CycleAnalysis>> getAnalyses() async {
    final db = await database;
    final rows = await db.query('cycle_analyses', orderBy: 'id ASC');
    return rows.map(CycleAnalysis.fromMap).toList();
  }

  Future<void> upsertAnalysis(CycleAnalysis analysis) async {
    final db = await database;
    await db.insert(
      'cycle_analyses',
      analysis.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // -------------------- Motivation Checklist (چک لیست انگیزه) --------------------

  Future<List<MotivationLog>> getMotivationLogs() async {
    final db = await database;
    final rows = await db.query(
      'motivation_logs',
      orderBy: 'date_key DESC, id DESC',
    );
    return rows.map(MotivationLog.fromMap).toList();
  }

  Future<void> toggleMotivationItem({
    required String dateKey,
    required String itemTitle,
    required bool checked,
  }) async {
    final db = await database;
    if (checked) {
      await db.insert(
        'motivation_logs',
        {
          'date_key': dateKey,
          'item_title': itemTitle,
          'checked_at': DateTime.now().toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } else {
      await db.delete(
        'motivation_logs',
        where: 'date_key = ? AND item_title = ?',
        whereArgs: [dateKey, itemTitle],
      );
    }
  }

  // -------------------- Satan Tactics (تاکتیک‌های شیطان) --------------------

  Future<List<SatanTacticEntry>> getSatanTactics() async {
    final db = await database;
    final rows = await db.query(
      'satan_tactics_logs',
      orderBy: 'id DESC',
    );
    return rows.map(SatanTacticEntry.fromMap).toList();
  }

  Future<int> insertSatanTactic(SatanTacticEntry entry) async {
    final db = await database;
    return db.insert('satan_tactics_logs', entry.toMap());
  }

  Future<void> updateSatanTactic(SatanTacticEntry entry) async {
    final db = await database;
    await db.update(
      'satan_tactics_logs',
      entry.toMap(),
      where: 'id = ?',
      whereArgs: [entry.id],
    );
  }

  Future<void> deleteSatanTactic(int id) async {
    final db = await database;
    await db.delete('satan_tactics_logs', where: 'id = ?', whereArgs: [id]);
  }

  // -------------------- Custom Reminders (یادآوری‌های دلخواه) --------------------

  Future<List<CustomReminder>> getReminders() async {
    final db = await database;
    final rows = await db.query(
      'custom_reminders',
      orderBy: 'hour ASC, minute ASC, id ASC',
    );
    return rows.map(CustomReminder.fromMap).toList();
  }

  Future<int> insertReminder(CustomReminder reminder) async {
    final db = await database;
    return db.insert('custom_reminders', reminder.toMap());
  }

  Future<void> updateReminder(CustomReminder reminder) async {
    final db = await database;
    await db.update(
      'custom_reminders',
      reminder.toMap(),
      where: 'id = ?',
      whereArgs: [reminder.id],
    );
  }

  Future<void> deleteReminder(int id) async {
    final db = await database;
    await db.delete('custom_reminders', where: 'id = ?', whereArgs: [id]);
  }

  // -------------------- Musharatah (مشارطه و محاسبه هفتگی) --------------------

  Future<List<MusharatahEntry>> getMusharatahEntries() async {
    final db = await database;
    final rows = await db.query(
      'musharatah_entries',
      orderBy: 'week_start_key DESC, topic_title ASC, day_index ASC',
    );
    return rows.map(MusharatahEntry.fromMap).toList();
  }

  Future<void> upsertMusharatahEntry(MusharatahEntry entry) async {
    final db = await database;
    await db.insert(
      'musharatah_entries',
      entry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteMusharatahTopicWeek(
    String weekStartKey,
    String topicTitle,
  ) async {
    final db = await database;
    await db.delete(
      'musharatah_entries',
      where: 'week_start_key = ? AND topic_title = ?',
      whereArgs: [weekStartKey, topicTitle],
    );
  }

  // -------------------- Mastery & Stabilization (ملکه‌سازی و تثبیت) --------------------

  Future<List<MasteryTrack>> getMasteryTracks() async {
    final db = await database;
    final rows = await db.query('mastery_tracks', orderBy: 'id DESC');
    return rows.map(MasteryTrack.fromMap).toList();
  }

  Future<int> insertMasteryTrack(MasteryTrack track) async {
    final db = await database;
    return db.insert('mastery_tracks', track.toMap());
  }

  Future<void> updateMasteryTrack(MasteryTrack track) async {
    final db = await database;
    await db.update(
      'mastery_tracks',
      track.toMap(),
      where: 'id = ?',
      whereArgs: [track.id],
    );
  }

  Future<void> deleteMasteryTrack(int id) async {
    final db = await database;
    await db.delete('mastery_tracks', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<MasteryDayLog>> getMasteryLogs() async {
    final db = await database;
    final rows = await db.query('mastery_logs', orderBy: 'day_number ASC');
    return rows.map(MasteryDayLog.fromMap).toList();
  }

  Future<void> upsertMasteryLog(MasteryDayLog log) async {
    final db = await database;
    await db.insert(
      'mastery_logs',
      log.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteMasteryLog(int trackId, int dayNumber) async {
    final db = await database;
    await db.delete(
      'mastery_logs',
      where: 'track_id = ? AND day_number = ?',
      whereArgs: [trackId, dayNumber],
    );
  }

  // -------------------- Finance (مدیریت مالی) --------------------

  Future<List<FinanceExpenseItem>> getFinanceExpenses() async {
    final db = await database;
    final rows = await db.query(
      'finance_expenses',
      orderBy: 'date_key DESC, id DESC',
    );
    return rows.map(FinanceExpenseItem.fromMap).toList();
  }

  Future<int> insertFinanceExpense(FinanceExpenseItem item) async {
    final db = await database;
    return db.insert('finance_expenses', item.toMap());
  }

  Future<void> updateFinanceExpense(FinanceExpenseItem item) async {
    final db = await database;
    await db.update(
      'finance_expenses',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<void> deleteFinanceExpense(int id) async {
    final db = await database;
    await db.delete('finance_expenses', where: 'id = ?', whereArgs: [id]);
  }

  // -------------------- Quarterly Goals (هدف‌نویسی و محاسبه ۳ماهه) --------------------

  Future<List<QuarterlyPlan>> getQuarterlyPlans() async {
    final db = await database;
    final rows = await db.query('quarterly_plans', orderBy: 'id DESC');
    return rows.map(QuarterlyPlan.fromMap).toList();
  }

  Future<int> insertQuarterlyPlan(QuarterlyPlan plan) async {
    final db = await database;
    return db.insert('quarterly_plans', plan.toMap());
  }

  Future<void> updateQuarterlyPlan(QuarterlyPlan plan) async {
    final db = await database;
    await db.update(
      'quarterly_plans',
      plan.toMap(),
      where: 'id = ?',
      whereArgs: [plan.id],
    );
  }

  Future<void> deleteQuarterlyPlan(int id) async {
    final db = await database;
    await db.delete('quarterly_plans', where: 'id = ?', whereArgs: [id]);
  }

  // -------------------- Yearly Planner & Review (سالیانه) --------------------

  Future<List<YearlyPlanRow>> getYearlyPlanRows() async {
    final db = await database;
    final rows = await db.query('yearly_plan_rows', orderBy: 'id ASC');
    return rows.map(YearlyPlanRow.fromMap).toList();
  }

  Future<int> insertYearlyPlanRow(YearlyPlanRow row) async {
    final db = await database;
    return db.insert('yearly_plan_rows', row.toMap());
  }

  Future<void> updateYearlyPlanRow(YearlyPlanRow row) async {
    final db = await database;
    await db.update(
      'yearly_plan_rows',
      row.toMap(),
      where: 'id = ?',
      whereArgs: [row.id],
    );
  }

  Future<void> deleteYearlyPlanRow(int id) async {
    final db = await database;
    await db.delete('yearly_plan_rows', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<YearlyReview>> getYearlyReviews() async {
    final db = await database;
    final rows = await db.query('yearly_reviews', orderBy: 'id DESC');
    return rows.map(YearlyReview.fromMap).toList();
  }

  Future<void> upsertYearlyReview(YearlyReview review) async {
    final db = await database;
    await db.insert(
      'yearly_reviews',
      review.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // -------------------- Daily Planner (برنامه‌ریزی روزانه) --------------------

  Future<List<DailyPlanTask>> getDailyPlanTasks() async {
    final db = await database;
    final rows = await db.query(
      'daily_plan_tasks',
      orderBy: 'date_key DESC, id ASC',
    );
    return rows.map(DailyPlanTask.fromMap).toList();
  }

  Future<int> insertDailyPlanTask(DailyPlanTask task) async {
    final db = await database;
    return db.insert('daily_plan_tasks', task.toMap());
  }

  Future<void> updateDailyPlanTask(DailyPlanTask task) async {
    final db = await database;
    await db.update(
      'daily_plan_tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<void> deleteDailyPlanTask(int id) async {
    final db = await database;
    await db.delete('daily_plan_tasks', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<DailyPlanReflection>> getDailyPlanReflections() async {
    final db = await database;
    final rows =
        await db.query('daily_plan_reflections', orderBy: 'date_key DESC');
    return rows.map(DailyPlanReflection.fromMap).toList();
  }

  Future<void> upsertDailyPlanReflection(DailyPlanReflection reflection) async {
    final db = await database;
    await db.insert(
      'daily_plan_reflections',
      reflection.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // -------------------- Backup & Restore (JSON) --------------------

  Future<String> exportBackupJson() async {
    final db = await database;
    final habits = await db.query('habits', orderBy: 'id ASC');
    final cycles = await db.query('chelle_cycles', orderBy: 'id ASC');
    final logs = await db.query('habit_logs', orderBy: 'id ASC');
    final analyses = await db.query('cycle_analyses', orderBy: 'id ASC');
    final motivationLogs = await db.query('motivation_logs', orderBy: 'id ASC');
    final satanTactics =
        await db.query('satan_tactics_logs', orderBy: 'id ASC');
    final reminders = await db.query('custom_reminders', orderBy: 'id ASC');
    final musharatah = await db.query('musharatah_entries', orderBy: 'id ASC');
    final masteryTracks = await db.query('mastery_tracks', orderBy: 'id ASC');
    final masteryLogs = await db.query('mastery_logs', orderBy: 'id ASC');
    final financeExpenses =
        await db.query('finance_expenses', orderBy: 'id ASC');
    final quarterlyPlans = await db.query('quarterly_plans', orderBy: 'id ASC');
    final yearlyPlanRows =
        await db.query('yearly_plan_rows', orderBy: 'id ASC');
    final yearlyReviews = await db.query('yearly_reviews', orderBy: 'id ASC');
    final dailyPlanTasks =
        await db.query('daily_plan_tasks', orderBy: 'id ASC');
    final dailyPlanReflections =
        await db.query('daily_plan_reflections', orderBy: 'date_key ASC');
    final settings = await getSettings();

    final payload = {
      'app': 'mohandes_talabeh',
      'backup_version': 5,
      'exported_at': DateTime.now().toIso8601String(),
      'settings': settings.toJson(),
      'habits': habits,
      'chelle_cycles': cycles,
      'habit_logs': logs,
      'cycle_analyses': analyses,
      'motivation_logs': motivationLogs,
      'satan_tactics_logs': satanTactics,
      'custom_reminders': reminders,
      'musharatah_entries': musharatah,
      'mastery_tracks': masteryTracks,
      'mastery_logs': masteryLogs,
      'finance_expenses': financeExpenses,
      'quarterly_plans': quarterlyPlans,
      'yearly_plan_rows': yearlyPlanRows,
      'yearly_reviews': yearlyReviews,
      'daily_plan_tasks': dailyPlanTasks,
      'daily_plan_reflections': dailyPlanReflections,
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
    final analyses =
        ((decoded['cycle_analyses'] as List?) ?? []).cast<Map<String, dynamic>>();
    final motivationLogs =
        ((decoded['motivation_logs'] as List?) ?? []).cast<Map<String, dynamic>>();
    final satanTactics =
        ((decoded['satan_tactics_logs'] as List?) ?? [])
            .cast<Map<String, dynamic>>();
    final reminders =
        ((decoded['custom_reminders'] as List?) ?? [])
            .cast<Map<String, dynamic>>();
    final musharatah =
        ((decoded['musharatah_entries'] as List?) ?? [])
            .cast<Map<String, dynamic>>();
    final masteryTracks =
        ((decoded['mastery_tracks'] as List?) ?? [])
            .cast<Map<String, dynamic>>();
    final masteryLogs =
        ((decoded['mastery_logs'] as List?) ?? [])
            .cast<Map<String, dynamic>>();
    final financeExpenses =
        ((decoded['finance_expenses'] as List?) ?? [])
            .cast<Map<String, dynamic>>();
    final quarterlyPlans =
        ((decoded['quarterly_plans'] as List?) ?? [])
            .cast<Map<String, dynamic>>();
    final yearlyPlanRows =
        ((decoded['yearly_plan_rows'] as List?) ?? [])
            .cast<Map<String, dynamic>>();
    final yearlyReviews =
        ((decoded['yearly_reviews'] as List?) ?? [])
            .cast<Map<String, dynamic>>();
    final dailyPlanTasks =
        ((decoded['daily_plan_tasks'] as List?) ?? [])
            .cast<Map<String, dynamic>>();
    final dailyPlanReflections =
        ((decoded['daily_plan_reflections'] as List?) ?? [])
            .cast<Map<String, dynamic>>();
    final settingsMap = decoded['settings'] as Map<String, dynamic>?;

    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('daily_plan_reflections');
      await txn.delete('daily_plan_tasks');
      await txn.delete('yearly_reviews');
      await txn.delete('yearly_plan_rows');
      await txn.delete('quarterly_plans');
      await txn.delete('finance_expenses');
      await txn.delete('mastery_logs');
      await txn.delete('mastery_tracks');
      await txn.delete('musharatah_entries');
      await txn.delete('custom_reminders');
      await txn.delete('satan_tactics_logs');
      await txn.delete('motivation_logs');
      await txn.delete('cycle_analyses');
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
          'final_bite': h['final_bite'] ?? '',
          'created_at': h['created_at'],
          'is_archived': h['is_archived'] ?? 0,
          'next_chelle_pending': h['next_chelle_pending'] ?? 0,
          'initial_failures': h['initial_failures'] ?? 0,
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
          'baseline_day': c['baseline_day'] ?? 1,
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
          'note': l['note'],
        });
      }

      for (final a in analyses) {
        await txn.insert('cycle_analyses', {
          'id': a['id'],
          'habit_id': a['habit_id'],
          'cycle_id': a['cycle_id'],
          'milestone_day': a['milestone_day'],
          'strengths': a['strengths'] ?? '',
          'weaknesses': a['weaknesses'] ?? '',
          'early_special': a['early_special'] ?? 0,
          'early_emergency': a['early_emergency'] ?? 0,
          'excessive_special': a['excessive_special'] ?? 0,
          'excessive_emergency': a['excessive_emergency'] ?? 0,
          'created_at': a['created_at'],
        });
      }

      for (final m in motivationLogs) {
        await txn.insert('motivation_logs', {
          'id': m['id'],
          'date_key': m['date_key'],
          'item_title': m['item_title'],
          'checked_at': m['checked_at'],
        });
      }

      for (final st in satanTactics) {
        await txn.insert('satan_tactics_logs', {
          'id': st['id'],
          'habit_id': st['habit_id'],
          'tactic_name': st['tactic_name'],
          'solution_text': st['solution_text'],
          'date_key': st['date_key'],
          'created_at': st['created_at'],
        });
      }

      if (reminders.isNotEmpty) {
        for (final r in reminders) {
          await txn.insert('custom_reminders', {
            'id': r['id'],
            'title': r['title'],
            'body': r['body'],
            'hour': r['hour'],
            'minute': r['minute'],
            'enabled': r['enabled'] ?? 1,
            'created_at': r['created_at'],
          });
        }
      } else {
        final s = settingsMap != null
            ? AppSettings.fromJson(settingsMap)
            : const AppSettings();
        await txn.insert('custom_reminders', {
          'title': 'یادآور شبانه مهندس طلبه',
          'body': 'قبل از پایان شب وضعیت عادت‌های امروزت رو ثبت کن 🌙',
          'hour': s.notificationHour,
          'minute': s.notificationMinute,
          'enabled': s.notificationEnabled ? 1 : 0,
          'created_at': DateTime.now().toIso8601String(),
        });
      }

      for (final r in musharatah) {
        await txn.insert('musharatah_entries', {
          'id': r['id'],
          'week_start_key': r['week_start_key'],
          'topic_title': r['topic_title'],
          'small_bite': r['small_bite'] ?? '',
          'day_index': r['day_index'],
          'cond_fajr': r['cond_fajr'] ?? 0,
          'cond_zuhr': r['cond_zuhr'] ?? 0,
          'cond_maghrib': r['cond_maghrib'] ?? 0,
          'calc_zuhr_done': r['calc_zuhr_done'] ?? 0,
          'calc_zuhr_note': r['calc_zuhr_note'] ?? '',
          'calc_maghrib_done': r['calc_maghrib_done'] ?? 0,
          'calc_maghrib_note': r['calc_maghrib_note'] ?? '',
          'calc_sleep_done': r['calc_sleep_done'] ?? 0,
          'calc_sleep_note': r['calc_sleep_note'] ?? '',
          'updated_at': r['updated_at'],
        });
      }

      for (final t in masteryTracks) {
        await txn.insert('mastery_tracks', {
          'id': t['id'],
          'habit_id': t['habit_id'],
          'track_type': t['track_type'],
          'title': t['title'],
          'final_bite': t['final_bite'],
          'special_bite': t['special_bite'] ?? '',
          'emergency_bite': t['emergency_bite'] ?? 'ندارد',
          'start_date': t['start_date'],
          'attempt_number': t['attempt_number'] ?? 1,
          'status': t['status'],
          'created_at': t['created_at'],
        });
      }

      for (final ml in masteryLogs) {
        await txn.insert('mastery_logs', {
          'id': ml['id'],
          'track_id': ml['track_id'],
          'day_number': ml['day_number'],
          'date_key': ml['date_key'],
          'bite_type': ml['bite_type'],
          'updated_at': ml['updated_at'],
        });
      }

      for (final f in financeExpenses) {
        await txn.insert('finance_expenses', {
          'id': f['id'],
          'title': f['title'],
          'amount_toman': f['amount_toman'] ?? 0,
          'date_key': f['date_key'],
          'decision': f['decision'],
          'note': f['note'] ?? '',
          'created_at': f['created_at'],
        });
      }

      for (final q in quarterlyPlans) {
        await txn.insert('quarterly_plans', {
          'id': q['id'],
          'quarter_title': q['quarter_title'],
          'date_key': q['date_key'],
          'god_json': q['god_json'] ?? '{}',
          'business_json': q['business_json'] ?? '{}',
          'recreation_json': q['recreation_json'] ?? '{}',
          'created_at': q['created_at'],
        });
      }

      for (final yr in yearlyPlanRows) {
        await txn.insert('yearly_plan_rows', {
          'id': yr['id'],
          'calendar_type': yr['calendar_type'],
          'year_label': yr['year_label'],
          'title': yr['title'],
          'months_json': yr['months_json'] ?? '{}',
          'created_at': yr['created_at'],
        });
      }

      for (final rv in yearlyReviews) {
        await txn.insert('yearly_reviews', {
          'id': rv['id'],
          'year_label': rv['year_label'],
          'god_victories': rv['god_victories'] ?? '',
          'god_defeats': rv['god_defeats'] ?? '',
          'livelihood_victories': rv['livelihood_victories'] ?? '',
          'livelihood_defeats': rv['livelihood_defeats'] ?? '',
          'halal_victories': rv['halal_victories'] ?? '',
          'halal_defeats': rv['halal_defeats'] ?? '',
          'updated_at': rv['updated_at'],
        });
      }

      for (final dt in dailyPlanTasks) {
        await txn.insert('daily_plan_tasks', {
          'id': dt['id'],
          'date_key': dt['date_key'],
          'slot': dt['slot'],
          'title': dt['title'],
          'predicted_time': dt['predicted_time'] ?? '',
          'actual_time': dt['actual_time'] ?? '',
          'status': dt['status'] ?? 'pending',
          'created_at': dt['created_at'],
        });
      }

      for (final dr in dailyPlanReflections) {
        await txn.insert('daily_plan_reflections', {
          'date_key': dr['date_key'],
          'done_analysis': dr['done_analysis'] ?? '',
          'deleted_analysis': dr['deleted_analysis'] ?? '',
          'later_analysis': dr['later_analysis'] ?? '',
          'day_summary': dr['day_summary'] ?? '',
          'updated_at': dr['updated_at'],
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
