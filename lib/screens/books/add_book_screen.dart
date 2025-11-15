import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ⭐ IMPORTANT FIX: USE RELATIVE IMPORT (NOT package:)
import '../../providers/books_provider.dart';

import 'package:book_club_app/utils/constants.dart';

class AddBookScreen extends ConsumerStatefulWidget {
  const AddBookScreen({super.key});

  @override
  ConsumerState<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends ConsumerState<AddBookScreen> {
  final _titleCtrl = TextEditingController();
  final _authorCtrl = TextEditingController();
  final _pagesCtrl = TextEditingController();
  final _currentPageCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _thumbnailCtrl = TextEditingController();

  bool isLoading = false;

  String _status = "reading"; // default

  Future<void> _saveBook() async {
    final title = _titleCtrl.text.trim();
    final author = _authorCtrl.text.trim();
    final pages = int.tryParse(_pagesCtrl.text.trim()) ?? 0;
    final currentPage = int.tryParse(_currentPageCtrl.text.trim()) ?? 0;
    final desc = _descCtrl.text.trim();
    final thumbnail = _thumbnailCtrl.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Title cannot be empty")),
      );
      return;
    }

    if (pages <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter valid total pages")),
      );
      return;
    }

    if (currentPage > pages) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Pages read cannot exceed total pages")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      await ref.read(addBookProvider.notifier).addBook(
            title: title,
            author: author,
            pages: pages,
            currentPage: currentPage, // ⭐ FIXED ARGUMENT
            description: desc,
            thumbnail: thumbnail,
            status: _status,
          );

      if (mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }

    setState(() => isLoading = false);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _authorCtrl.dispose();
    _pagesCtrl.dispose();
    _currentPageCtrl.dispose();
    _descCtrl.dispose();
    _thumbnailCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Add Book"),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildField("Book Title", _titleCtrl),
            const SizedBox(height: 15),

            _buildField("Author", _authorCtrl),
            const SizedBox(height: 15),

            _buildField("Total Pages", _pagesCtrl, isNumber: true),
            const SizedBox(height: 15),

            _buildField("Pages Read", _currentPageCtrl, isNumber: true),
            const SizedBox(height: 15),

            // ⭐ Status Dropdown
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _status,
                  items: const [
                    DropdownMenuItem(value: "reading", child: Text("Reading")),
                    DropdownMenuItem(value: "completed", child: Text("Completed")),
                    DropdownMenuItem(value: "want_to_read", child: Text("Want to Read")),
                  ],
                  onChanged: (v) => setState(() => _status = v!),
                ),
              ),
            ),
            const SizedBox(height: 15),

            _buildField("Description", _descCtrl, maxLines: 3),
            const SizedBox(height: 15),

            _buildField("Thumbnail URL (Optional)", _thumbnailCtrl),
            const SizedBox(height: 25),

            // ⭐ Save Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : _saveBook,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: isLoading
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      )
                    : const Text(
                        "Add Book",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(
    String label,
    TextEditingController controller, {
    bool isNumber = false,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
