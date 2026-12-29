import 'package:skill_prerequisite_map/core/errors/graph_exception.dart';
import 'package:skill_prerequisite_map/features/graph/domain/entities/skill.dart';
import 'package:skill_prerequisite_map/features/graph/domain/entities/skill_graph.dart';
import 'package:skill_prerequisite_map/features/graph/domain/entities/skill_status.dart';
import 'package:skill_prerequisite_map/features/graph/domain/services/topological_sorter.dart';

/// Actionable breakdown explaining why a skill is locked and where to start.
class LockedSkillGuidance {
  const LockedSkillGuidance({
    required this.isLocked,
    required this.directMissing,
    required this.indirectMissing,
    required this.allMissingInOrder,
    required this.suggestedFirst,
  });

  const LockedSkillGuidance.none()
      : isLocked = false,
        directMissing = const [],
        indirectMissing = const [],
        allMissingInOrder = const [],
        suggestedFirst = const [];

  final bool isLocked;
  final List<Skill> directMissing;
  final List<Skill> indirectMissing;
  final List<Skill> allMissingInOrder;
  final List<Skill> suggestedFirst;

  int get totalMissing => allMissingInOrder.length;

  /// Builds guidance for [skillId]. Returns [LockedSkillGuidance.none] if unlocked.
  factory LockedSkillGuidance.analyze({
    required SkillGraph graph,
    required String skillId,
  }) {
    if (graph.statusOf(skillId) != SkillStatus.locked) {
      return const LockedSkillGuidance.none();
    }

    final direct = graph
        .prerequisitesOf(skillId)
        .where((s) => !s.isUnderstood)
        .toList(growable: false);
    final directIds = {for (final s in direct) s.id};

    List<Skill> orderedMissing;
    try {
      orderedMissing = TopologicalSorter.learningOrderForTarget(
        graph: graph,
        targetSkillId: skillId,
        excludeUnderstood: true,
      ).orderedSkills.where((s) => s.id != skillId).toList(growable: false);
    } on CycleDetectedException {
      orderedMissing = direct;
    }

    final indirect = orderedMissing
        .where((s) => !directIds.contains(s.id))
        .toList(growable: false);

    final readyNow = orderedMissing
        .where((s) => graph.statusOf(s.id) == SkillStatus.ready)
        .toList(growable: false);

    return LockedSkillGuidance(
      isLocked: true,
      directMissing: direct,
      indirectMissing: indirect,
      allMissingInOrder: orderedMissing,
      suggestedFirst: readyNow,
    );
  }
}
