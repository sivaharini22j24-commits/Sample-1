/// Represents a directed edge: [skillId] requires [prerequisiteId].
class PrerequisiteLink {
  const PrerequisiteLink({
    required this.skillId,
    required this.prerequisiteId,
    required this.createdAt,
  });

  /// The dependent skill that requires [prerequisiteId].
  final String skillId;

  /// The prerequisite skill that must be understood first.
  final String prerequisiteId;

  final DateTime createdAt;

  PrerequisiteLink copyWith({
    String? skillId,
    String? prerequisiteId,
    DateTime? createdAt,
  }) {
    return PrerequisiteLink(
      skillId: skillId ?? this.skillId,
      prerequisiteId: prerequisiteId ?? this.prerequisiteId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'skill_id': skillId,
      'prerequisite_id': prerequisiteId,
      'created_at': createdAt.toUtc().millisecondsSinceEpoch,
    };
  }

  factory PrerequisiteLink.fromMap(Map<String, Object?> map) {
    return PrerequisiteLink(
      skillId: map['skill_id']! as String,
      prerequisiteId: map['prerequisite_id']! as String,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        map['created_at']! as int,
        isUtc: true,
      ),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PrerequisiteLink &&
        other.skillId == skillId &&
        other.prerequisiteId == prerequisiteId &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hash(skillId, prerequisiteId, createdAt);

  @override
  String toString() {
    return 'PrerequisiteLink(skillId: $skillId, '
        'prerequisiteId: $prerequisiteId, '
        'createdAt: ${createdAt.toIso8601String()})';
  }
}
