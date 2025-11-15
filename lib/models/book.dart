import 'package:book_club_app/models/book_status.dart';

class Book {
  final String id;
  final String userId;

  final String title;
  final String author;

  final String? coverUrl;    // DB column
  final String? genre;

  final int totalPages;
  final int currentPage;

  final BookStatus status;

  final DateTime? startedDate;
  final DateTime? completedDate;

  final int? rating;
  final String? notes;

  final DateTime createdAt;

  // ⭐ NOT IN DATABASE (for UI only)
  final String? thumbnail;  // used by recommendations only
  final String? reason;     // used by recommendations only

  Book({
    required this.id,
    required this.userId,
    required this.title,
    required this.author,
    this.coverUrl,
    this.genre,
    required this.totalPages,
    this.currentPage = 0,
    this.status = BookStatus.wantToRead,
    this.startedDate,
    this.completedDate,
    this.rating,
    this.notes,
    required this.createdAt,
    this.thumbnail,
    this.reason,
  });

  // -------------------------------------------------------------
  // ⭐ FROM JSON (DB)
  // -------------------------------------------------------------
  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'].toString(),
      userId: json['user_id'].toString(),
      title: json['title'] ?? "",
      author: json['author'] ?? "",

      coverUrl: json['cover_url'],   // DB column
      genre: json['genre'],

      totalPages: json['total_pages'] is int
          ? json['total_pages']
          : int.tryParse("${json['total_pages']}") ?? 0,

      currentPage: json['current_page'] is int
          ? json['current_page']
          : int.tryParse("${json['current_page']}") ?? 0,

      status: BookStatus.fromString(json['status'] ?? "want_to_read"),

      startedDate: json['started_date'] != null
          ? DateTime.parse(json['started_date'])
          : null,

      completedDate: json['completed_date'] != null
          ? DateTime.parse(json['completed_date'])
          : null,

      rating: json['rating'],
      notes: json['notes'],

      createdAt: DateTime.parse(json['created_at']),

      // ⭐ Not stored in DB
      thumbnail: null,
      reason: null,
    );
  }

  // -------------------------------------------------------------
  // ⭐ TO JSON (DB)
  // -------------------------------------------------------------
  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'title': title,
      'author': author,
      'cover_url': coverUrl,
      'genre': genre,
      'total_pages': totalPages,
      'current_page': currentPage,
      'status': status.value,
      'started_date': startedDate?.toIso8601String(),
      'completed_date': completedDate?.toIso8601String(),
      'rating': rating,
      'notes': notes,
      // DO NOT SAVE thumbnail or reason to DB
    };
  }

  // -------------------------------------------------------------
  // ⭐ PROGRESS
  // -------------------------------------------------------------
  double get progress =>
      totalPages > 0 ? (currentPage / totalPages) * 100 : 0;

  // -------------------------------------------------------------
  // ⭐ COPYWITH
  // -------------------------------------------------------------
  Book copyWith({
    String? title,
    String? author,
    String? coverUrl,
    String? genre,
    int? totalPages,
    int? currentPage,
    BookStatus? status,
    DateTime? startedDate,
    DateTime? completedDate,
    int? rating,
    String? notes,
    String? thumbnail,
    String? reason,
  }) {
    return Book(
      id: id,
      userId: userId,
      title: title ?? this.title,
      author: author ?? this.author,
      coverUrl: coverUrl ?? this.coverUrl,
      genre: genre ?? this.genre,
      totalPages: totalPages ?? this.totalPages,
      currentPage: currentPage ?? this.currentPage,
      status: status ?? this.status,
      startedDate: startedDate ?? this.startedDate,
      completedDate: completedDate ?? this.completedDate,
      rating: rating ?? this.rating,
      notes: notes ?? this.notes,
      createdAt: createdAt,
      thumbnail: thumbnail ?? this.thumbnail,
      reason: reason ?? this.reason,
    );
  }
}
