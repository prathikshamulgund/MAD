import 'package:book_club_app/models/book.dart';
import 'package:book_club_app/models/book_status.dart';

class BookRecommendation {
  final String title;
  final String author;

  final String? coverUrl;
  final String? isbn;
  final String? description;

  final List<String> categories;
  final double? averageRating;

  /// ⭐ Must be nullable to avoid dead_null_aware_expression errors
  final String? reason;

  final String? previewLink;
  final String? infoLink;

  /// ⭐ Full free online HTML book (Gutenberg)
  final String? fullBookUrl;

  /// ⭐ EPUB / PDF download link
  final String? downloadLink;

  BookRecommendation({
    required this.title,
    required this.author,
    this.coverUrl,
    this.isbn,
    this.description,
    required this.categories,
    this.averageRating,
    this.reason,
    this.previewLink,
    this.infoLink,
    this.fullBookUrl,
    this.downloadLink,
  });

  // ------------------------------------------------------------
  // ⭐ GOOGLE BOOKS PARSER
  // ------------------------------------------------------------
  factory BookRecommendation.fromGoogleBooks(
    Map<String, dynamic> json,
    String reason,
  ) {
    final volumeInfo = (json['volumeInfo'] ?? {}) as Map<String, dynamic>;
    final imageLinks = volumeInfo['imageLinks'] as Map<String, dynamic>?;

    return BookRecommendation(
      title: volumeInfo['title'] ?? 'Unknown Title',

      author: ((volumeInfo['authors'] as List?)?.isNotEmpty ?? false)
          ? volumeInfo['authors'][0]
          : 'Unknown',

      coverUrl: imageLinks?['thumbnail'] ?? imageLinks?['smallThumbnail'],
      isbn: _extractIsbn(volumeInfo['industryIdentifiers']),

      description: volumeInfo['description'] ?? "No description available.",

      categories:
          (volumeInfo['categories'] as List?)?.map((e) => e.toString()).toList() ??
              [],

      averageRating: (volumeInfo['averageRating'] as num?)?.toDouble(),

      reason: reason,

      previewLink: volumeInfo['previewLink'],
      infoLink: volumeInfo['infoLink'],

      fullBookUrl: null,
      downloadLink: null,
    );
  }

  // ------------------------------------------------------------
  // ⭐ GUTENBERG PARSER (FULL FREE BOOKS)
  // ------------------------------------------------------------
  factory BookRecommendation.fromGutenberg(
    Map<String, dynamic> json,
    String reason,
  ) {
    final formats = (json['formats'] ?? {}) as Map<String, dynamic>;
    final authors = json['authors'] as List<dynamic>?;

    return BookRecommendation(
      title: json['title'] ?? "Untitled",

      author: (authors != null && authors.isNotEmpty)
          ? (authors[0]['name'] ?? "Unknown")
          : "Unknown",

      coverUrl: formats['image/jpeg'],

      isbn: null,

      description: ((json['subjects'] ?? []) as List).isNotEmpty
          ? json['subjects'][0].toString()
          : "A full free book from Project Gutenberg.",

      categories: ((json['subjects'] ?? []) as List)
          .map((e) => e.toString())
          .toList(),

      averageRating: null,

      reason: reason,

      fullBookUrl: formats['text/html'] ??
          formats['text/plain'] ??
          formats['application/pdf'],

      downloadLink: formats['application/epub+zip'] ??
          formats['application/pdf'] ??
          formats['text/plain'],

      previewLink: null,
      infoLink: null,
    );
  }

  // Extract ISBN_13 if present
  static String? _extractIsbn(dynamic identifiers) {
    if (identifiers == null) return null;

    for (var id in identifiers) {
      if (id is Map && id['type'] == 'ISBN_13') {
        return id['identifier'] as String?;
      }
    }
    return null;
  }

  String? get thumbnail => coverUrl;

  // ------------------------------------------------------------
  // ⭐ Convert Recommendation → Book Model
  // ------------------------------------------------------------
  Book toBook() {
    return Book(
      id: "reco_${DateTime.now().millisecondsSinceEpoch}",
      userId: "0",
      title: title,
      author: author,
      coverUrl: coverUrl,
      genre: categories.isNotEmpty ? categories.first : null,
      totalPages: 0,
      currentPage: 0,
      status: BookStatus.wantToRead,
      startedDate: null,
      completedDate: null,
      rating: null,
      notes: description,
      createdAt: DateTime.now(),

      thumbnail: coverUrl,
      reason: reason,
    );
  }
}
