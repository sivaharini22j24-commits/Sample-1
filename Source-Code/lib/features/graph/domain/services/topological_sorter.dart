import 'package:skill_prerequisite_map/core/errors/graph_exception.dart';
import 'package:skill_prerequisite_map/features/graph/domain/entities/skill.dart';
import 'package:skill_prerequisite_map/features/graph/domain/entities/skill_graph.dart';

/// Result of a topological sort over a skill graph or target subgraph.
class LearningSequence {
  LearningSequence({
    required List<Skill> orderedSkills,
    required List<List<Skill>> levels,
    required Set<String> targetSkillIds,
  })  : orderedSkills = List.unmodifiable(orderedSkills),
        levels = List.unmodifiable(
          levels.map((level) => List<Skill>.unmodifiable(level)),
        ),
        targetSkillIds = Set.unmodifiable(targetSkillIds);

  final List<Skill> orderedSkills;
  final List<List<Skill>> levels;
  final Set<String> targetSkillIds;

  bool get isEmpty => orderedSkills.isEmpty;
  int get totalSteps => orderedSkills.length;
  int get remainingCount =>
      orderedSkills.where((s) => !s.isUnderstood).length;
}

/// Computes deterministic topological learning orders using Kahn's algorithm.
abstract final class TopologicalSorter {
  /// Returns the learning order for the entire [graph].
  static LearningSequence sortAll(
    SkillGraph graph, {
    bool excludeUnderstood = false,
  }) {
    final allIds = {for (final s in graph.skills) s.id};
    return _kahnSort(
      graph: graph,
      subgraphIds: allIds,
      targetSkillIds: const {},
      excludeUnderstood: excludeUnderstood,
    );
  }

  /// Returns the learning order required to reach all [targetSkillIds],
  /// automatically including every direct and indirect prerequisite.
  static LearningSequence learningOrderForTargets({
    required SkillGraph graph,
    required Iterable<String> targetSkillIds,
    bool excludeUnderstood = false,
  }) {
    final targets = targetSkillIds.toSet();
    if (targets.isEmpty) {
      return LearningSequence(
        orderedSkills: const [],
        levels: const [],
        targetSkillIds: const {},
      );
    }

    for (final targetId in targets) {
      if (graph.skillById(targetId) == null) {
        throw SkillNotFoundException(targetId);
      }
    }

    final subgraphIds = _collectRequiredSubgraph(graph, targets);
    return _kahnSort(
      graph: graph,
      subgraphIds: subgraphIds,
      targetSkillIds: targets,
      excludeUnderstood: excludeUnderstood,
    );
  }

  /// Convenience wrapper for a single target skill.
  static LearningSequence learningOrderForTarget({
    required SkillGraph graph,
    required String targetSkillId,
    bool excludeUnderstood = false,
  }) {
    return learningOrderForTargets(
      graph: graph,
      targetSkillIds: [targetSkillId],
      excludeUnderstood: excludeUnderstood,
    );
  }

  static Set<String> _collectRequiredSubgraph(
    SkillGraph graph,
    Set<String> targetSkillIds,
  ) {
    final requiredIds = <String>{};
    final stack = <String>[...targetSkillIds];

    while (stack.isNotEmpty) {
      final currentId = stack.removeLast();
      if (!requiredIds.add(currentId)) continue;

      for (final prereqId in graph.prerequisiteIdsOf(currentId)) {
        if (graph.skillById(prereqId) != null &&
            !requiredIds.contains(prereqId)) {
          stack.add(prereqId);
        }
      }
    }

    return requiredIds;
  }

  static LearningSequence _kahnSort({
    required SkillGraph graph,
    required Set<String> subgraphIds,
    required Set<String> targetSkillIds,
    required bool excludeUnderstood,
  }) {
    if (subgraphIds.isEmpty) {
      return LearningSequence(
        orderedSkills: const [],
        levels: const [],
        targetSkillIds: targetSkillIds,
      );
    }

    final inDegree = <String, int>{};
    final dependents = <String, List<String>>{};

    for (final id in subgraphIds) {
      inDegree[id] = 0;
    }

    for (final id in subgraphIds) {
      for (final prereqId in graph.prerequisiteIdsOf(id)) {
        if (!subgraphIds.contains(prereqId)) continue;
        inDegree[id] = (inDegree[id] ?? 0) + 1;
        (dependents[prereqId] ??= []).add(id);
      }
    }

    int compareSkills(Skill a, Skill b) {
      final rankDiff = a.difficulty.rank.compareTo(b.difficulty.rank);
      if (rankDiff != 0) return rankDiff;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    }

    var currentFrontier = subgraphIds
        .where((id) => inDegree[id] == 0)
        .map((id) => graph.skillById(id)!)
        .toList()
      ..sort(compareSkills);

    final orderedSkills = <Skill>[];
    final levels = <List<Skill>>[];
    var processedCount = 0;

    while (currentFrontier.isNotEmpty) {
      final nextIds = <String>[];

      for (final skill in currentFrontier) {
        processedCount++;
        final nextList = dependents[skill.id];
        if (nextList == null) continue;

        for (final depId in nextList) {
          final remaining = (inDegree[depId] ?? 0) - 1;
          inDegree[depId] = remaining;
          if (remaining == 0) {
            nextIds.add(depId);
          }
        }
      }

      final visibleTier = excludeUnderstood
          ? currentFrontier.where((s) => !s.isUnderstood).toList()
          : currentFrontier;

      if (visibleTier.isNotEmpty) {
        levels.add(visibleTier);
        orderedSkills.addAll(visibleTier);
      }

      currentFrontier = nextIds
          .map((id) => graph.skillById(id)!)
          .toList()
        ..sort(compareSkills);
    }

    if (processedCount != subgraphIds.length) {
      final stuck = subgraphIds
          .where((id) => (inDegree[id] ?? 0) > 0)
          .map((id) => graph.skillById(id)!)
          .toList()
        ..sort(compareSkills);
      final stuckNames = stuck.map((s) => s.name).toList(growable: false);

      throw CycleDetectedException(
        skillId: stuck.first.id,
        prerequisiteId: stuck.first.id,
        cyclePath: stuckNames,
        message:
            'Cannot compute a learning order because a circular dependency '
            'involves: ${stuckNames.join(', ')}.',
      );
    }

    return LearningSequence(
      orderedSkills: orderedSkills,
      levels: levels,
      targetSkillIds: targetSkillIds,
    );
  }
}
