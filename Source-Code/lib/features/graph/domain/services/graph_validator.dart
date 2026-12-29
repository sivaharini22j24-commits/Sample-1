import 'package:skill_prerequisite_map/core/errors/graph_exception.dart';
import 'package:skill_prerequisite_map/features/graph/domain/entities/prerequisite_link.dart';
import 'package:skill_prerequisite_map/features/graph/domain/entities/skill.dart';

/// Pure-Dart DAG validator enforcing no self-links, duplicates, or cycles.
abstract final class GraphValidator {
  /// Validates adding the directed edge `[skillId] requires [prerequisiteId]`.
  static void validateLink({
    required String skillId,
    required String prerequisiteId,
    required Iterable<PrerequisiteLink> existingLinks,
    Map<String, Skill> skillsById = const {},
  }) {
    String labelOf(String id) => skillsById[id]?.name ?? id;

    if (skillId == prerequisiteId) {
      throw SelfLinkException(skillId, skillName: skillsById[skillId]?.name);
    }

    final prereqsBySkill = <String, Set<String>>{};
    for (final link in existingLinks) {
      if (link.skillId == skillId && link.prerequisiteId == prerequisiteId) {
        throw DuplicateLinkException(
          skillId: skillId,
          prerequisiteId: prerequisiteId,
        );
      }
      (prereqsBySkill[link.skillId] ??= <String>{}).add(link.prerequisiteId);
    }

    final cycleIds = findCyclePath(
      prerequisitesBySkill: prereqsBySkill,
      skillId: skillId,
      prerequisiteId: prerequisiteId,
    );

    if (cycleIds != null) {
      final cycleNames = cycleIds.map(labelOf).toList(growable: false);
      throw CycleDetectedException(
        skillId: skillId,
        prerequisiteId: prerequisiteId,
        cyclePath: cycleNames,
        message:
            'Cannot link "${labelOf(prerequisiteId)}" as a prerequisite of '
            '"${labelOf(skillId)}" because it creates a circular dependency:\n'
            '${cycleNames.join(' → ')}',
      );
    }
  }

  /// Iterative DFS starting at [prerequisiteId].
  /// Returns `[skillId, prerequisiteId, ..., skillId]` if a cycle would form,
  /// or `null` if adding `[skillId] requires [prerequisiteId]` stays acyclic.
  static List<String>? findCyclePath({
    required Map<String, Set<String>> prerequisitesBySkill,
    required String skillId,
    required String prerequisiteId,
  }) {
    if (skillId == prerequisiteId) {
      return [skillId, skillId];
    }

    final visited = <String>{};
    final parentOf = <String, String?>{prerequisiteId: null};
    final stack = <String>[prerequisiteId];

    while (stack.isNotEmpty) {
      final current = stack.removeLast();
      if (!visited.add(current)) continue;

      final nextPrereqs = prerequisitesBySkill[current];
      if (nextPrereqs == null) continue;

      for (final next in nextPrereqs) {
        if (next == skillId) {
          final reversePath = <String>[current];
          var cursor = parentOf[current];
          while (cursor != null) {
            reversePath.add(cursor);
            cursor = parentOf[cursor];
          }
          final forwardPath = reversePath.reversed;
          return [skillId, ...forwardPath, skillId];
        }

        if (!visited.contains(next)) {
          parentOf.putIfAbsent(next, () => current);
          stack.add(next);
        }
      }
    }

    return null;
  }
}
