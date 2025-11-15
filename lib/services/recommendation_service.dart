import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/book_recommendation.dart';
import '../models/book.dart';

/// ⭐ FREE FULL-BOOK RECOMMENDATION SERVICE
/// Uses Project Gutenberg (Gutendex API) – NO API KEY NEEDED.
class RecommendationService {
  static const String _baseUrl = 'https://gutendex.com/books/';

  /// Main recommendation function
  Future<List<BookRecommendation>> getPersonalizedRecommendations(
    List<Book> userBooks,
  ) async {
    try {
      // 1) If user has genres, recommend by genre
      final genres = userBooks
          .map((b) => b.genre?.trim().toLowerCase() ?? "")
          .where((g) => g.isNotEmpty)
          .toList();

      if (genres.isNotEmpty) {
        final genre = genres.first; // use first detected genre
        final list = await _searchBySubject(genre);
        if (list.isNotEmpty) return list;
      }

      // 2) If user has authors, recommend by author
      final authors = userBooks
          .map((b) => b.author.trim())
          .where((a) => a.isNotEmpty)
          .toList();

      if (authors.isNotEmpty) {
        final author = authors.first;
        final list = await _searchByAuthor(author);
        if (list.isNotEmpty) return list;
      }

      // 3) Fallback – popular free books
      return await _getPopularFreeBooks();
    } catch (e) {
      print("ERROR (RecommendationService): $e");
      return [];
    }
  }

  /// Search full free books by genre / subject
  Future<List<BookRecommendation>> _searchBySubject(String subject) async {
    final url = Uri.parse("$_baseUrl?search=$subject");

    final res = await http.get(url);
    if (res.statusCode != 200) return [];

    final data = json.decode(res.body);
    final results = data['results'] as List;

    return results
        .map((b) => BookRecommendation.fromGutenberg(
              b as Map<String, dynamic>,
              "Because you like $subject",
            ))
        .toList();
  }

  /// Search full free books by author name
  Future<List<BookRecommendation>> _searchByAuthor(String author) async {
    final url = Uri.parse("$_baseUrl?search=$author");

    final res = await http.get(url);
    if (res.statusCode != 200) return [];

    final data = json.decode(res.body);
    final results = data['results'] as List;

    return results
        .map((b) => BookRecommendation.fromGutenberg(
              b as Map<String, dynamic>,
              "Because you read $author",
            ))
        .toList();
  }

  /// Default: Popular full free books
  Future<List<BookRecommendation>> _getPopularFreeBooks() async {
    final url = Uri.parse("$_baseUrl");

    final res = await http.get(url);
    if (res.statusCode != 200) return [];

    final data = json.decode(res.body);
    final results = data['results'] as List;

    return results
        .map((b) => BookRecommendation.fromGutenberg(
              b as Map<String, dynamic>,
              "Popular Free Book",
            ))
        .toList();
  }
}
