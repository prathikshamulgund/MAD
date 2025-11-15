import 'package:flutter/material.dart';
import 'package:book_club_app/models/book_recommendation.dart';
import 'package:url_launcher/url_launcher.dart';

class BookPreviewScreen extends StatelessWidget {
  final BookRecommendation book;

  const BookPreviewScreen({super.key, required this.book});

  Future<void> _openLink(String? url) async {
    if (url == null) return;

    final uri = Uri.parse(url);

    if (await canLaunchUrl(uri)) {
      await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(book.title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // COVER IMAGE
              if (book.thumbnail != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    book.thumbnail!,
                    height: 250,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),

              const SizedBox(height: 20),

              // TITLE
              Text(
                book.title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              // AUTHOR
              Text(
                "Author: ${book.author}",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 20),

              // DESCRIPTION
              Text(
                book.description ?? "A free classic book from Project Gutenberg.",
                style: const TextStyle(fontSize: 16),
              ),

              const SizedBox(height: 30),

              // ⭐ FULL BOOK READ BUTTON (HTML)
              if (book.fullBookUrl != null)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _openLink(book.fullBookUrl),
                    icon: const Icon(Icons.menu_book),
                    label: const Text("Read Full Book (HTML)"),
                  ),
                ),

              const SizedBox(height: 12),

              // ⭐ EPUB DOWNLOAD (OPTIONAL)
              if (book.downloadLink != null)
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _openLink(book.downloadLink),
                    icon: const Icon(Icons.download),
                    label: const Text("Download EPUB"),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
