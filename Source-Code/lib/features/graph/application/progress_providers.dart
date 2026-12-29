import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skill_prerequisite_map/features/graph/application/graph_providers.dart';
import 'package:skill_prerequisite_map/features/graph/domain/entities/skill.dart';
import 'package:skill_prerequisite_map/features/graph/domain/entities/skill_status.dart';

class LearningProgressSnapshot {
  const LearningProgressSnapshot({
    required this.total,
    required this.understood,
    required this.ready,
    required this.locked,
    required this.byDifficulty,
    required this.byCategory,
  });

  final int total;
  final int understood;
  final int ready;
  final int locked;
  final Map<SkillDifficulty, ({int understood, int total})> byDifficulty;
  final Map<String, ({int understood, int total})> byCategory;

  double get completionRate => total == 0 ? 0.0 : understood / total;
  int get percent => (completionRate * 100).round();
}

/// Recomputes instantly whenever [skillGraphProvider] changes.
final learningProgressProvider = Provider<LearningProgressSnapshot?>((ref) {
  final graph = switch (ref.watch(skillGraphProvider)) {
    AsyncValue(:final value, hasValue: true) => value,
    _ => null,
  };
  if (graph == null) return null;

  final byDifficulty = <SkillDifficulty, ({int understood, int total})>{
    for (final d in SkillDifficulty.values) d: (understood: 0, total: 0),
  };
  final byCategory = <String, ({int understood, int total})>{};

  for (final skill in graph.skills) {
    final diffEntry = byDifficulty[skill.difficulty]!;
    byDifficulty[skill.difficulty] = (
      understood: diffEntry.understood + (skill.isUnderstood ? 1 : 0),
      total: diffEntry.total + 1,
    );

    final category = skill.category?.trim();
    final key =
        (category == null || category.isEmpty) ? 'Uncategorized' : category;
    final catEntry = byCategory[key] ?? (understood: 0, total: 0);
    byCategory[key] = (
      understood: catEntry.understood + (skill.isUnderstood ? 1 : 0),
      total: catEntry.total + 1,
    );
  }

  return LearningProgressSnapshot(
    total: graph.totalSkills,
    understood: graph.understoodCount,
    ready: graph.readyToLearnSkills.length,
    locked: graph.lockedSkills.length,
    byDifficulty: byDifficulty,
    byCategory: byCategory,
  );
});

/// Scoped provider so a single card/row can watch just its own status.
final skillStatusProvider = Provider.family<SkillStatus, String>((ref, id) {
  final graph = switch (ref.watch(skillGraphProvider)) {
    AsyncValue(:final value, hasValue: true) => value,
    _ => null,
  };
  return graph?.statusOf(id) ?? SkillStatus.locked;
});
