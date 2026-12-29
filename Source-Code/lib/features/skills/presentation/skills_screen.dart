import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skill_prerequisite_map/core/routing/app_router.dart';
import 'package:skill_prerequisite_map/features/graph/application/graph_providers.dart';

class SkillsScreen extends ConsumerWidget {
  const SkillsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final graph = ref.watch(skillGraphProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Skills')),
      body: graph.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (value) => value.skills.isEmpty
            ? const Center(child: Text('No skills yet'))
            : ListView.builder(
                itemCount: value.skills.length,
                itemBuilder: (context, index) {
                  final skill = value.skills[index];
                  final status = value.statusOf(skill.id);
                  return ListTile(
                    leading: Icon(status.icon),
                    title: Text(skill.name),
                    subtitle: Text(status.label),
                    onTap: () => context.go(AppRoutes.skillDetail(skill.id)),
                  );
                },
              ),
      ),
    );
  }
}
