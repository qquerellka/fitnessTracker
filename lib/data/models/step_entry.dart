class StepEntry {
  const StepEntry({
    this.id,
    required this.date,
    required this.count,
    this.goal = 10000,
    this.syncStatus = false,
  });

  final int? id;
  final String date;
  final int count;
  final int goal;
  final bool syncStatus;

  StepEntry copyWith({
    int? id,
    String? date,
    int? count,
    int? goal,
    bool? syncStatus,
  }) {
    return StepEntry(
      id: id ?? this.id,
      date: date ?? this.date,
      count: count ?? this.count,
      goal: goal ?? this.goal,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'date': date,
      'count': count,
      'goal': goal,
      'sync_status': syncStatus ? 1 : 0,
    };
  }

  static StepEntry fromMap(Map<String, Object?> map) {
    return StepEntry(
      id: map['id'] as int?,
      date: map['date'] as String,
      count: map['count'] as int,
      goal: map['goal'] as int? ?? 10000,
      syncStatus: (map['sync_status'] as int? ?? 0) == 1,
    );
  }
}
