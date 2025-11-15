import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:book_club_app/models/club_post.dart';
import 'package:book_club_app/providers/auth_provider.dart';

final supabase = Supabase.instance.client;

/// ======================================================
/// FETCH POSTS
/// ======================================================
final postsProvider = FutureProvider<List<ClubPost>>((ref) async {
  final response = await supabase
      .from('club_posts')                      // ✅ FIXED
      .select('*, profiles(*)')                // join with profiles table
      .order('created_at', ascending: false);

  return (response as List<dynamic>)
      .map((json) => ClubPost.fromJson(json))
      .toList();
});

/// ======================================================
/// CREATE POST
/// ======================================================
final createPostProvider =
    FutureProvider.family<void, String>((ref, content) async {
  final userAsync = ref.read(currentUserProvider);
  final user = userAsync.value;

  if (user == null) return;

  await supabase.from('club_posts').insert({   // ✅ FIXED
    'user_id': user.id,
    'content': content,
    'created_at': DateTime.now().toIso8601String(),
  });

  ref.invalidate(postsProvider);
});

/// ======================================================
/// DELETE POST
/// ======================================================
final deletePostProvider =
    FutureProvider.family<void, String>((ref, postId) async {
  await supabase
      .from('club_posts')                      // ✅ FIXED
      .delete()
      .eq('id', postId);

  ref.invalidate(postsProvider);
});
