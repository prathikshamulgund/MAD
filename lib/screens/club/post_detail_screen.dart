import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:book_club_app/models/club_post.dart';
import 'package:book_club_app/providers/auth_provider.dart';
import 'package:book_club_app/providers/posts_provider.dart';
import 'package:book_club_app/providers/comment_provider.dart';
import 'package:book_club_app/providers/post_actions_provider.dart';

import 'package:supabase_flutter/supabase_flutter.dart' as db;

import 'package:book_club_app/utils/constants.dart';
import 'package:book_club_app/utils/helpers.dart';

class PostDetailScreen extends ConsumerStatefulWidget {
  final ClubPost post;

  const PostDetailScreen({super.key, required this.post});

  @override
  ConsumerState<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends ConsumerState<PostDetailScreen> {
  final _commentController = TextEditingController();
  bool _isCommenting = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _addComment() async {
    final content = _commentController.text.trim();
    if (content.isEmpty) return;

    final user = ref.read(currentUserProvider).value;
    if (user == null) return;

    setState(() => _isCommenting = true);

    try {
      await db.Supabase.instance.client.from('comments').insert({
        'post_id': widget.post.id,
        'user_id': user.id,
        'content': content,
        'created_at': DateTime.now().toIso8601String(),
      });

      _commentController.clear();

      ref.invalidate(postCommentsProvider(widget.post.id));
      ref.invalidate(postsProvider);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error: $e")));
    }

    setState(() => _isCommenting = false);
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).value;
    final commentsAsync = ref.watch(postCommentsProvider(widget.post.id));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Post Details"),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // MAIN POST
                  Container(
                    padding: const EdgeInsets.all(16),
                    color: Colors.white,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // User & Time
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundImage: widget.post.userProfile != null &&
                                      widget.post.userProfile!.avatarUrl != null
                                  ? CachedNetworkImageProvider(
                                      widget.post.userProfile!.avatarUrl!)
                                  : null,
                              child:
                                  widget.post.userProfile == null ||
                                          widget.post.userProfile!.avatarUrl ==
                                              null
                                      ? Text(
                                          widget.post.userProfile?.username
                                                  .substring(0, 1)
                                                  .toUpperCase() ??
                                              "U",
                                        )
                                      : null,
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.post.userProfile?.username ?? "Unknown",
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  Helpers.getRelativeTime(widget.post.createdAt),
                                  style: const TextStyle(
                                      color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),
                        Text(
                          widget.post.content,
                          style: const TextStyle(fontSize: 15),
                        ),
                        const SizedBox(height: 16),

                        // LIKE BUTTON
                        Row(
                          children: [
                            InkWell(
                              onTap: user == null
                                  ? null
                                  : () async {
                                      await ref
                                          .read(toggleLikeProvider({
                                            'postId': widget.post.id,
                                            'userId': user.id,
                                            'isLiked': widget.post.isLiked ??
                                                false
                                          }).future);
                                      ref.invalidate(postsProvider);
                                    },
                              child: Icon(
                                widget.post.isLiked == true
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: widget.post.isLiked == true
                                    ? Colors.red
                                    : Colors.grey,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text("${widget.post.likesCount} likes"),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // COMMENTS
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.all(16),
                    child: commentsAsync.when(
                      data: (comments) {
                        if (comments.isEmpty) {
                          return const Text(
                            "No comments yet.",
                            style: TextStyle(color: AppColors.textSecondary),
                          );
                        }

                        return Column(
                          children: comments.map((c) {
                            return ListTile(
                              leading: CircleAvatar(
                                backgroundImage: c.userProfile != null &&
                                        c.userProfile!.avatarUrl != null
                                    ? CachedNetworkImageProvider(
                                        c.userProfile!.avatarUrl!)
                                    : null,
                                child: c.userProfile == null ||
                                        c.userProfile!.avatarUrl == null
                                    ? Text(
                                        c.userProfile?.username
                                                .substring(0, 1)
                                                .toUpperCase() ??
                                            "U",
                                      )
                                    : null,
                              ),
                              title: Text(c.userProfile?.username ?? "User"),
                              subtitle: Text(c.content),
                              trailing: Text(
                                Helpers.getRelativeTime(c.createdAt),
                                style: const TextStyle(fontSize: 12),
                              ),
                            );
                          }).toList(),
                        );
                      },
                      loading: () => const Padding(
                        padding: EdgeInsets.all(20),
                        child: CircularProgressIndicator(),
                      ),
                      error: (err, _) => Text("Error: $err"),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // COMMENT INPUT
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _commentController,
                    decoration:
                        const InputDecoration(hintText: "Write a comment..."),
                  ),
                ),
                IconButton(
                  icon: _isCommenting
                      ? const CircularProgressIndicator()
                      : const Icon(Icons.send, color: AppColors.primary),
                  onPressed: _isCommenting ? null : _addComment,
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}
