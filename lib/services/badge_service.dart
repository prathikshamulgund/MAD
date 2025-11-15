import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/badge.dart';
import '../models/reading_stats.dart';
import '../models/reading_streak.dart';

class BadgeService {
  final _supabase = Supabase.instance.client;

  /// Get all badges earned by user
  Future<List<Badge>> getUserBadges(String userId) async {
    try {
      final response = await _supabase
          .from('badges')
          .select()
          .eq('user_id', userId)
          .order('earned_at', ascending: false);

      final badges = response as List<dynamic>;
      return badges.map((json) => Badge.fromJson(json)).toList();
    } catch (e) {
      print('Error getting user badges: $e');
      return [];
    }
  }

  /// Check and award new badges based on user activity
  Future<List<Badge>> checkAndAwardBadges(
    String userId,
    ReadingStats stats,
    ReadingStreak streak,
  ) async {
    List<Badge> newBadges = [];

    try {
      // Get existing badges
      final existingBadges = await getUserBadges(userId);
      final existingTypes = existingBadges.map((b) => b.type).toSet();

      // Check conditions and award badges
      
      // First Book Badge
      if (stats.totalBooksRead >= 1 && !existingTypes.contains(BadgeType.firstBook)) {
        final badge = await _awardBadge(userId, BadgeType.firstBook);
        if (badge != null) newBadges.add(badge);
      }

      // 7 Day Streak
      if (streak.currentStreak >= 7 && !existingTypes.contains(BadgeType.streak7)) {
        final badge = await _awardBadge(userId, BadgeType.streak7);
        if (badge != null) newBadges.add(badge);
      }

      // 30 Day Streak
      if (streak.currentStreak >= 30 && !existingTypes.contains(BadgeType.streak30)) {
        final badge = await _awardBadge(userId, BadgeType.streak30);
        if (badge != null) newBadges.add(badge);
      }

      // Bookworm 10
      if (stats.totalBooksRead >= 10 && !existingTypes.contains(BadgeType.bookworm10)) {
        final badge = await _awardBadge(userId, BadgeType.bookworm10);
        if (badge != null) newBadges.add(badge);
      }

      // Bookworm 50
      if (stats.totalBooksRead >= 50 && !existingTypes.contains(BadgeType.bookworm50)) {
        final badge = await _awardBadge(userId, BadgeType.bookworm50);
        if (badge != null) newBadges.add(badge);
      }

      // Genre Explorer (read 5 different genres)
      if (stats.genreBreakdown.length >= 5 && !existingTypes.contains(BadgeType.genreExplorer)) {
        final badge = await _awardBadge(userId, BadgeType.genreExplorer);
        if (badge != null) newBadges.add(badge);
      }

      return newBadges;
    } catch (e) {
      print('Error checking badges: $e');
      return [];
    }
  }

  /// Award a specific badge to user
  Future<Badge?> _awardBadge(String userId, BadgeType type) async {
    try {
      final response = await _supabase
          .from('badges')
          .insert({
            'user_id': userId,
            'badge_type': type.value,
          })
          .select()
          .single();

      return Badge.fromJson(response);
    } catch (e) {
      print('Error awarding badge: $e');
      return null;
    }
  }

  /// Mark badge as seen (remove "new" indicator)
  Future<void> markBadgeAsSeen(String badgeId) async {
    try {
      await _supabase
          .from('badges')
          .update({'is_new': false})
          .eq('id', badgeId);
    } catch (e) {
      print('Error marking badge as seen: $e');
    }
  }
}