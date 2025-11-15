class ReadingStreak {
  final int currentStreak;
  final int longestStreak;
  final DateTime? lastReadDate;
  final List<DateTime> readDates;

  ReadingStreak({
    required this.currentStreak,
    required this.longestStreak,
    this.lastReadDate,
    required this.readDates,
  });

  factory ReadingStreak.fromJson(Map<String, dynamic> json) {
    return ReadingStreak(
      currentStreak: json['current_streak'] as int? ?? 0,
      longestStreak: json['longest_streak'] as int? ?? 0,
      lastReadDate: json['last_read_date'] != null
          ? DateTime.parse(json['last_read_date'])
          : null,
      readDates: (json['read_dates'] as List<dynamic>?)
              ?.map((date) => DateTime.parse(date as String))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'current_streak': currentStreak,
      'longest_streak': longestStreak,
      'last_read_date': lastReadDate?.toIso8601String(),
      'read_dates': readDates.map((date) => date.toIso8601String()).toList(),
    };
  }

  bool get isActiveToday {
    if (lastReadDate == null) return false;
    final today = DateTime.now();
    return lastReadDate!.year == today.year &&
        lastReadDate!.month == today.month &&
        lastReadDate!.day == today.day;
  }
}