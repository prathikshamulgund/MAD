// lib/providers/post_actions_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabase = Supabase.instance.client;

/// Toggle like for a post
final toggleLikeProvider =
    FutureProvider.family<void, Map<String, dynamic>>((ref, data) async {
  final postId = data['postId'];
  final userId = data['userId'];
  final isLiked = data['isLiked'];

  if (isLiked == true) {
    // unlike
    await supabase
        .from('likes')
        .delete()
        .eq('post_id', postId)
        .eq('user_id', userId);
  } else {
    // like
    await supabase.from('likes').insert({
      'post_id': postId,
      'user_id': userId,
      'created_at': DateTime.now().toIso8601String(),
    });
  }
});
