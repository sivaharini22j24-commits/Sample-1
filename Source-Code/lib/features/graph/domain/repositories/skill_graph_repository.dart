import 'package:skill_prerequisite_map/features/graph/domain/entities/prerequisite_link.dart';
import 'package:skill_prerequisite_map/features/graph/domain/entities/skill.dart';

/// Contract for persisting and querying skills and their prerequisite DAG.
abstract interface class SkillGraphRepository {
  // ── Skills CRUD ───────────────────────────────────────────────────────────

  Future<Skill> createSkill(Skill skill);

  Future<Skill?> getSkillById(String id);

  Future<List<Skill>> getAllSkills();

  Future<Skill> updateSkill(Skill skill);

  Future<void> setSkillUnderstood(
    String skillId, {
    required bool isUnderstood,
  });

  /// Deletes a skill. Returns `true` if a row was deleted.
  /// Connected prerequisite links are removed via `ON DELETE CASCADE`.
  Future<bool> deleteSkill(String id);

  // ── Prerequisite Links CRUD ───────────────────────────────────────────────

  Future<PrerequisiteLink> createPrerequisiteLink(PrerequisiteLink link);

  Future<List<PrerequisiteLink>> getAllPrerequisiteLinks();

  Future<List<Skill>> getPrerequisitesForSkill(String skillId);

  Future<List<Skill>> getSkillsUnlockedBy(String prerequisiteId);

  Future<PrerequisiteLink> updatePrerequisiteLink({
    required String oldSkillId,
    required String oldPrerequisiteId,
    required PrerequisiteLink updatedLink,
  });

  /// Atomically replaces the direct prerequisite set for [skillId].
  Future<void> replacePrerequisitesForSkill({
    required String skillId,
    required Set<String> prerequisiteIds,
  });

  Future<bool> deletePrerequisiteLink({
    required String skillId,
    required String prerequisiteId,
  });
}
