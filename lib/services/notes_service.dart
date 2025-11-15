import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/book_note.dart';

class NotesService {
  final _supabase = Supabase.instance.client;

  /// Get all notes for a specific book
  Future<List<BookNote>> getBookNotes(String bookId) async {
    try {
      final response = await _supabase
          .from('book_notes')
          .select()
          .eq('book_id', bookId)
          .order('created_at', ascending: false);

      final notes = response as List<dynamic>;
      return notes.map((json) => BookNote.fromJson(json)).toList();
    } catch (e) {
      print('Error getting book notes: $e');
      return [];
    }
  }

  /// Add a new note
  Future<BookNote?> addNote(String userId, String bookId, String noteText, {int? pageNumber}) async {
    try {
      final response = await _supabase
          .from('book_notes')
          .insert({
            'user_id': userId,
            'book_id': bookId,
            'note_text': noteText,
            'page_number': pageNumber,
          })
          .select()
          .single();

      return BookNote.fromJson(response);
    } catch (e) {
      print('Error adding note: $e');
      return null;
    }
  }

  /// Delete a note
  Future<void> deleteNote(String noteId) async {
    try {
      await _supabase.from('book_notes').delete().eq('id', noteId);
    } catch (e) {
      print('Error deleting note: $e');
    }
  }

  /// Get summary of notes (AI feature - simplified version)
  String generateNoteSummary(List<BookNote> notes) {
    if (notes.isEmpty) return 'No notes yet';

    // Simple keyword extraction
    final allText = notes.map((n) => n.noteText).join(' ');
    final words = allText.toLowerCase().split(RegExp(r'\W+'));
    final wordCount = <String, int>{};

    for (var word in words) {
      if (word.length > 4) {
        wordCount[word] = (wordCount[word] ?? 0) + 1;
      }
    }

    final topWords = wordCount.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final keywords = topWords.take(5).map((e) => e.key).join(', ');
    return 'Key themes: $keywords\n\nTotal notes: ${notes.length}';
  }
}