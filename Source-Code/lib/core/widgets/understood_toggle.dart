import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skill_prerequisite_map/core/theme/skill_status_colors.dart';
import 'package:skill_prerequisite_map/features/graph/application/graph_providers.dart';
import 'package:skill_prerequisite_map/features/graph/domain/entities/skill.dart';

enum _ToggleVariant { checkbox, pill }

/// Reusable optimistic toggle for marking any skill/prerequisite understood.
/// Immediately updates progress across all tabs and announces newly unlocked skills.
class UnderstoodToggle extends ConsumerWidget {
  const UnderstoodToggle.checkbox({
    required this.skill,
    this.showFeedback = true,
    super.key,
  }) : _variant = _ToggleVariant.checkbox;

  const UnderstoodToggle.pill({
    required this.skill,
    this.showFeedback = true,
    super.key,
  }) : _variant = _ToggleVariant.pill;

  final Skill skill;
  final bool showFeedback;
  final _ToggleVariant _variant;

  Future<void> _handleToggle(BuildContext context, WidgetRef ref) async {
    // Capture before async gap so SnackBar Undo never reads a disposed ref.
    final controller = ref.read(skillGraphProvider.notifier);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final wasUnderstood = skill.isUnderstood;

    try {
      final result = await controller.toggleUnderstood(skill);
      if (!showFeedback || messenger == null) return;

      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text(_buildFeedbackMessage(result)),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              controller.toggleUnderstood(
                result.skill,
                forceValue: wasUnderstood,
              );
            },
          ),
        ),
      );
    } catch (_) {
      messenger?.hideCurrentSnackBar();
      messenger?.showSnackBar(
        const SnackBar(
          content: Text('Could not update skill status. Please try again.'),
        ),
      );
    }
  }

  String _buildFeedbackMessage(ToggleUnderstoodResult result) {
    final name = result.skill.name;

    if (result.skill.isUnderstood) {
      if (result.newlyUnlocked.isEmpty) {
        return '"$name" marked as understood.';
      }
      if (result.newlyUnlocked.length == 1) {
        return '"$name" understood • Unlocked "${result.newlyUnlocked.first.name}"!';
      }
      return '"$name" understood • Unlocked ${result.newlyUnlocked.length} skills!';
    }

    if (result.understoodDependents.isNotEmpty) {
      final count = result.understoodDependents.length;
      return '"$name" unmarked • $count dependent '
          '${count == 1 ? 'skill remains' : 'skills remain'} understood.';
    }

    return '"$name" marked as not understood.';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.skillColors;
    final scheme = context.colorScheme;
    final isUnderstood = skill.isUnderstood;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    if (_variant == _ToggleVariant.checkbox) {
      return Semantics(
        label: isUnderstood
            ? 'Mark ${skill.name} as not understood'
            : 'Mark ${skill.name} as understood',
        checked: isUnderstood,
        child: Checkbox(
          value: isUnderstood,
          onChanged: (_) => _handleToggle(context, ref),
        ),
      );
    }

    return Material(
      color: isUnderstood
          ? colors.understoodContainer
          : scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _handleToggle(context, ref),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              AnimatedSwitcher(
                duration: disableAnimations
                    ? Duration.zero
                    : const Duration(milliseconds: 180),
                transitionBuilder: (child, animation) => ScaleTransition(
                  scale: animation,
                  child: child,
                ),
                child: Icon(
                  isUnderstood
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  key: ValueKey(isUnderstood),
                  color: isUnderstood
                      ? colors.understood
                      : scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  isUnderstood ? 'Understood' : 'Mark as understood',
                  style: context.textTheme.labelLarge?.copyWith(
                    color: isUnderstood
                        ? colors.onUnderstoodContainer
                        : scheme.onSurface,
                  ),
                ),
              ),
              Switch(
                value: isUnderstood,
                activeThumbColor: colors.understood,
                onChanged: (_) => _handleToggle(context, ref),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
