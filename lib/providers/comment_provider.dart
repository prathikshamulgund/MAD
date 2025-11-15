// lib/providers/comment_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:book_club_app/models/comment.dart';

final supabase = Supabase.instance.client;

/// Fetch comments for a post
final postCommentsProvider =
    FutureProvider.family<List<Comment>, String>((ref, postId) async {
  final response = await supabase
      .from('comments')
      .select('*, profiles(*)')
      .eq('post_id', postId)
      .order('created_at', ascending: true);

  return (response as List<dynamic>)
      .map((e) => Comment.fromJson(e))
      .toList();
});
