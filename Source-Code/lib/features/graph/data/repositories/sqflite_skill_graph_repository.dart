import 'package:skill_prerequisite_map/core/database/app_database.dart';
import 'package:skill_prerequisite_map/core/errors/graph_exception.dart';
import 'package:skill_prerequisite_map/features/graph/domain/entities/prerequisite_link.dart';
import 'package:skill_prerequisite_map/features/graph/domain/entities/skill.dart';
import 'package:skill_prerequisite_map/features/graph/domain/repositories/skill_graph_repository.dart';
import 'package:skill_prerequisite_map/features/graph/domain/services/graph_validator.dart';
import 'package:sqflite/sqflite.dart';

class SqfliteSkillGraphRepository implements SkillGraphRepository {
  const SqfliteSkillGraphRepository(this._db);

  final Database _db;

  // ── Skills CRUD ───────────────────────────────────────────────────────────

  @override
  Future<Skill> createSkill(Skill skill) async {
    _validateSkillName(skill.name);

    await _db.insert(
      AppDatabase.skillsTable,
      skill.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
    return skill;
  }

  @override
  Future<Skill?> getSkillById(String id) async {
    final rows = await _db.query(
      AppDatabase.skillsTable,
      where: '${AppDatabase.colSkillId} = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Skill.fromMap(rows.first);
  }

  @override
  Future<List<Skill>> getAllSkills() async {
    final rows = await _db.query(
      AppDatabase.skillsTable,
      orderBy: '${AppDatabase.colSkillCreatedAt} ASC, '
          '${AppDatabase.colSkillName} ASC',
    );
    return rows.map(Skill.fromMap).toList(growable: false);
  }

  @override
  Future<Skill> updateSkill(Skill skill) async {
    _validateSkillName(skill.name);

    final updatedCount = await _db.update(
      AppDatabase.skillsTable,
      skill.toMap(),
      where: '${AppDatabase.colSkillId} = ?',
      whereArgs: [skill.id],
    );
    if (updatedCount == 0) {
      throw SkillNotFoundException(skill.id);
    }
    return skill;
  }

  @override
  Future<void> setSkillUnderstood(
    String skillId, {
    required bool isUnderstood,
  }) async {
    final updatedCount = await _db.update(
      AppDatabase.skillsTable,
      {AppDatabase.colSkillIsUnderstood: isUnderstood ? 1 : 0},
      where: '${AppDatabase.colSkillId} = ?',
      whereArgs: [skillId],
    );
    if (updatedCount == 0) {
      throw SkillNotFoundException(skillId);
    }
  }

  @override
  Future<bool> deleteSkill(String id) async {
    // ON DELETE CASCADE automatically deletes matching rows in `prerequisites`.
    final deletedCount = await _db.delete(
      AppDatabase.skillsTable,
      where: '${AppDatabase.colSkillId} = ?',
      whereArgs: [id],
    );
    return deletedCount > 0;
  }

  // ── Prerequisite Links CRUD ───────────────────────────────────────────────

  @override
  Future<PrerequisiteLink> createPrerequisiteLink(PrerequisiteLink link) {
    return _db.transaction((txn) async {
      await _validateAndInsertLink(txn, link);
      return link;
    });
  }

  @override
  Future<List<PrerequisiteLink>> getAllPrerequisiteLinks() async {
    final rows = await _db.query(
      AppDatabase.prerequisitesTable,
      orderBy: '${AppDatabase.colLinkCreatedAt} ASC',
    );
    return rows.map(PrerequisiteLink.fromMap).toList(growable: false);
  }

  @override
  Future<List<Skill>> getPrerequisitesForSkill(String skillId) async {
    final rows = await _db.rawQuery(
      '''
      SELECT s.*
      FROM ${AppDatabase.skillsTable} s
      INNER JOIN ${AppDatabase.prerequisitesTable} p
        ON p.${AppDatabase.colLinkPrerequisiteId} = s.${AppDatabase.colSkillId}
      WHERE p.${AppDatabase.colLinkSkillId} = ?
      ORDER BY s.${AppDatabase.colSkillName} ASC
      ''',
      [skillId],
    );
    return rows.map(Skill.fromMap).toList(growable: false);
  }

  @override
  Future<List<Skill>> getSkillsUnlockedBy(String prerequisiteId) async {
    final rows = await _db.rawQuery(
      '''
      SELECT s.*
      FROM ${AppDatabase.skillsTable} s
      INNER JOIN ${AppDatabase.prerequisitesTable} p
        ON p.${AppDatabase.colLinkSkillId} = s.${AppDatabase.colSkillId}
      WHERE p.${AppDatabase.colLinkPrerequisiteId} = ?
      ORDER BY s.${AppDatabase.colSkillName} ASC
      ''',
      [prerequisiteId],
    );
    return rows.map(Skill.fromMap).toList(growable: false);
  }

  @override
  Future<PrerequisiteLink> updatePrerequisiteLink({
    required String oldSkillId,
    required String oldPrerequisiteId,
    required PrerequisiteLink updatedLink,
  }) {
    return _db.transaction((txn) async {
      final deletedCount = await txn.delete(
        AppDatabase.prerequisitesTable,
        where: '${AppDatabase.colLinkSkillId} = ? AND '
            '${AppDatabase.colLinkPrerequisiteId} = ?',
        whereArgs: [oldSkillId, oldPrerequisiteId],
      );
      if (deletedCount == 0) {
        throw PrerequisiteLinkNotFoundException(
          skillId: oldSkillId,
          prerequisiteId: oldPrerequisiteId,
        );
      }

      await _validateAndInsertLink(txn, updatedLink);
      return updatedLink;
    });
  }

  @override
  Future<void> replacePrerequisitesForSkill({
    required String skillId,
    required Set<String> prerequisiteIds,
  }) {
    return _db.transaction((txn) async {
      await _ensureSkillExists(txn, skillId);

      final existingRows = await txn.query(
        AppDatabase.prerequisitesTable,
        columns: const [AppDatabase.colLinkPrerequisiteId],
        where: '${AppDatabase.colLinkSkillId} = ?',
        whereArgs: [skillId],
      );
      final existingIds = {
        for (final row in existingRows)
          row[AppDatabase.colLinkPrerequisiteId]! as String,
      };

      final toRemove = existingIds.difference(prerequisiteIds);
      final toAdd = prerequisiteIds.difference(existingIds);

      for (final prereqId in toRemove) {
        await txn.delete(
          AppDatabase.prerequisitesTable,
          where: '${AppDatabase.colLinkSkillId} = ? AND '
              '${AppDatabase.colLinkPrerequisiteId} = ?',
          whereArgs: [skillId, prereqId],
        );
      }

      final now = DateTime.now().toUtc();
      for (final prereqId in toAdd) {
        await _validateAndInsertLink(
          txn,
          PrerequisiteLink(
            skillId: skillId,
            prerequisiteId: prereqId,
            createdAt: now,
          ),
        );
      }
    });
  }

  @override
  Future<bool> deletePrerequisiteLink({
    required String skillId,
    required String prerequisiteId,
  }) async {
    final deletedCount = await _db.delete(
      AppDatabase.prerequisitesTable,
      where: '${AppDatabase.colLinkSkillId} = ? AND '
          '${AppDatabase.colLinkPrerequisiteId} = ?',
      whereArgs: [skillId, prerequisiteId],
    );
    return deletedCount > 0;
  }

  // ── Internal helpers ──────────────────────────────────────────────────────

  void _validateSkillName(String name) {
    if (name.trim().isEmpty) {
      throw ArgumentError.value(name, 'name', 'Skill name cannot be empty.');
    }
  }

  Future<void> _validateAndInsertLink(
    Transaction txn,
    PrerequisiteLink link,
  ) async {
    await _ensureSkillExists(txn, link.skillId);
    await _ensureSkillExists(txn, link.prerequisiteId);

    final skillRows = await txn.query(AppDatabase.skillsTable);
    final linkRows = await txn.query(AppDatabase.prerequisitesTable);

    final skillsById = {
      for (final row in skillRows)
        row[AppDatabase.colSkillId]! as String: Skill.fromMap(row),
    };
    final existingLinks = linkRows.map(PrerequisiteLink.fromMap);

    GraphValidator.validateLink(
      skillId: link.skillId,
      prerequisiteId: link.prerequisiteId,
      existingLinks: existingLinks,
      skillsById: skillsById,
    );

    await txn.insert(
      AppDatabase.prerequisitesTable,
      link.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<void> _ensureSkillExists(Transaction txn, String skillId) async {
    final rows = await txn.query(
      AppDatabase.skillsTable,
      columns: const [AppDatabase.colSkillId],
      where: '${AppDatabase.colSkillId} = ?',
      whereArgs: [skillId],
      limit: 1,
    );
    if (rows.isEmpty) {
      throw SkillNotFoundException(skillId);
    }
  }
}
