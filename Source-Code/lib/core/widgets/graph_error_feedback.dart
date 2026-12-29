import 'package:flutter/material.dart';
import 'package:skill_prerequisite_map/core/errors/graph_exception.dart';
import 'package:skill_prerequisite_map/core/theme/skill_status_colors.dart';

/// Displays clear, actionable feedback when a prerequisite link is rejected.
Future<void> showGraphErrorFeedback(
  BuildContext context,
  GraphException error,
) async {
  switch (error) {
    case SelfLinkException():
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: Icon(
            Icons.block_rounded,
            color: dialogContext.colorScheme.error,
          ),
          title: const Text('Self-Link Not Allowed'),
          content: Text(error.message),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Got it'),
            ),
          ],
        ),
      );
    case CycleDetectedException():
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: Icon(
            Icons.loop_rounded,
            color: dialogContext.colorScheme.error,
          ),
          title: const Text('Circular Dependency Detected'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Adding this link would create a loop in your learning order:',
                style: dialogContext.textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: dialogContext.colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  error.cyclePath.join(' → '),
                  style: dialogContext.textTheme.labelLarge?.copyWith(
                    color: dialogContext.colorScheme.onErrorContainer,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Got it'),
            ),
          ],
        ),
      );
    case DuplicateLinkException() ||
          DuplicateSkillNameException() ||
          SkillNotFoundException() ||
          PrerequisiteLinkNotFoundException():
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
  }
}
