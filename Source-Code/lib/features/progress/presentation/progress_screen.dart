import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skill_prerequisite_map/core/routing/app_router.dart';
import 'package:skill_prerequisite_map/features/graph/application/progress_providers.dart';
import 'package:skill_prerequisite_map/features/graph/domain/entities/skill.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(learningProgressProvider);
    if (progress == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (progress.total == 0) {
      return Scaffold(
        appBar: AppBar(title: const Text('Progress')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Progress appears here after you add skills to your learning map.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final categories = progress.byCategory.entries.toList()
      ..sort((a, b) => a.key.toLowerCase().compareTo(b.key.toLowerCase()));

    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  SizedBox(
                    width: 84,
                    height: 84,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox.expand(
                          child: CircularProgressIndicator(
                            value: progress.completionRate,
                            strokeWidth: 8,
                            backgroundColor: Theme.of(
                              context,
                            ).colorScheme.surfaceContainer,
                          ),
                        ),
                        Text(
                          '${progress.percent}%',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Learning progress',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${progress.understood} of ${progress.total} skills understood',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                _CountRow(
                  icon: Icons.check_circle_outline,
                  label: 'Understood',
                  count: progress.understood,
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                _CountRow(
                  icon: Icons.play_circle_outline,
                  label: 'Ready to learn',
                  count: progress.ready,
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                _CountRow(
                  icon: Icons.lock_outline,
                  label: 'Waiting for prerequisites',
                  count: progress.locked,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('By category', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          for (final entry in categories)
            _ProgressRow(
              title: entry.key,
              understood: entry.value.understood,
              total: entry.value.total,
            ),
          const SizedBox(height: 24),
          Text('By difficulty', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          for (final difficulty in SkillDifficulty.values)
            _ProgressRow(
              title: difficulty.label,
              understood: progress.byDifficulty[difficulty]?.understood ?? 0,
              total: progress.byDifficulty[difficulty]?.total ?? 0,
            ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => context.go(AppRoutes.map),
            icon: const Icon(Icons.account_tree_outlined),
            label: const Text('Review your learning map'),
          ),
        ],
      ),
    );
  }
}

class _CountRow extends StatelessWidget {
  const _CountRow({
    required this.icon,
    required this.label,
    required this.count,
  });

  final IconData icon;
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      trailing: Text('$count', style: Theme.of(context).textTheme.titleMedium),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow({
    required this.title,
    required this.understood,
    required this.total,
  });

  final String title;
  final int understood;
  final int total;

  @override
  Widget build(BuildContext context) {
    if (total == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title)),
              Text('$understood / $total'),
            ],
          ),
          const SizedBox(height: 7),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: understood / total,
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }
}
