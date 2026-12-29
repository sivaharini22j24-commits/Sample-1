import 'package:flutter/material.dart';

/// Derived learning state of a skill based on its own mastery and prerequisites.
enum SkillStatus {
  locked('Locked', Icons.lock_outline_rounded),
  ready('Ready', Icons.play_circle_outline_rounded),
  understood('Understood', Icons.check_circle_outline_rounded);

  const SkillStatus(this.label, this.icon);

  final String label;
  final IconData icon;
}
