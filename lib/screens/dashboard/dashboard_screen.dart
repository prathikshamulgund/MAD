import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:book_club_app/providers/auth_provider.dart';
import 'package:book_club_app/providers/books_provider.dart' hide readingStatsProvider;
import 'package:book_club_app/providers/reading_stats_provider.dart';
import 'package:book_club_app/providers/recommendation_provider.dart';

import 'package:book_club_app/utils/constants.dart';
import 'package:book_club_app/widgets/book_card.dart';
import 'package:book_club_app/widgets/progress_chart.dart';

import 'package:book_club_app/screens/books/add_book_screen.dart';
import 'package:book_club_app/screens/books/reading_tracker_screen.dart';
import 'package:book_club_app/screens/books/book_preview_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final user = userAsync.value;

    final profileAsync = ref.watch(userProfileProvider(user?.id ?? ''));
    final readingBooksAsync = ref.watch(readingBooksProvider);
    final statsAsync = ref.watch(readingStatsProvider);
    final recoAsync = ref.watch(recommendationProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(readingBooksProvider);
            ref.invalidate(readingStatsProvider);
            ref.invalidate(recommendationProvider);
          },
          child: CustomScrollView(
            slivers: [
              // ================= APP BAR =================
              SliverAppBar(
                floating: true,
                backgroundColor: Colors.transparent,
                elevation: 0,
                title: profileAsync.when(
                  data: (profile) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Welcome back,",
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        profile?.username ?? "Reader",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      )
                    ],
                  ),
                  loading: () => const Text("Loading..."),
                  error: (_, __) => const Text("Dashboard"),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline, color: AppColors.primary),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AddBookScreen()),
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.logout, color: Colors.red),
                    onPressed: () {
                      ref.read(authNotifierProvider.notifier).signOut();
                    },
                  ),
                ],
              ),

              // ================= BODY =================
              SliverPadding(
                padding: const EdgeInsets.all(AppSizes.paddingMedium),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // ========== STATS ==========
                    statsAsync.when(
                      data: (stats) => ProgressChart(
                        totalBooks: stats['total_books'] ?? 0,
                        readingBooks: stats['reading'] ?? 0,
                        completedBooks: stats['completed'] ?? 0,
                        totalPages: stats['total_pages_read'] ?? 0,
                      ),
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (_, __) => const SizedBox(),
                    ),

                    const SizedBox(height: 20),

                    // ========== CURRENTLY READING ==========
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Currently Reading",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const ReadingTrackerScreen()),
                            );
                          },
                          child: const Text("See All"),
                        ),
                      ],
                    ),

                    readingBooksAsync.when(
                      data: (books) {
                        if (books.isEmpty) {
                          return Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.menu_book_outlined,
                                  size: 60,
                                  color: AppColors.textSecondary.withValues(alpha: 0.4),
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  "No books in progress",
                                  style: TextStyle(color: AppColors.textSecondary),
                                ),
                                const SizedBox(height: 10),
                                TextButton.icon(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (_) => const AddBookScreen()),
                                    );
                                  },
                                  icon: const Icon(Icons.add),
                                  label: const Text("Add Your First Book"),
                                ),
                              ],
                            ),
                          );
                        }

                        return SizedBox(
                          height: 260,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: books.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 12),
                            itemBuilder: (context, index) {
                              return BookCard(
                                book: books[index],
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const ReadingTrackerScreen(),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        );
                      },
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (e, _) => Text("Error: $e"),
                    ),

                    const SizedBox(height: 30),

                // ========== RECOMMENDATIONS ==========
// ========== RECOMMENDATIONS ==========
const Text(
  "Recommended for You",
  style: TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  ),
),
const SizedBox(height: 10),

recoAsync.when(
  data: (reco) {
    if (reco.isEmpty) {
      return const Text(
        "No recommendations available.",
        style: TextStyle(color: AppColors.textSecondary),
      );
    }

    return SizedBox(
      height: 250,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: reco.length,
        itemBuilder: (context, index) {
          final r = reco[index];

          return InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BookPreviewScreen(book: r),
                ),
              );
            },
            child: Container(
              width: 160,
              margin: const EdgeInsets.only(right: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 6,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(12),
                    ),
                    child: (r.thumbnail != null && r.thumbnail!.isNotEmpty)
                        ? Image.network(
                            r.thumbnail!,
                            height: 130,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            height: 130,
                            width: double.infinity,
                            color: Colors.grey.shade300,
                            child: const Icon(
                              Icons.book,
                              size: 40,
                              color: Colors.white,
                            ),
                          ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(
                      r.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      r.reason ?? "",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  },
  loading: () => const Center(child: CircularProgressIndicator()),
  error: (e, _) => Text("Error: $e"),
),



                    // ========== QUICK ACTIONS ==========
                    const Text(
                      "Quick Actions",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),

                    Row(
                      children: [
                        Expanded(
                          child: _QuickActionCard(
                            icon: Icons.book_outlined,
                            color: AppColors.primary,
                            title: "Add Book",
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const AddBookScreen()),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _QuickActionCard(
                            icon: Icons.track_changes,
                            color: AppColors.success,
                            title: "Track Progress",
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const ReadingTrackerScreen()),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          children: [
            Icon(icon, size: 38, color: color),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
