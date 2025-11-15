import 'package:book_club_app/models/user_profile.dart';

class Comment {
  final String id;
  final String content;
  final DateTime createdAt;
  final UserProfile? userProfile;

  Comment({
    required this.id,
    required this.content,
    required this.createdAt,
    this.userProfile,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'],
      content: json['content'] ?? "",
      createdAt: DateTime.parse(json['created_at']),
      userProfile: json['profiles'] != null
          ? UserProfile.fromJson(json['profiles'])
          : null,
    );
  }
}
