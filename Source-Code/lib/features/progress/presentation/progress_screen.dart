import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skill_prerequisite_map/features/graph/application/progress_providers.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(learningProgressProvider);
    if (progress == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text('${progress.percent}% complete',
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 16),
          LinearProgressIndicator(value: progress.completionRate),
          const SizedBox(height: 24),
          ListTile(title: const Text('Understood'), trailing: Text('${progress.understood}')),
          ListTile(title: const Text('Ready'), trailing: Text('${progress.ready}')),
          ListTile(title: const Text('Locked'), trailing: Text('${progress.locked}')),
          ListTile(title: const Text('Total'), trailing: Text('${progress.total}')),
        ],
      ),
    );
  }
}
