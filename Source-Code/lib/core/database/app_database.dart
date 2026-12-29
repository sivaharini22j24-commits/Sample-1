import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Central SQLite database configuration, schema, and migrations.
abstract final class AppDatabase {
  static const String fileName = 'skill_prerequisite_map.db';
  static const int schemaVersion = 1;

  // Table names
  static const String skillsTable = 'skills';
  static const String prerequisitesTable = 'prerequisites';
  static const String appMetaTable = 'app_meta';

  // `skills` columns
  static const String colSkillId = 'id';
  static const String colSkillName = 'name';
  static const String colSkillDescription = 'description';
  static const String colSkillCategory = 'category';
  static const String colSkillDifficulty = 'difficulty';
  static const String colSkillIsUnderstood = 'is_understood';
  static const String colSkillCreatedAt = 'created_at';

  // `prerequisites` columns
  static const String colLinkSkillId = 'skill_id';
  static const String colLinkPrerequisiteId = 'prerequisite_id';
  static const String colLinkCreatedAt = 'created_at';

  // `app_meta` keys
  static const String colMetaKey = 'key';
  static const String colMetaValue = 'value';
  static const String keyOnboardingCompleted = 'onboarding_completed';

  /// Opens the database with foreign keys enabled on every connection.
  /// Pass [path]: `inMemoryDatabasePath` in unit tests (with `sqflite_common_ffi`).
  static Future<Database> open({String? path}) async {
    final resolvedPath = path ?? p.join(await getDatabasesPath(), fileName);

    return openDatabase(
      resolvedPath,
      version: schemaVersion,
      onConfigure: (db) async {
        // Required on every connection; SQLite disables FK cascades by default.
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await _createSchema(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        // Add incremental migrations here when incrementing `schemaVersion`.
      },
    );
  }

  static Future<void> _createSchema(Database db) async {
    final batch = db.batch();

    batch.execute('''
      CREATE TABLE $skillsTable (
        $colSkillId TEXT PRIMARY KEY,
        $colSkillName TEXT NOT NULL CHECK (length(trim($colSkillName)) > 0),
        $colSkillDescription TEXT,
        $colSkillCategory TEXT,
        $colSkillDifficulty TEXT NOT NULL DEFAULT 'beginner'
          CHECK ($colSkillDifficulty IN ('beginner', 'intermediate', 'advanced')),
        $colSkillIsUnderstood INTEGER NOT NULL DEFAULT 0
          CHECK ($colSkillIsUnderstood IN (0, 1)),
        $colSkillCreatedAt INTEGER NOT NULL
      )
    ''');

    batch.execute('''
      CREATE TABLE $prerequisitesTable (
        $colLinkSkillId TEXT NOT NULL,
        $colLinkPrerequisiteId TEXT NOT NULL,
        $colLinkCreatedAt INTEGER NOT NULL,
        PRIMARY KEY ($colLinkSkillId, $colLinkPrerequisiteId),
        CHECK ($colLinkSkillId != $colLinkPrerequisiteId),
        FOREIGN KEY ($colLinkSkillId)
          REFERENCES $skillsTable ($colSkillId)
          ON DELETE CASCADE,
        FOREIGN KEY ($colLinkPrerequisiteId)
          REFERENCES $skillsTable ($colSkillId)
          ON DELETE CASCADE
      )
    ''');

    batch.execute('''
      CREATE INDEX idx_prerequisites_prerequisite_id
        ON $prerequisitesTable ($colLinkPrerequisiteId)
    ''');

    batch.execute('''
      CREATE INDEX idx_skills_category
        ON $skillsTable ($colSkillCategory)
    ''');

    batch.execute('''
      CREATE TABLE $appMetaTable (
        $colMetaKey TEXT PRIMARY KEY,
        $colMetaValue TEXT NOT NULL
      )
    ''');

    await batch.commit(noResult: true);
  }

  static Future<bool> hasCompletedOnboarding(Database db) async {
    final rows = await db.query(
      appMetaTable,
      columns: const [colMetaValue],
      where: '$colMetaKey = ?',
      whereArgs: [keyOnboardingCompleted],
      limit: 1,
    );
    return rows.isNotEmpty && rows.first[colMetaValue] == '1';
  }

  static Future<void> setOnboardingCompleted(Database db) async {
    await db.insert(
      appMetaTable,
      {colMetaKey: keyOnboardingCompleted, colMetaValue: '1'},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
