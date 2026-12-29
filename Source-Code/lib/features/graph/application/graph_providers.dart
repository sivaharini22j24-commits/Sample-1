import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skill_prerequisite_map/core/errors/graph_exception.dart';
import 'package:skill_prerequisite_map/core/providers/app_providers.dart';
import 'package:skill_prerequisite_map/features/graph/data/repositories/sqflite_skill_graph_repository.dart';
import 'package:skill_prerequisite_map/features/graph/data/seed/sample_flutter_path.dart';
import 'package:skill_prerequisite_map/features/graph/domain/entities/prerequisite_link.dart';
import 'package:skill_prerequisite_map/features/graph/domain/entities/skill.dart';
import 'package:skill_prerequisite_map/features/graph/domain/entities/skill_graph.dart';
import 'package:skill_prerequisite_map/features/graph/domain/entities/skill_status.dart';
import 'package:skill_prerequisite_map/features/graph/domain/repositories/skill_graph_repository.dart';
import 'package:skill_prerequisite_map/features/graph/domain/services/graph_validator.dart';

final skillGraphRepositoryProvider = Provider<SkillGraphRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return SqfliteSkillGraphRepository(db);
});

final skillGraphProvider =
    AsyncNotifierProvider<SkillGraphController, SkillGraph>(
  SkillGraphController.new,
);

/// Describes the immediate graph impact of toggling a skill's understood state.
class ToggleUnderstoodResult {
  const ToggleUnderstoodResult({
    required this.skill,
    this.newlyUnlocked = const [],
    this.understoodDependents = const [],
  });

  final Skill skill;
  final List<Skill> newlyUnlocked;
  final List<Skill> understoodDependents;
}

/// Manages the reactive [SkillGraph] state across Home, Skills, Map, and Progress.
class SkillGraphController extends AsyncNotifier<SkillGraph> {
  @override
  Future<SkillGraph> build() => _loadGraph();

  Future<SkillGraph> _loadGraph() async {
    final repo = ref.read(skillGraphRepositoryProvider);
    final skillsFuture = repo.getAllSkills();
    final linksFuture = repo.getAllPrerequisiteLinks();

    return SkillGraph(
      skills: await skillsFuture,
      links: await linksFuture,
    );
  }

