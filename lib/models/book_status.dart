enum BookStatus {
  reading,
  completed,
  wantToRead;

  // String value for saving to Firestore / DB
  String get value {
    switch (this) {
      case BookStatus.reading:
        return "reading";
      case BookStatus.completed:
        return "completed";
      case BookStatus.wantToRead:
        return "want_to_read";
    }
  }

  // Human readable for UI
  String get displayName {
    switch (this) {
      case BookStatus.reading:
        return "Reading";
      case BookStatus.completed:
        return "Completed";
      case BookStatus.wantToRead:
        return "Want to Read";
    }
  }

  // ⭐ FIX: fromString() method
  static BookStatus fromString(String value) {
    switch (value.toLowerCase()) {
      case "reading":
        return BookStatus.reading;
      case "completed":
        return BookStatus.completed;
      case "want_to_read":
      case "wanttoread":
        return BookStatus.wantToRead;
      default:
        return BookStatus.wantToRead; // default safe
    }
  }
}
