import 'package:skill_prerequisite_map/features/graph/domain/entities/prerequisite_link.dart';
import 'package:skill_prerequisite_map/features/graph/domain/entities/skill.dart';
import 'package:skill_prerequisite_map/features/graph/domain/repositories/skill_graph_repository.dart';

/// Acyclic 12-skill Flutter development roadmap used for demos and onboarding.
///
/// Initial state on load:
///   • 2 Understood (Programming Basics, Dart Syntax & Types)
///   • 2 Ready      (OOP & Collections, Async, Futures & Streams)
///   • 8 Locked     (forming diamond dependencies up to Deployment)
abstract final class SampleFlutterPath {
  static ({List<Skill> skills, List<PrerequisiteLink> links}) build() {
    final baseTime = DateTime.now().toUtc().subtract(const Duration(days: 6));
    DateTime at(int hoursOffset) => baseTime.add(Duration(hours: hoursOffset));

    final skills = <Skill>[
      Skill(
        id: 'sample_prog_basics',
        name: 'Programming Basics',
        description:
            'Variables, conditionals, loops, functions, and basic problem solving.',
        category: 'Dart',
        difficulty: SkillDifficulty.beginner,
        isUnderstood: true,
        createdAt: at(1),
      ),
      Skill(
        id: 'sample_dart_syntax',
        name: 'Dart Syntax & Types',
        description:
            'Null safety, final/const, records, pattern matching, and type inference.',
        category: 'Dart',
        difficulty: SkillDifficulty.beginner,
        isUnderstood: true,
        createdAt: at(4),
      ),
      Skill(
        id: 'sample_dart_oop',
        name: 'OOP & Collections',
        description:
            'Classes, mixins, enums, generics, lists, sets, maps, and extensions.',
        category: 'Dart',
        difficulty: SkillDifficulty.beginner,
        isUnderstood: false,
        createdAt: at(10),
      ),
      Skill(
        id: 'sample_dart_async',
        name: 'Async, Futures & Streams',
        description:
            'Event loop basics, async/await, Future handling, and reactive Streams.',
        category: 'Dart',
        difficulty: SkillDifficulty.intermediate,
        isUnderstood: false,
        createdAt: at(16),
      ),
      Skill(
        id: 'sample_flutter_widgets',
        name: 'Widget Tree & Layout',
        description:
            'Stateless/Stateful widgets, Row/Column/Stack, constraints, and Material 3.',
        category: 'Flutter UI',
        difficulty: SkillDifficulty.beginner,
        isUnderstood: false,
        createdAt: at(28),
      ),
      Skill(
        id: 'sample_navigation_forms',
        name: 'Navigation & Forms',
        description:
            'Declarative routing with go_router, form validation, and adaptive sheets.',
        category: 'Flutter UI',
        difficulty: SkillDifficulty.intermediate,
        isUnderstood: false,
        createdAt: at(40),
      ),
      Skill(
        id: 'sample_networking',
        name: 'REST APIs & JSON',
        description:
            'HTTP requests, serialization, error handling, and loading/retry states.',
        category: 'State & Data',
        difficulty: SkillDifficulty.intermediate,
        isUnderstood: false,
        createdAt: at(52),
      ),
      Skill(
        id: 'sample_local_storage',
        name: 'Local Storage (SQLite)',
        description:
            'Relational schemas, foreign keys, migrations, and offline persistence.',
        category: 'State & Data',
        difficulty: SkillDifficulty.intermediate,
        isUnderstood: false,
        createdAt: at(64),
      ),
      Skill(
        id: 'sample_state_management',
        name: 'State Management (Riverpod)',
        description:
            'Providers, AsyncNotifier, derived state, and unidirectional data flow.',
        category: 'State & Data',
        difficulty: SkillDifficulty.intermediate,
        isUnderstood: false,
        createdAt: at(76),
      ),
      Skill(
        id: 'sample_architecture',
        name: 'Clean Architecture',
        description:
            'Feature-first layering, repository boundaries, and testable domain logic.',
        category: 'Architecture & Release',
        difficulty: SkillDifficulty.advanced,
        isUnderstood: false,
        createdAt: at(90),
      ),
      Skill(
        id: 'sample_testing',
        name: 'Unit & Widget Testing',
        description:
            'Mocking repositories, in-memory DB tests, and widget interaction tests.',
        category: 'Architecture & Release',
        difficulty: SkillDifficulty.advanced,
        isUnderstood: false,
        createdAt: at(108),
      ),
      Skill(
        id: 'sample_deployment',
        name: 'Build & Store Release',
        description:
            'Signing configs, flavor builds, CI checks, and Play Store / App Store release.',
        category: 'Architecture & Release',
        difficulty: SkillDifficulty.advanced,
        isUnderstood: false,
        createdAt: at(126),
      ),
    ];

    final now = DateTime.now().toUtc();
    PrerequisiteLink link(String skillId, String prereqId) => PrerequisiteLink(
          skillId: skillId,
          prerequisiteId: prereqId,
          createdAt: now,
        );

    final links = <PrerequisiteLink>[
      link('sample_dart_syntax', 'sample_prog_basics'),
      link('sample_dart_oop', 'sample_dart_syntax'),
      link('sample_dart_async', 'sample_dart_syntax'),
      link('sample_flutter_widgets', 'sample_dart_oop'),
      link('sample_networking', 'sample_dart_async'),
      link('sample_navigation_forms', 'sample_flutter_widgets'),
      link('sample_local_storage', 'sample_dart_async'),
      link('sample_local_storage', 'sample_flutter_widgets'),
      link('sample_state_management', 'sample_flutter_widgets'),
      link('sample_state_management', 'sample_dart_async'),
      link('sample_architecture', 'sample_state_management'),
      link('sample_architecture', 'sample_local_storage'),
      link('sample_architecture', 'sample_networking'),
      link('sample_testing', 'sample_state_management'),
      link('sample_testing', 'sample_architecture'),
      link('sample_deployment', 'sample_testing'),
      link('sample_deployment', 'sample_navigation_forms'),
    ];

    return (skills: skills, links: links);
  }

  /// Inserts sample data only if the database is currently empty.
  static Future<bool> seedIfEmpty(SkillGraphRepository repository) async {
    final existing = await repository.getAllSkills();
    if (existing.isNotEmpty) return false;

    final data = build();
    for (final skill in data.skills) {
      await repository.createSkill(skill);
    }
    for (final link in data.links) {
      await repository.createPrerequisiteLink(link);
    }
    return true;
  }
}
