import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:book_club_app/models/book_recommendation.dart';
import 'package:book_club_app/services/recommendation_service.dart';
import 'package:book_club_app/providers/books_provider.dart';

/// ================= FREE FULL-BOOK RECOMMENDATION ENGINE =================
/// ✔ Uses Gutenberg API (FREE, NO API KEY)
/// ✔ Uses BOTH reading + completed books for better accuracy
/// ✔ Always returns at least popular free books (never empty)
/// ✔ Fully compatible with your Dashboard UI
final recommendationProvider =
    FutureProvider<List<BookRecommendation>>((ref) async {

  // 1️⃣ Get both reading + completed books
  final readingBooks = await ref.watch(readingBooksProvider.future);
  final completedBooks = await ref.watch(completedBooksProvider.future);

  // 2️⃣ Merge them
  final allUserBooks = [...readingBooks, ...completedBooks];

  // 3️⃣ Call FREE recommendation engine
  final service = RecommendationService();
  final recos = await service.getPersonalizedRecommendations(allUserBooks);

  return recos;
});
