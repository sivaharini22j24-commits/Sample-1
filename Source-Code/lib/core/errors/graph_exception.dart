/// Domain exceptions thrown by graph validation and repository operations.
sealed class GraphException implements Exception {
  const GraphException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

final class SkillNotFoundException extends GraphException {
  const SkillNotFoundException(this.skillId)
      : super('Skill not found: $skillId');

  final String skillId;
}

final class DuplicateSkillNameException extends GraphException {
  const DuplicateSkillNameException(this.name)
      : super('A skill named "$name" already exists.');

  final String name;
}

final class PrerequisiteLinkNotFoundException extends GraphException {
  const PrerequisiteLinkNotFoundException({
    required this.skillId,
    required this.prerequisiteId,
  }) : super('Prerequisite link not found: $skillId -> $prerequisiteId');

  final String skillId;
  final String prerequisiteId;
}

final class SelfLinkException extends GraphException {
  SelfLinkException(this.skillId, {String? skillName})
      : super(
          skillName == null
              ? 'A skill cannot be a prerequisite of itself.'
              : '"$skillName" cannot be a prerequisite of itself.',
        );

  final String skillId;
}

final class DuplicateLinkException extends GraphException {
  const DuplicateLinkException({
    required this.skillId,
    required this.prerequisiteId,
  }) : super('Prerequisite link already exists: $skillId -> $prerequisiteId');

  final String skillId;
  final String prerequisiteId;
}

final class CycleDetectedException extends GraphException {
  CycleDetectedException({
    required this.skillId,
    required this.prerequisiteId,
    required this.cyclePath,
    String? message,
  }) : super(
          message ??
              'Circular dependency detected: ${cyclePath.join(' → ')}.',
        );

  final String skillId;
  final String prerequisiteId;
  final List<String> cyclePath;
}
