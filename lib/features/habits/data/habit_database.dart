import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class HabitDatabase {
  HabitDatabase({DatabaseFactory? factory, this._customPath})
    : _factory = factory ?? databaseFactory;

  static const String _databaseName = 'habit_spark.db';
  static const int _databaseVersion = 1;

  static const String habitsTable = 'habits';
  static const String completionsTable = 'habit_completions';
  static const String userStatsTable = 'user_stats';

  final DatabaseFactory _factory;
  final String? _customPath;

  Database? _database;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null && existing.isOpen) {
      return existing;
    }

    final dbPath =
        _customPath ?? p.join(await _factory.getDatabasesPath(), _databaseName);

    _database = await _factory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: _databaseVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: _onCreate,
      ),
    );

    return _database!;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $habitsTable (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        two_minute_rule TEXT,
        habit_stack_anchor TEXT,
        scheduled_weekdays TEXT NOT NULL,
        color_key TEXT NOT NULL,
        icon_key TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        is_archived INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE $completionsTable (
        id TEXT PRIMARY KEY,
        habit_id TEXT NOT NULL,
        date_key TEXT NOT NULL,
        completion_type TEXT NOT NULL,
        tokens_awarded INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        UNIQUE(habit_id, date_key),
        FOREIGN KEY (habit_id) REFERENCES $habitsTable (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_habit_completions_date
      ON $completionsTable (date_key)
    ''');

    await db.execute('''
      CREATE TABLE $userStatsTable (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        token_balance INTEGER NOT NULL DEFAULT 0,
        updated_at INTEGER NOT NULL
      )
    ''');

    await db.insert(userStatsTable, {
      'id': 1,
      'token_balance': 0,
      'updated_at': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<void> close() async {
    final db = _database;
    if (db != null && db.isOpen) {
      await db.close();
    }
    _database = null;
  }
}
