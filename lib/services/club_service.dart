import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:book_club_app/models/club_post.dart';

class ClubService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Fetch all posts
  Future<List<ClubPost>> getAllPosts({String? currentUserId}) async {
    final response = await _supabase
        .from('club_posts')
        .select('*, profiles!club_posts_user_id_fkey(*)')
        .order('created_at', ascending: false);

    return (response as List)
        .map((json) => ClubPost.fromJson(json))
        .toList();
  }

  // Create a post
  Future<ClubPost> createPost({
    required String userId,
    required String content,
    String? bookId,
  }) async {
    final response = await _supabase
        .from('club_posts')
        .insert({
          'user_id': userId,
          'content': content,
          'book_id': bookId,
        })
        .select('*, profiles!club_posts_user_id_fkey(*)')
        .single();

    return ClubPost.fromJson(response);
  }

  // Delete post
  Future<void> deletePost(String postId) async {
    await _supabase.from('club_posts').delete().eq('id', postId);
  }

  // ❌ Likes removed (table does not exist)
  // ❌ Comments removed (table does not exist)
}
