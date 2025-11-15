import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:book_club_app/models/comment.dart';

final supabase = Supabase.instance.client;

class ClubService {
  /// Add a comment
  Future<void> addComment({
    required String postId,
    required String userId,
    required String content,
  }) async {
    await supabase.from('comments').insert({
      'post_id': postId,
      'user_id': userId,
      'content': content,
    });
  }

  /// Load comments joined with user profile
  Future<List<Comment>> getComments(String postId) async {
    final res = await supabase
        .from('comments_with_profiles')
        .select()
        .eq('post_id', postId)
        .order('created_at', ascending: true);

    return (res as List)
        .map((e) => Comment.fromJson(e))
        .toList();
  }
}

final clubServiceProvider = Provider<ClubService>((ref) {
  return ClubService();
});
