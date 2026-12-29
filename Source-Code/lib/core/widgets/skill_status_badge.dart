import 'package:flutter/material.dart';
import 'package:skill_prerequisite_map/core/theme/skill_status_colors.dart';
import 'package:skill_prerequisite_map/features/graph/domain/entities/skill_status.dart';

/// Single source of truth for displaying a skill's Locked / Ready / Understood badge.
class SkillStatusBadge extends StatelessWidget {
  const SkillStatusBadge({
    required this.status,
    this.missingPrerequisiteCount = 0,
    this.showIcon = true,
    super.key,
  });

  final SkillStatus status;
  final int missingPrerequisiteCount;
  final bool showIcon;

  @override
  Widget build(BuildContext context) {
    final colors = context.skillColors;
    final (bg, fg) = switch (status) {
      SkillStatus.understood => (
          colors.understoodContainer,
          colors.onUnderstoodContainer,
        ),
      SkillStatus.ready => (
          colors.readyContainer,
          colors.onReadyContainer,
        ),
      SkillStatus.locked => (
          colors.lockedContainer,
          colors.onLockedContainer,
        ),
    };

    final displayLabel =
        status == SkillStatus.locked && missingPrerequisiteCount > 0
            ? 'Locked · $missingPrerequisiteCount'
            : status.label;

    final tooltipMessage = switch (status) {
      SkillStatus.understood => 'Marked as understood',
      SkillStatus.ready => 'All prerequisites understood — ready to learn',
      SkillStatus.locked => missingPrerequisiteCount == 1
          ? 'Locked: 1 prerequisite remaining'
          : missingPrerequisiteCount > 1
              ? 'Locked: $missingPrerequisiteCount prerequisites remaining'
              : 'Locked: complete prerequisites first',
    };

    return Tooltip(
      message: tooltipMessage,
      child: Semantics(
        label: tooltipMessage,
        excludeSemantics: true,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showIcon) ...[
                Icon(status.icon, size: 13, color: fg),
                const SizedBox(width: 4),
              ],
              Text(
                displayLabel,
                style: context.textTheme.labelMedium?.copyWith(color: fg),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
