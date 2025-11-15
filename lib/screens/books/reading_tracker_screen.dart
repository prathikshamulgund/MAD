import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:book_club_app/models/book.dart';
import 'package:book_club_app/models/book_status.dart';

import 'package:book_club_app/providers/auth_provider.dart';
import 'package:book_club_app/providers/books_provider.dart';

import 'package:book_club_app/screens/books/add_book_screen.dart';
import 'package:book_club_app/utils/constants.dart';

class ReadingTrackerScreen extends ConsumerStatefulWidget {
  const ReadingTrackerScreen({super.key});

  @override
  ConsumerState<ReadingTrackerScreen> createState() =>
      _ReadingTrackerScreenState();
}

class _ReadingTrackerScreenState extends ConsumerState<ReadingTrackerScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).value;

    final booksAsync = ref.watch(userBooksProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Reading Tracker"),
        backgroundColor: Colors.white,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(text: "Reading"),
            Tab(text: "Completed"),
            Tab(text: "Want to Read"),
          ],
        ),
      ),
      body: booksAsync.when(
        data: (books) {
          final readingBooks =
              books.where((b) => b.status == BookStatus.reading).toList();
          final completedBooks =
              books.where((b) => b.status == BookStatus.completed).toList();
          final wantToReadBooks =
              books.where((b) => b.status == BookStatus.wantToRead).toList();

          return TabBarView(
            controller: _tabController,
            children: [
              _buildBookList(readingBooks, user?.id ?? ""),
              _buildBookList(completedBooks, user?.id ?? ""),
              _buildBookList(wantToReadBooks, user?.id ?? ""),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text("Error: $err")),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddBookScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBookList(List<Book> books, String userId) {
    if (books.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.library_books_outlined,
              size: 80,
              color:
                  AppColors.textSecondary.withValues(alpha: 0.5), // FIXED HERE
            ),
            const SizedBox(height: 12),
            const Text(
              "No books found",
              style: TextStyle(fontSize: 18, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 6),
            TextButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddBookScreen()),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text("Add a Book"),
            )
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(userBooksProvider);
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: books.length,
        itemBuilder: (context, index) {
          final book = books[index];
          return _BookListTile(
            book: book,
            userId: userId,
            onTap: () =>
                _showBookDetailsBottomSheet(context, book, userId),
          );
        },
      ),
    );
  }

  void _showBookDetailsBottomSheet(
      BuildContext context, Book book, String userId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _BookDetailsSheet(book: book, userId: userId),
    );
  }
}

class _BookListTile extends StatelessWidget {
  final Book book;
  final String userId;
  final VoidCallback onTap;

  const _BookListTile({
    required this.book,
    required this.userId,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(book.title),
        subtitle: Text(book.author),
        trailing: Text(book.status.displayName),
        onTap: onTap,
      ),
    );
  }
}

class _BookDetailsSheet extends StatefulWidget {
  final Book book;
  final String userId;

  const _BookDetailsSheet({
    required this.book,
    required this.userId,
  });

  @override
  State<_BookDetailsSheet> createState() => _BookDetailsSheetState();
}

class _BookDetailsSheetState extends State<_BookDetailsSheet> {
  late Book book;

  @override
  void initState() {
    super.initState();
    book = widget.book;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            book.title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text("Author: ${book.author}", style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 16),
          Text("Status: ${book.status.displayName}"),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }
}
