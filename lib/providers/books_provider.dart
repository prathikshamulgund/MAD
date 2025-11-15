import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:book_club_app/models/book.dart';
import 'package:book_club_app/models/book_status.dart';
import 'package:book_club_app/providers/auth_provider.dart';

final supabase = Supabase.instance.client;

/// =================================================
/// USER HELPER
/// =================================================
User? _getUser(AsyncValue<User?> userAsync) {
  return userAsync.value;
}

/// =================================================
/// ADD BOOK PROVIDER
/// =================================================
class AddBookNotifier extends StateNotifier<AsyncValue<void>> {
  AddBookNotifier(this.ref) : super(const AsyncValue.data(null));

  final Ref ref;

  Future<void> addBook({
    required String title,
    required String author,
    required int pages,
    required int currentPage,
    required String description,
    required String thumbnail,
    required String status,
  }) async {
    final user = ref.read(currentUserProvider).value;
    if (user == null) return;

    state = const AsyncValue.loading();

    try {
      await supabase.from('books').insert({
        'user_id': user.id,
        'title': title,
        'author': author,
        'total_pages': pages,
        'current_page': currentPage,
        'notes': description,
        'cover_url': thumbnail,
        'status': status,
        'created_at': DateTime.now().toIso8601String(),
      });

      state = const AsyncValue.data(null);

      /// Invalidate all book-related providers
      ref.invalidate(userBooksProvider);
      ref.invalidate(readingBooksProvider);
      ref.invalidate(completedBooksProvider);
      ref.invalidate(allBooksProvider);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final addBookProvider =
    StateNotifierProvider<AddBookNotifier, AsyncValue<void>>(
  (ref) => AddBookNotifier(ref),
);

/// =================================================
/// FETCH ALL BOOKS FOR USER
/// =================================================
final userBooksProvider = FutureProvider<List<Book>>((ref) async {
  final user = _getUser(ref.watch(currentUserProvider));
  if (user == null) return [];

  final response = await supabase
      .from('books')
      .select()
      .eq('user_id', user.id)
      .order('created_at', ascending: false);

  return (response as List).map((e) => Book.fromJson(e)).toList();
});

/// =================================================
/// FETCH BOOKS WITH status == reading
/// =================================================
final readingBooksProvider = FutureProvider<List<Book>>((ref) async {
  final user = _getUser(ref.watch(currentUserProvider));
  if (user == null) return [];

  final response = await supabase
      .from('books')
      .select()
      .eq('user_id', user.id)
      .eq('status', BookStatus.reading.name)
      .order('created_at', ascending: false);

  return (response as List).map((e) => Book.fromJson(e)).toList();
});

/// =================================================
/// FETCH COMPLETED BOOKS
/// =================================================
final completedBooksProvider = FutureProvider<List<Book>>((ref) async {
  final user = _getUser(ref.watch(currentUserProvider));
  if (user == null) return [];

  final response = await supabase
      .from('books')
      .select()
      .eq('user_id', user.id)
      .eq('status', BookStatus.completed.name)
      .order('created_at', ascending: false);

  return (response as List).map((e) => Book.fromJson(e)).toList();
});

/// =================================================
/// FETCH ALL BOOKS (raw)
/// =================================================
final allBooksProvider = FutureProvider<List<Book>>((ref) async {
  final user = _getUser(ref.watch(currentUserProvider));
  if (user == null) return [];

  final response =
      await supabase.from('books').select().eq('user_id', user.id);

  return (response as List).map((e) => Book.fromJson(e)).toList();
});

/// =================================================
/// READING STATS
/// Requires Supabase RPC: get_reading_stats(uid)
/// =================================================
final readingStatsProvider =
    FutureProvider<Map<String, dynamic>>((ref) async {
  final user = _getUser(ref.watch(currentUserProvider));
  if (user == null) return {};

  final response =
      await supabase.rpc('get_reading_stats', params: {'uid': user.id});

  return response ?? {};
});
