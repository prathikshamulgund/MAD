import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:book_club_app/providers/auth_provider.dart';
import 'package:book_club_app/providers/books_provider.dart';
import 'package:book_club_app/utils/constants.dart';

// ★ ADDED IMPORTS FOR NAVIGATION ★
import 'package:book_club_app/screens/books/reading_tracker_screen.dart';
import 'package:book_club_app/screens/books/add_book_screen.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _usernameController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _bioController = TextEditingController();

  bool _isEditing = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _fullNameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final user = ref.read(currentUserProvider).value;
    if (user == null) return;

    setState(() => _isSaving = true);
    try {
      final authService = ref.read(authServiceProvider);
      final profile = await authService.getUserProfile(user.id);

      if (profile != null) {
        final updated = profile.copyWith(
          username: _usernameController.text.trim(),
          fullName: _fullNameController.text.trim(),
          bio: _bioController.text.trim(),
        );

        await authService.updateProfile(updated);
        ref.invalidate(userProfileProvider(user.id));

        if (!mounted) return;
        setState(() => _isEditing = false);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Profile Updated"),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("$e"), backgroundColor: AppColors.error),
      );
    }

    setState(() => _isSaving = false);
  }

  Future<void> _logout() async {
    await ref.read(authNotifierProvider.notifier).signOut();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).value;
    final userId = user?.id ?? "";

    final profileAsync = ref.watch(userProfileProvider(userId));
    final statsAsync = ref.watch(readingStatsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Profile"),
        backgroundColor: Colors.white,
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: AppColors.error),
            onPressed: _logout,
          ),
        ],
      ),

      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("Error: $e")),
        data: (profile) {
          if (profile == null) {
            return const Center(child: Text("Profile not found"));
          }

          if (_isEditing && _usernameController.text.isEmpty) {
            _usernameController.text = profile.username;
            _fullNameController.text = profile.fullName ?? '';
            _bioController.text = profile.bio ?? '';
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                _buildProfileHeader(profile, user?.email ?? ""),
                const SizedBox(height: 16),

                statsAsync.when(
                  data: (stats) => _buildStats(stats),
                  loading: () => const CircularProgressIndicator(),
                  error: (_, __) => const SizedBox(),
                ),

                const SizedBox(height: 16),

                _buildRecentBooksSection(),

                const SizedBox(height: 20),

                _buildQuickActions(),

                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  // ---------------- PROFILE HEADER ----------------
  Widget _buildProfileHeader(profile, String email) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(color: Colors.white),
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: AppColors.primary.withValues(alpha: 0.3),
            backgroundImage: profile.avatarUrl != null
                ? CachedNetworkImageProvider(profile.avatarUrl!)
                : null,
            child: profile.avatarUrl == null
                ? Text(
                    profile.username[0].toUpperCase(),
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  )
                : null,
          ),

          const SizedBox(height: 16),

          if (!_isEditing) ...[
            Text(
              profile.username,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (profile.fullName != null && profile.fullName!.isNotEmpty)
              Text(
                profile.fullName!,
                style: const TextStyle(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                ),
              ),
            const SizedBox(height: 6),
            Text(
              email,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            if (profile.bio != null)
              Text(
                profile.bio!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            const SizedBox(height: 12),

            ElevatedButton(
              onPressed: () => setState(() => _isEditing = true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              child: const Text("Edit Profile"),
            ),
          ],

          if (_isEditing) ...[
            TextField(
              controller: _usernameController,
              decoration: const InputDecoration(labelText: "Username"),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _fullNameController,
              decoration: const InputDecoration(labelText: "Full Name"),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _bioController,
              maxLines: 2,
              decoration: const InputDecoration(labelText: "Bio"),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _saveProfile,
              child: _isSaving
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Save"),
            ),
            TextButton(
              onPressed: () => setState(() => _isEditing = false),
              child: const Text("Cancel"),
            ),
          ],
        ],
      ),
    );
  }

  // ---------------- STATS ----------------
  Widget _buildStats(Map<String, dynamic> stats) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Reading Statistics",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _StatCard(
                label: "Total Books",
                value: "${stats['total_books'] ?? 0}",
                icon: Icons.library_books,
                color: AppColors.primary,
              ),
              _StatCard(
                label: "Reading",
                value: "${stats['reading'] ?? 0}",
                icon: Icons.menu_book,
                color: Colors.orange,
              ),
              _StatCard(
                label: "Completed",
                value: "${stats['completed'] ?? 0}",
                icon: Icons.check_circle,
                color: Colors.green,
              ),
            ],
          ),

          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.auto_stories, color: AppColors.primary),
                const SizedBox(width: 10),
                Text(
                  "${stats['total_pages_read'] ?? 0} pages read",
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- RECENT BOOKS ----------------
  Widget _buildRecentBooksSection() {
    return FutureBuilder(
      future: ref.read(userBooksProvider.future),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();

        final books = snapshot.data!;
        final recent = books.take(3).toList();

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(color: Colors.white),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Recently Read",
                style:
                    TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              if (recent.isEmpty)
                const Text(
                  "No recent books",
                  style: TextStyle(color: AppColors.textSecondary),
                )
              else
                ...recent.map((b) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.book,
                            size: 36, color: AppColors.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            b.title,
                            style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }

  // ---------------- QUICK ACTIONS ----------------
  Widget _buildQuickActions() {
    return Column(
      children: [
        const Text(
          "Quick Actions",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 12),

        // ★ FIXED: OPEN READING TRACKER
        _quickActionButton(Icons.menu_book, "Open Reading Tracker", () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ReadingTrackerScreen()),
          );
        }),

        const SizedBox(height: 10),

        // ★ FIXED: ADD NEW BOOK
        _quickActionButton(Icons.add, "Add New Book", () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddBookScreen()),
          );
        }),
      ],
    );
  }

  Widget _quickActionButton(IconData icon, String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary),
            const SizedBox(width: 12),
            Text(
              text,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 28),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
