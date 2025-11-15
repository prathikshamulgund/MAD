class ReadingStats {
  final int totalBooksRead;
  final int totalPagesRead;
  final int booksInProgress;
  final Map<String, int> genreBreakdown;
  final double averageRating;
  final int readingStreak;

  ReadingStats({
    required this.totalBooksRead,
    required this.totalPagesRead,
    required this.booksInProgress,
    required this.genreBreakdown,
    required this.averageRating,
    required this.readingStreak,
  });

  factory ReadingStats.empty() {
    return ReadingStats(
      totalBooksRead: 0,
      totalPagesRead: 0,
      booksInProgress: 0,
      genreBreakdown: {},
      averageRating: 0.0,
      readingStreak: 0,
    );
  }
}