import 'package:skill_prerequisite_map/features/graph/domain/entities/prerequisite_link.dart';
import 'package:skill_prerequisite_map/features/graph/domain/entities/skill.dart';
import 'package:skill_prerequisite_map/features/graph/domain/entities/skill_status.dart';
import 'package:skill_prerequisite_map/features/graph/domain/services/graph_validator.dart';

/// Immutable computed snapshot derived from skills and prerequisite links.
class SkillGraph {
  SkillGraph({
    required List<Skill> skills,
    required List<PrerequisiteLink> links,
  })  : skills = List.unmodifiable(skills),
        links = List.unmodifiable(links),
        _skillsById = {for (final s in skills) s.id: s},
        _prereqsBySkill = _buildPrereqIndex(links),
        _unlockedByPrereq = _buildUnlockedIndex(links);

  final List<Skill> skills;
  final List<PrerequisiteLink> links;
  final Map<String, Skill> _skillsById;
  final Map<String, Set<String>> _prereqsBySkill;
  final Map<String, Set<String>> _unlockedByPrereq;

  static Map<String, Set<String>> _buildPrereqIndex(
    List<PrerequisiteLink> links,
  ) {
    final map = <String, Set<String>>{};
    for (final link in links) {
      (map[link.skillId] ??= <String>{}).add(link.prerequisiteId);
    }
    return map;
  }

  static Map<String, Set<String>> _buildUnlockedIndex(
    List<PrerequisiteLink> links,
  ) {
    final map = <String, Set<String>>{};
    for (final link in links) {
      (map[link.prerequisiteId] ??= <String>{}).add(link.skillId);
    }
    return map;
  }

  int get totalSkills => skills.length;

  int get understoodCount => skills.where((s) => s.isUnderstood).length;

  double get completionRate =>
      totalSkills == 0 ? 0.0 : understoodCount / totalSkills;

  Skill? skillById(String id) => _skillsById[id];

  /// Direct prerequisites required by [skillId].
  Set<String> prerequisiteIdsOf(String skillId) =>
      _prereqsBySkill[skillId] ?? const {};

  List<Skill> prerequisitesOf(String skillId) {
    final list = prerequisiteIdsOf(skillId)
        .map((id) => _skillsById[id])
        .whereType<Skill>()
        .toList();
    list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return list;
  }

  List<Skill> skillsUnlockedBy(String skillId) {
    final ids = _unlockedByPrereq[skillId] ?? const <String>{};
    final list = ids
        .map((id) => _skillsById[id])
        .whereType<Skill>()
        .toList();
    list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return list;
  }

  /// Number of direct prerequisites for [skillId] not yet marked understood.
  int missingPrerequisiteCount(String skillId) {
    var count = 0;
    for (final prereqId in prerequisiteIdsOf(skillId)) {
      if (!(_skillsById[prereqId]?.isUnderstood ?? false)) {
        count++;
      }
    }
    return count;
  }

  SkillStatus statusOf(String skillId) {
    final skill = _skillsById[skillId];
    if (skill == null) return SkillStatus.locked;
    if (skill.isUnderstood) return SkillStatus.understood;
    return missingPrerequisiteCount(skillId) == 0
        ? SkillStatus.ready
        : SkillStatus.locked;
  }

  List<Skill> get understoodSkills =>
      skills.where((s) => s.isUnderstood).toList(growable: false);

  List<Skill> get readyToLearnSkills => skills
      .where((s) => statusOf(s.id) == SkillStatus.ready)
      .toList(growable: false);

  List<Skill> get lockedSkills => skills
      .where((s) => statusOf(s.id) == SkillStatus.locked)
      .toList(growable: false);

  /// Newest skills first, capped at [limit].
  List<Skill> recentlyAdded({int limit = 5}) {
    final sorted = [...skills]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted.take(limit).toList(growable: false);
  }

  /// True if linking [prerequisiteId] as a prerequisite of [skillId] creates a cycle.
  bool wouldCreateCycle({
    required String skillId,
    required String prerequisiteId,
  }) {
    return GraphValidator.findCyclePath(
          prerequisitesBySkill: _prereqsBySkill,
          skillId: skillId,
          prerequisiteId: prerequisiteId,
        ) !=
        null;
  }

  /// All skills that can safely be added as prerequisites of [skillId].
  List<Skill> eligiblePrerequisitesFor(String skillId) {
    final existing = prerequisiteIdsOf(skillId);
    final candidates = skills.where((candidate) {
      if (candidate.id == skillId) return false;
      if (existing.contains(candidate.id)) return false;
      return !wouldCreateCycle(
        skillId: skillId,
        prerequisiteId: candidate.id,
      );
    }).toList();
    candidates
        .sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return candidates;
  }
}
