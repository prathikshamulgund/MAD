import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:book_club_app/providers/books_provider.dart';
import 'package:book_club_app/models/book_status.dart';

final readingStatsProvider = FutureProvider<Map<String, int>>((ref) async {
  final books = await ref.watch(allBooksProvider.future);

  int totalBooks = books.length;
  int reading = books.where((b) => b.status == BookStatus.reading).length;
  int completed = books.where((b) => b.status == BookStatus.completed).length;

  int totalPagesRead = 0;
  for (final b in books) {
    // b.currentPage is non-nullable int?  --> If nullable, keep ?? 0
    totalPagesRead += b.currentPage ?? 0;
  }

  return {
    'total_books': totalBooks,
    'reading': reading,
    'completed': completed,
    'total_pages_read': totalPagesRead,
  };
});
