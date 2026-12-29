import 'package:flutter/material.dart';

/// Semantic colors for skill mastery states, difficulty badges, and map edges.
class SkillStatusColors extends ThemeExtension<SkillStatusColors> {
  const SkillStatusColors({
    required this.understood,
    required this.understoodContainer,
    required this.onUnderstoodContainer,
    required this.ready,
    required this.readyContainer,
    required this.onReadyContainer,
    required this.locked,
    required this.lockedContainer,
    required this.onLockedContainer,
    required this.beginner,
    required this.intermediate,
    required this.advanced,
    required this.edgeDefault,
    required this.edgeHighlighted,
  });

  final Color understood;
  final Color understoodContainer;
  final Color onUnderstoodContainer;

  final Color ready;
  final Color readyContainer;
  final Color onReadyContainer;

  final Color locked;
  final Color lockedContainer;
  final Color onLockedContainer;

  final Color beginner;
  final Color intermediate;
  final Color advanced;

  final Color edgeDefault;
  final Color edgeHighlighted;

  static const light = SkillStatusColors(
    understood: Color(0xFF1D7A4C),
    understoodContainer: Color(0xFFD6F3E3),
    onUnderstoodContainer: Color(0xFF0A3D24),
    ready: Color(0xFF3554A8),
    readyContainer: Color(0xFFDCE4FF),
    onReadyContainer: Color(0xFF102863),
    locked: Color(0xFF5E6B80),
    lockedContainer: Color(0xFFE6EAF2),
    onLockedContainer: Color(0xFF2E3748),
    beginner: Color(0xFF1D7A4C),
    intermediate: Color(0xFF9A6012),
    advanced: Color(0xFFB0443B),
    edgeDefault: Color(0xFFB8C3D6),
    edgeHighlighted: Color(0xFF3554A8),
  );

  static const dark = SkillStatusColors(
    understood: Color(0xFF6ED69D),
    understoodContainer: Color(0xFF16422C),
    onUnderstoodContainer: Color(0xFFCFF5DF),
    ready: Color(0xFFAFC2FF),
    readyContainer: Color(0xFF263F82),
    onReadyContainer: Color(0xFFDCE4FF),
    locked: Color(0xFF9AA7BD),
    lockedContainer: Color(0xFF273041),
    onLockedContainer: Color(0xFFD9E0EC),
    beginner: Color(0xFF6ED69D),
    intermediate: Color(0xFFF4C46B),
    advanced: Color(0xFFF2958D),
    edgeDefault: Color(0xFF39445A),
    edgeHighlighted: Color(0xFFAFC2FF),
  );

  @override
  SkillStatusColors copyWith({
    Color? understood,
    Color? understoodContainer,
    Color? onUnderstoodContainer,
    Color? ready,
    Color? readyContainer,
    Color? onReadyContainer,
    Color? locked,
    Color? lockedContainer,
    Color? onLockedContainer,
    Color? beginner,
    Color? intermediate,
    Color? advanced,
    Color? edgeDefault,
    Color? edgeHighlighted,
  }) {
    return SkillStatusColors(
      understood: understood ?? this.understood,
      understoodContainer: understoodContainer ?? this.understoodContainer,
      onUnderstoodContainer:
          onUnderstoodContainer ?? this.onUnderstoodContainer,
      ready: ready ?? this.ready,
      readyContainer: readyContainer ?? this.readyContainer,
      onReadyContainer: onReadyContainer ?? this.onReadyContainer,
      locked: locked ?? this.locked,
      lockedContainer: lockedContainer ?? this.lockedContainer,
      onLockedContainer: onLockedContainer ?? this.onLockedContainer,
      beginner: beginner ?? this.beginner,
      intermediate: intermediate ?? this.intermediate,
      advanced: advanced ?? this.advanced,
      edgeDefault: edgeDefault ?? this.edgeDefault,
      edgeHighlighted: edgeHighlighted ?? this.edgeHighlighted,
    );
  }

  @override
  SkillStatusColors lerp(ThemeExtension<SkillStatusColors>? other, double t) {
    if (other is! SkillStatusColors) return this;
    return SkillStatusColors(
      understood: Color.lerp(understood, other.understood, t)!,
      understoodContainer:
          Color.lerp(understoodContainer, other.understoodContainer, t)!,
      onUnderstoodContainer:
          Color.lerp(onUnderstoodContainer, other.onUnderstoodContainer, t)!,
      ready: Color.lerp(ready, other.ready, t)!,
      readyContainer: Color.lerp(readyContainer, other.readyContainer, t)!,
      onReadyContainer:
          Color.lerp(onReadyContainer, other.onReadyContainer, t)!,
      locked: Color.lerp(locked, other.locked, t)!,
      lockedContainer: Color.lerp(lockedContainer, other.lockedContainer, t)!,
      onLockedContainer:
          Color.lerp(onLockedContainer, other.onLockedContainer, t)!,
      beginner: Color.lerp(beginner, other.beginner, t)!,
      intermediate: Color.lerp(intermediate, other.intermediate, t)!,
      advanced: Color.lerp(advanced, other.advanced, t)!,
      edgeDefault: Color.lerp(edgeDefault, other.edgeDefault, t)!,
      edgeHighlighted: Color.lerp(edgeHighlighted, other.edgeHighlighted, t)!,
    );
  }
}

/// Convenience getters for accessing theme tokens concisely in widgets.
extension SkillThemeContext on BuildContext {
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;
  SkillStatusColors get skillColors =>
      Theme.of(this).extension<SkillStatusColors>()!;
}
