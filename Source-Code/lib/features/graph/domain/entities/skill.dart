/// Represents the learning difficulty of a [Skill].
enum SkillDifficulty {
  beginner('Beginner', 1),
  intermediate('Intermediate', 2),
  advanced('Advanced', 3);

  const SkillDifficulty(this.label, this.rank);

  final String label;

  /// Numeric ordering useful for sorting skills by complexity.
  final int rank;

  /// Parses a stored string value safely, falling back to [beginner].
  static SkillDifficulty fromStorage(String? value) {
    return SkillDifficulty.values.firstWhere(
      (d) => d.name == value,
      orElse: () => SkillDifficulty.beginner,
    );
  }
}

/// Core domain entity representing a learnable skill node in the DAG.
class Skill {
  const Skill({
    required this.id,
    required this.name,
    this.description,
    this.category,
    this.difficulty = SkillDifficulty.beginner,
    this.isUnderstood = false,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String? description;
  final String? category;
  final SkillDifficulty difficulty;
  final bool isUnderstood;
  final DateTime createdAt;

  // Sentinel so copyWith can distinguish "not passed" from explicit `null`.
  static const Object _unset = Object();

  Skill copyWith({
    String? id,
    String? name,
    Object? description = _unset,
    Object? category = _unset,
    SkillDifficulty? difficulty,
    bool? isUnderstood,
    DateTime? createdAt,
  }) {
    return Skill(
      id: id ?? this.id,
      name: name ?? this.name,
      description: identical(description, _unset)
          ? this.description
          : description as String?,
      category:
          identical(category, _unset) ? this.category : category as String?,
      difficulty: difficulty ?? this.difficulty,
      isUnderstood: isUnderstood ?? this.isUnderstood,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Serializes this skill to a SQLite (`sqflite`) row map.
  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'difficulty': difficulty.name,
      'is_understood': isUnderstood ? 1 : 0,
      'created_at': createdAt.toUtc().millisecondsSinceEpoch,
    };
  }

  /// Reconstructs a [Skill] from a SQLite (`sqflite`) row map.
  factory Skill.fromMap(Map<String, Object?> map) {
    return Skill(
      id: map['id']! as String,
      name: map['name']! as String,
      description: map['description'] as String?,
      category: map['category'] as String?,
      difficulty: SkillDifficulty.fromStorage(map['difficulty'] as String?),
      isUnderstood: (map['is_understood'] as int? ?? 0) == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        map['created_at']! as int,
        isUtc: true,
      ),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Skill &&
        other.id == id &&
        other.name == name &&
        other.description == description &&
        other.category == category &&
        other.difficulty == difficulty &&
        other.isUnderstood == isUnderstood &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hash(
        id,
        name,
        description,
        category,
        difficulty,
        isUnderstood,
        createdAt,
      );

  @override
  String toString() {
    return 'Skill(id: $id, name: $name, category: $category, '
        'difficulty: ${difficulty.name}, isUnderstood: $isUnderstood, '
        'createdAt: ${createdAt.toIso8601String()})';
  }
}
