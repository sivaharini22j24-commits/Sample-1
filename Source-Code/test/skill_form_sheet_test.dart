import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skill_prerequisite_map/core/theme/app_theme.dart';
import 'package:skill_prerequisite_map/features/graph/application/graph_providers.dart';
import 'package:skill_prerequisite_map/features/graph/domain/entities/prerequisite_link.dart';
import 'package:skill_prerequisite_map/features/graph/domain/entities/skill.dart';
import 'package:skill_prerequisite_map/features/graph/domain/repositories/skill_graph_repository.dart';
import 'package:skill_prerequisite_map/features/skills/presentation/skill_detail_screen.dart';
import 'package:skill_prerequisite_map/features/skills/presentation/skill_form_sheet.dart';

class _MemorySkillGraphRepository implements SkillGraphRepository {
  final List<Skill> skills = [];
  final List<PrerequisiteLink> links = [];

  @override
  Future<Skill> createSkill(Skill skill) async {
    skills.add(skill);
    return skill;
  }

  @override
  Future<Skill?> getSkillById(String id) async => null;

  @override
  Future<List<Skill>> getAllSkills() async => List.of(skills);

  @override
  Future<Skill> updateSkill(Skill skill) async => throw UnimplementedError();

  @override
  Future<void> setSkillUnderstood(
    String skillId, {
    required bool isUnderstood,
  }) async => throw UnimplementedError();

  @override
  Future<bool> deleteSkill(String id) async => throw UnimplementedError();

  @override
  Future<PrerequisiteLink> createPrerequisiteLink(PrerequisiteLink link) async {
    links.add(link);
    return link;
  }

  @override
  Future<List<PrerequisiteLink>> getAllPrerequisiteLinks() async =>
      List.of(links);

  @override
  Future<List<Skill>> getPrerequisitesForSkill(String skillId) async =>
      throw UnimplementedError();

  @override
  Future<List<Skill>> getSkillsUnlockedBy(String prerequisiteId) async =>
      throw UnimplementedError();

  @override
  Future<PrerequisiteLink> updatePrerequisiteLink({
    required String oldSkillId,
    required String oldPrerequisiteId,
    required PrerequisiteLink updatedLink,
  }) async => throw UnimplementedError();

  @override
  Future<void> replacePrerequisitesForSkill({
    required String skillId,
    required Set<String> prerequisiteIds,
  }) async {
    links.removeWhere((link) => link.skillId == skillId);
    links.addAll(
      prerequisiteIds.map(
        (id) => PrerequisiteLink(
          skillId: skillId,
          prerequisiteId: id,
          createdAt: DateTime.now().toUtc(),
        ),
      ),
    );
  }

  @override
  Future<bool> deletePrerequisiteLink({
    required String skillId,
    required String prerequisiteId,
  }) async => throw UnimplementedError();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;
  late _MemorySkillGraphRepository repository;

  setUp(() async {
    repository = _MemorySkillGraphRepository();
    container = ProviderContainer(
      overrides: [skillGraphRepositoryProvider.overrideWithValue(repository)],
    );
    await container.read(skillGraphProvider.future);
  });

  tearDown(() {
    container.dispose();
  });

  Future<void> pumpSkillForm(WidgetTester tester) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: const Center(child: Text('Skill form test')),
              floatingActionButton: FloatingActionButton(
                onPressed: () => showSkillFormSheet(context),
                child: const Icon(Icons.add),
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('creates a skill and persists it in the learning graph', (
    tester,
  ) async {
    await pumpSkillForm(tester);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    await tester.enterText(
      find.byType(TextFormField).first,
      'Dart fundamentals',
    );
    await tester.tap(find.text('Add skill'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    final graph = await container.read(skillGraphProvider.future);
    expect(graph.skills, hasLength(1));
    expect(graph.skills.single.name, 'Dart fundamentals');
    expect(graph.statusOf(graph.skills.single.id).name, 'ready');
  });

  testWidgets('rejects a duplicate name without adding another skill', (
    tester,
  ) async {
    await container
        .read(skillGraphProvider.notifier)
        .createSkill(
          Skill(
            id: 'existing-skill',
            name: 'Dart fundamentals',
            createdAt: DateTime.utc(2026),
          ),
        );
    await pumpSkillForm(tester);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    await tester.enterText(
      find.byType(TextFormField).first,
      '  dart   fundamentals ',
    );
    await tester.tap(find.text('Add skill'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(
      find.text('A skill named "dart   fundamentals" already exists.'),
      findsOneWidget,
    );
    final graph = await container.read(skillGraphProvider.future);
    expect(graph.skills, hasLength(1));
  });

  testWidgets('connects a prerequisite from the skill detail screen', (
    tester,
  ) async {
    final controller = container.read(skillGraphProvider.notifier);
    await controller.createSkill(
      Skill(
        id: 'foundations',
        name: 'Foundations',
        createdAt: DateTime.utc(2026),
      ),
    );
    await controller.createSkill(
      Skill(
        id: 'advanced',
        name: 'Advanced topic',
        createdAt: DateTime.utc(2026),
      ),
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light,
          home: const SkillDetailScreen(skillId: 'advanced'),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Connect topics'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Foundations'));
    await tester.tap(find.text('Save connections'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    final graph = await container.read(skillGraphProvider.future);
    expect(graph.prerequisiteIdsOf('advanced'), contains('foundations'));
    expect(graph.statusOf('advanced').name, 'locked');
  });
}