  SkillGraph? _currentGraphOrNull() {
    return switch (state) {
      AsyncValue(:final value, hasValue: true) => value,
      _ => null,
    };
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_loadGraph);
  }

  static String normalizeSkillName(String name) =>
      name.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

  bool hasDuplicateName(String candidateName, {String? excludeSkillId}) {
    final current = _currentGraphOrNull();
    if (current == null) return false;

    final normalized = normalizeSkillName(candidateName);
    return current.skills.any(
      (s) =>
          s.id != excludeSkillId &&
          normalizeSkillName(s.name) == normalized,
    );
  }

  Future<void> createSkill(Skill skill) async {
    if (hasDuplicateName(skill.name)) {
      throw DuplicateSkillNameException(skill.name.trim());
    }

    final saved =
        await ref.read(skillGraphRepositoryProvider).createSkill(skill);
    final current = _currentGraphOrNull();

    if (current != null) {
      state = AsyncData(
        SkillGraph(skills: [...current.skills, saved], links: current.links),
      );
    } else {
      await refresh();
    }
  }

  Future<void> updateSkill(Skill skill) async {
    if (hasDuplicateName(skill.name, excludeSkillId: skill.id)) {
      throw DuplicateSkillNameException(skill.name.trim());
    }

    final saved =
        await ref.read(skillGraphRepositoryProvider).updateSkill(skill);
    final current = _currentGraphOrNull();

    if (current != null) {
      final updatedSkills = [
        for (final s in current.skills)
          if (s.id == saved.id) saved else s,
      ];
      state = AsyncData(SkillGraph(skills: updatedSkills, links: current.links));
    } else {
      await refresh();
    }
  }

  Future<ToggleUnderstoodResult> toggleUnderstood(
    Skill skill, {
    bool? forceValue,
  }) async {
    final current = _currentGraphOrNull();
    if (current == null) {
      return ToggleUnderstoodResult(skill: skill);
    }

    final nextValue = forceValue ?? !skill.isUnderstood;
    if (nextValue == skill.isUnderstood) {
      return ToggleUnderstoodResult(skill: skill);
    }

    final previousStatuses = {
      for (final s in current.skills) s.id: current.statusOf(s.id),
    };

    final updatedSkill = skill.copyWith(isUnderstood: nextValue);
    final updatedSkills = [
      for (final s in current.skills)
        if (s.id == skill.id) updatedSkill else s,
    ];
    final nextGraph = SkillGraph(skills: updatedSkills, links: current.links);

    // Emit optimistically so all tabs update in the same frame.
    state = AsyncData(nextGraph);

    try {
      await ref
          .read(skillGraphRepositoryProvider)
          .setSkillUnderstood(skill.id, isUnderstood: nextValue);
    } catch (error, stackTrace) {
      state = AsyncData(current);
      Error.throwWithStackTrace(error, stackTrace);
    }

    final newlyUnlocked = nextValue
        ? nextGraph.skills
            .where(
              (s) =>
                  previousStatuses[s.id] == SkillStatus.locked &&
                  nextGraph.statusOf(s.id) == SkillStatus.ready,
            )
            .toList(growable: false)
        : const <Skill>[];

    final understoodDependents = !nextValue
        ? nextGraph
            .skillsUnlockedBy(skill.id)
            .where((s) => s.isUnderstood)
            .toList(growable: false)
        : const <Skill>[];

    return ToggleUnderstoodResult(
      skill: updatedSkill,
      newlyUnlocked: newlyUnlocked,
      understoodDependents: understoodDependents,
    );
  }

  Future<void> linkPrerequisite({
    required String skillId,
    required String prerequisiteId,
  }) async {
    final current = _currentGraphOrNull();

    if (current != null) {
      final skillsById = {for (final s in current.skills) s.id: s};
      GraphValidator.validateLink(
        skillId: skillId,
        prerequisiteId: prerequisiteId,
        existingLinks: current.links,
        skillsById: skillsById,
      );
    }

    final link = PrerequisiteLink(
      skillId: skillId,
      prerequisiteId: prerequisiteId,
      createdAt: DateTime.now().toUtc(),
    );

    final saved = await ref
        .read(skillGraphRepositoryProvider)
        .createPrerequisiteLink(link);

    if (current != null) {
      state = AsyncData(
        SkillGraph(skills: current.skills, links: [...current.links, saved]),
      );
    } else {
      await refresh();
    }
  }

  Future<void> unlinkPrerequisite({
    required String skillId,
    required String prerequisiteId,
  }) async {
    await ref.read(skillGraphRepositoryProvider).deletePrerequisiteLink(
          skillId: skillId,
          prerequisiteId: prerequisiteId,
        );

    final current = _currentGraphOrNull();
    if (current != null) {
      final remainingLinks = current.links
          .where(
            (l) =>
                !(l.skillId == skillId && l.prerequisiteId == prerequisiteId),
          )
          .toList(growable: false);
      state = AsyncData(
        SkillGraph(skills: current.skills, links: remainingLinks),
      );
    } else {
      await refresh();
    }
  }

  /// Atomically replaces the direct prerequisite set for [skillId].
  Future<void> syncPrerequisitesForSkill({
    required String skillId,
    required Set<String> selectedIds,
  }) async {
    final current = _currentGraphOrNull();
    if (current == null) return;

    final existingIds = current.prerequisiteIdsOf(skillId);
    final toAdd = selectedIds.difference(existingIds);
    final toRemove = existingIds.difference(selectedIds);
    if (toAdd.isEmpty && toRemove.isEmpty) return;

    // Validate additions upfront so users get readable DFS cycle paths.
    final skillsById = {for (final s in current.skills) s.id: s};
    final remainingLinks = current.links
        .where(
          (l) => !(l.skillId == skillId && toRemove.contains(l.prerequisiteId)),
        )
        .toList();

    for (final prereqId in toAdd) {
      GraphValidator.validateLink(
        skillId: skillId,
        prerequisiteId: prereqId,
        existingLinks: remainingLinks,
        skillsById: skillsById,
      );
      remainingLinks.add(
        PrerequisiteLink(
          skillId: skillId,
          prerequisiteId: prereqId,
          createdAt: DateTime.now().toUtc(),
        ),
      );
    }

    try {
      await ref.read(skillGraphRepositoryProvider).replacePrerequisitesForSkill(
            skillId: skillId,
            prerequisiteIds: selectedIds,
          );
    } finally {
      state = await AsyncValue.guard(_loadGraph);
    }
  }

  Future<void> deleteSkill(String skillId) async {
    await ref.read(skillGraphRepositoryProvider).deleteSkill(skillId);

    final current = _currentGraphOrNull();
    if (current != null) {
      final remainingSkills =
          current.skills.where((s) => s.id != skillId).toList(growable: false);
      final remainingLinks = current.links
          .where((l) => l.skillId != skillId && l.prerequisiteId != skillId)
          .toList(growable: false);
      state = AsyncData(
        SkillGraph(skills: remainingSkills, links: remainingLinks),
      );
    } else {
      await refresh();
    }
  }

  Future<bool> loadSampleFlutterPath() async {
    final repo = ref.read(skillGraphRepositoryProvider);
    final seeded = await SampleFlutterPath.seedIfEmpty(repo);
    state = await AsyncValue.guard(_loadGraph);
    return seeded;
  }
}
