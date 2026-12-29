import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skill_prerequisite_map/core/theme/skill_status_colors.dart';
import 'package:skill_prerequisite_map/features/graph/application/graph_providers.dart';

/// Shared helpful empty state with optional action to load sample Flutter data.
class EmptyStateView extends ConsumerWidget {
  const EmptyStateView({
    required this.icon,
    required this.title,
    required this.message,
    this.primaryLabel,
    this.primaryIcon,
    this.onPrimaryAction,
    this.showLoadSampleButton = true,
    this.tip,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? primaryLabel;
  final IconData? primaryIcon;
  final VoidCallback? onPrimaryAction;
  final bool showLoadSampleButton;
  final String? tip;

  Future<void> _loadSample(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      final seeded =
          await ref.read(skillGraphProvider.notifier).loadSampleFlutterPath();
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            seeded
                ? 'Loaded the 12-skill Flutter development path.'
                : 'Sample path is only available when your map is empty.',
          ),
        ),
      );
    } catch (_) {
      messenger?.showSnackBar(
        const SnackBar(content: Text('Could not load sample data.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = context.colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Icon(icon, size: 38, color: scheme.primary),
              ),
              const SizedBox(height: 18),
              Text(
                title,
                textAlign: TextAlign.center,
                style: context.textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: context.textTheme.bodyMedium,
              ),
              if (primaryLabel != null && onPrimaryAction != null) ...[
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: onPrimaryAction,
                  icon: Icon(primaryIcon ?? Icons.add_rounded),
                  label: Text(primaryLabel!),
                ),
              ],
              if (showLoadSampleButton) ...[
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => _loadSample(context, ref),
                  icon: const Icon(Icons.auto_awesome_outlined, size: 18),
                  label: const Text('Try Flutter sample path'),
                ),
              ],
              if (tip != null) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.lightbulb_outline_rounded,
                        size: 16,
                        color: scheme.secondary,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(tip!, style: context.textTheme.bodySmall),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
