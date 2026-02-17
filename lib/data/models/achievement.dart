class Achievement {
  const Achievement({
    this.id,
    required this.name,
    this.unlockedDate,
    this.icon,
  });

  final int? id;
  final String name;
  final String? unlockedDate;
  final String? icon;

  Achievement copyWith({
    int? id,
    String? name,
    String? unlockedDate,
    String? icon,
  }) {
    return Achievement(
      id: id ?? this.id,
      name: name ?? this.name,
      unlockedDate: unlockedDate ?? this.unlockedDate,
      icon: icon ?? this.icon,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'unlocked_date': unlockedDate,
      'icon': icon,
    };
  }

  static Achievement fromMap(Map<String, Object?> map) {
    return Achievement(
      id: map['id'] as int?,
      name: map['name'] as String,
      unlockedDate: map['unlocked_date'] as String?,
      icon: map['icon'] as String?,
    );
  }
}
