class BookNote {
  final String id;
  final String userId;
  final String bookId;
  final String noteText;
  final int? pageNumber;
  final DateTime createdAt;

  BookNote({
    required this.id,
    required this.userId,
    required this.bookId,
    required this.noteText,
    this.pageNumber,
    required this.createdAt,
  });

  factory BookNote.fromJson(Map<String, dynamic> json) {
    return BookNote(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      bookId: json['book_id'] as String,
      noteText: json['note_text'] as String,
      pageNumber: json['page_number'] as int?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'book_id': bookId,
      'note_text': noteText,
      'page_number': pageNumber,
    };
  }
}