import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class HabitDatabase {
  HabitDatabase({DatabaseFactory? factory, this._customPath})
    : _factory = factory ?? databaseFactory;

  static const String _databaseName = 'habit_spark.db';
  static const int _databaseVersion = 4;

  static const String habitsTable = 'habits';
  static const String completionsTable = 'habit_completions';
  static const String userStatsTable = 'user_stats';
  static const String avatarUnlockedTable = 'avatar_unlocked_items';
  static const String avatarEquipmentTable = 'avatar_equipment';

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
        onUpgrade: _onUpgrade,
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
        is_archived INTEGER NOT NULL DEFAULT 0,
        reminder_enabled INTEGER NOT NULL DEFAULT 0,
        reminder_hour INTEGER,
        reminder_minute INTEGER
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
        upgraded_from_two_minute INTEGER NOT NULL DEFAULT 0,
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
        last_comeback_bonus_date TEXT,
        updated_at INTEGER NOT NULL
      )
    ''');

    await db.insert(userStatsTable, {
      'id': 1,
      'token_balance': 0,
      'last_comeback_bonus_date': null,
      'updated_at': DateTime.now().millisecondsSinceEpoch,
    });

    await _createAvatarTables(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        ALTER TABLE $completionsTable
        ADD COLUMN upgraded_from_two_minute INTEGER NOT NULL DEFAULT 0
      ''');
      await db.execute('''
        ALTER TABLE $userStatsTable
        ADD COLUMN last_comeback_bonus_date TEXT
      ''');
    }
    if (oldVersion < 3) {
      await _createAvatarTables(db);
    }
    if (oldVersion < 4) {
      await db.execute('''
        ALTER TABLE $habitsTable
        ADD COLUMN reminder_enabled INTEGER NOT NULL DEFAULT 0
      ''');
      await db.execute('''
        ALTER TABLE $habitsTable
        ADD COLUMN reminder_hour INTEGER
      ''');
      await db.execute('''
        ALTER TABLE $habitsTable
        ADD COLUMN reminder_minute INTEGER
      ''');
    }
  }

  Future<void> _createAvatarTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $avatarUnlockedTable (
        item_id TEXT PRIMARY KEY,
        unlocked_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS $avatarEquipmentTable (
        slot TEXT PRIMARY KEY,
        item_id TEXT,
        updated_at INTEGER NOT NULL
      )
    ''');
  }

  Future<void> close() async {
    final db = _database;
    if (db != null && db.isOpen) {
      await db.close();
    }
    _database = null;
  }
}
