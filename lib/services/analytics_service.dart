import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/reading_stats.dart';
import '../models/reading_streak.dart';

class AnalyticsService {
  final _supabase = Supabase.instance.client;

  /// Get comprehensive reading statistics
  Future<ReadingStats> getReadingStats(String userId) async {
    try {
      // Get all books for the user
      final booksResponse = await _supabase
          .from('books')
          .select()
          .eq('user_id', userId);

      final books = booksResponse as List<dynamic>;

      // Calculate stats
      final completedBooks = books.where((b) => b['status'] == 'completed').toList();
      final inProgressBooks = books.where((b) => b['status'] == 'reading').toList();

      // Total pages read
      int totalPages = 0;
      for (var book in completedBooks) {
        totalPages += (book['total_pages'] as int?) ?? 0;
      }

      // Genre breakdown
      Map<String, int> genreMap = {};
      for (var book in books) {
        final genre = book['genre'] as String?;
        if (genre != null && genre.isNotEmpty) {
          genreMap[genre] = (genreMap[genre] ?? 0) + 1;
        }
      }

      // Average rating
      final ratings = completedBooks
          .map((b) => b['rating'] as int?)
          .where((r) => r != null)
          .cast<int>()
          .toList();
      final avgRating = ratings.isEmpty
          ? 0.0
          : ratings.reduce((a, b) => a + b) / ratings.length;

      // Get current streak
      final streak = await getReadingStreak(userId);

      return ReadingStats(
        totalBooksRead: completedBooks.length,
        totalPagesRead: totalPages,
        booksInProgress: inProgressBooks.length,
        genreBreakdown: genreMap,
        averageRating: avgRating,
        readingStreak: streak.currentStreak,
      );
    } catch (e) {
      print('Error getting reading stats: $e');
      return ReadingStats.empty();
    }
  }

  /// Get reading streak information
  Future<ReadingStreak> getReadingStreak(String userId) async {
    try {
      final response = await _supabase
          .from('reading_sessions')
          .select()
          .eq('user_id', userId)
          .order('session_date', ascending: false);

      final sessions = response as List<dynamic>;

      if (sessions.isEmpty) {
        return ReadingStreak(
          currentStreak: 0,
          longestStreak: 0,
          readDates: [],
        );
      }

      // Parse dates
      List<DateTime> readDates = sessions
          .map((s) => DateTime.parse(s['session_date'] as String))
          .toList();

      // Calculate current streak
      int currentStreak = 0;
      DateTime today = DateTime.now();
      DateTime checkDate = DateTime(today.year, today.month, today.day);

      for (var date in readDates) {
        DateTime sessionDate = DateTime(date.year, date.month, date.day);
        if (sessionDate.isAtSameMomentAs(checkDate)) {
          currentStreak++;
          checkDate = checkDate.subtract(const Duration(days: 1));
        } else if (sessionDate.isBefore(checkDate)) {
          break;
        }
      }

      // Calculate longest streak
      int longestStreak = 0;
      int tempStreak = 1;
      for (int i = 0; i < readDates.length - 1; i++) {
        final diff = readDates[i].difference(readDates[i + 1]).inDays;
        if (diff == 1) {
          tempStreak++;
          if (tempStreak > longestStreak) longestStreak = tempStreak;
        } else {
          tempStreak = 1;
        }
      }
      if (tempStreak > longestStreak) longestStreak = tempStreak;

      return ReadingStreak(
        currentStreak: currentStreak,
        longestStreak: longestStreak,
        lastReadDate: readDates.first,
        readDates: readDates,
      );
    } catch (e) {
      print('Error getting reading streak: $e');
      return ReadingStreak(
        currentStreak: 0,
        longestStreak: 0,
        readDates: [],
      );
    }
  }

  /// Log a reading session (call this when user updates progress)
  Future<void> logReadingSession(String userId, int pagesRead) async {
    try {
      final today = DateTime.now();
      final dateStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

      // Upsert reading session
      await _supabase.from('reading_sessions').upsert({
        'user_id': userId,
        'session_date': dateStr,
        'pages_read': pagesRead,
      });
    } catch (e) {
      print('Error logging reading session: $e');
    }
  }

  /// Get reading activity for a specific time period
  Future<Map<String, int>> getReadingActivity(String userId, {int days = 30}) async {
    try {
      final startDate = DateTime.now().subtract(Duration(days: days));
      final response = await _supabase
          .from('reading_sessions')
          .select()
          .eq('user_id', userId)
          .gte('session_date', startDate.toIso8601String());

      final sessions = response as List<dynamic>;
      Map<String, int> activityMap = {};

      for (var session in sessions) {
        final date = session['session_date'] as String;
        final pages = session['pages_read'] as int? ?? 0;
        activityMap[date] = (activityMap[date] ?? 0) + pages;
      }

      return activityMap;
    } catch (e) {
      print('Error getting reading activity: $e');
      return {};
    }
  }
}