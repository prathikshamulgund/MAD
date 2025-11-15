class Badge {
  final String id;
  final String userId;
  final BadgeType type;
  final DateTime earnedAt;
  final bool isNew;

  Badge({
    required this.id,
    required this.userId,
    required this.type,
    required this.earnedAt,
    this.isNew = true,
  });

  factory Badge.fromJson(Map<String, dynamic> json) {
    return Badge(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      type: BadgeType.fromString(json['badge_type'] as String),
      earnedAt: DateTime.parse(json['earned_at'] as String),
      isNew: json['is_new'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'badge_type': type.value,
      'is_new': isNew,
    };
  }
}

enum BadgeType {
  firstBook,
  streak7,
  streak30,
  bookworm10,
  bookworm50,
  speedReader,
  genreExplorer;

  String get value {
    switch (this) {
      case BadgeType.firstBook:
        return 'first_book';
      case BadgeType.streak7:
        return 'streak_7';
      case BadgeType.streak30:
        return 'streak_30';
      case BadgeType.bookworm10:
        return 'bookworm_10';
      case BadgeType.bookworm50:
        return 'bookworm_50';
      case BadgeType.speedReader:
        return 'speed_reader';
      case BadgeType.genreExplorer:
        return 'genre_explorer';
    }
  }

  String get title {
    switch (this) {
      case BadgeType.firstBook:
        return 'First Book';
      case BadgeType.streak7:
        return '7 Day Streak';
      case BadgeType.streak30:
        return '30 Day Streak';
      case BadgeType.bookworm10:
        return 'Bookworm (10 books)';
      case BadgeType.bookworm50:
        return 'Super Reader (50 books)';
      case BadgeType.speedReader:
        return 'Speed Reader';
      case BadgeType.genreExplorer:
        return 'Genre Explorer';
    }
  }

  String get description {
    switch (this) {
      case BadgeType.firstBook:
        return 'Completed your first book!';
      case BadgeType.streak7:
        return 'Read for 7 days in a row';
      case BadgeType.streak30:
        return 'Read for 30 days straight!';
      case BadgeType.bookworm10:
        return 'Finished 10 books';
      case BadgeType.bookworm50:
        return 'Completed 50 books!';
      case BadgeType.speedReader:
        return 'Finished a book in 3 days';
      case BadgeType.genreExplorer:
        return 'Read 5 different genres';
    }
  }

  String get emoji {
    switch (this) {
      case BadgeType.firstBook:
        return '📖';
      case BadgeType.streak7:
        return '🔥';
      case BadgeType.streak30:
        return '🏆';
      case BadgeType.bookworm10:
        return '🐛';
      case BadgeType.bookworm50:
        return '⭐';
      case BadgeType.speedReader:
        return '⚡';
      case BadgeType.genreExplorer:
        return '🌍';
    }
  }

  static BadgeType fromString(String value) {
    switch (value) {
      case 'first_book':
        return BadgeType.firstBook;
      case 'streak_7':
        return BadgeType.streak7;
      case 'streak_30':
        return BadgeType.streak30;
      case 'bookworm_10':
        return BadgeType.bookworm10;
      case 'bookworm_50':
        return BadgeType.bookworm50;
      case 'speed_reader':
        return BadgeType.speedReader;
      case 'genre_explorer':
        return BadgeType.genreExplorer;
      default:
        return BadgeType.firstBook;
    }
  }
}