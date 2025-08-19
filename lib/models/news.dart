class NewsItem {
  final int id;
  final String title;
  final String content;
  final String? excerpt;
  final String? imageUrl;
  final String? originalImageUrl;
  final DateTime? date;
  final String? link;
  final List<int> categories;
  final List<int>? tags;
  final int? author;

  NewsItem({
    required this.id,
    required this.title,
    required this.content,
    this.excerpt,
    this.imageUrl,
    this.originalImageUrl,
    this.date,
    this.link,
    this.categories = const [],
    this.tags,
    this.author,
  });

  /// 🔥 НОВОЕ: Парсинг из Laravel API (обработанные данные)
  factory NewsItem.fromLaravelJson(Map<String, dynamic> json) {
    return NewsItem(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      content: json['content'] as String? ?? '',
      excerpt: json['excerpt'] as String?,
      imageUrl: json['imageUrl'] as String?, // Уже с прокси URL
      originalImageUrl: json['originalImageUrl'] as String?,
      date: json['date'] != null ? DateTime.tryParse(json['date']) : null,
      link: json['link'] as String?,
      categories: List<int>.from(json['categories'] ?? []),
      tags: json['tags'] != null ? List<int>.from(json['tags']) : null,
      author: json['author'] as int?,
    );
  }

  /// 🔥 LEGACY: Старый парсер для прямых запросов к WordPress
  factory NewsItem.fromJson(Map<String, dynamic> json) {
    return NewsItem(
      id: json['id'] as int,
      title: json['title']['rendered'] as String? ?? '',
      content: json['content']?['rendered'] as String? ?? '',
      excerpt: json['excerpt']?['rendered'] as String?,
      imageUrl: _extractImageUrl(json),
      date: json['date'] != null ? DateTime.tryParse(json['date']) : null,
      link: json['link'] as String?,
      categories: List<int>.from(json['categories'] ?? []),
    );
  }

  /// 🛠️ Извлечение URL изображения из WordPress API
  static String? _extractImageUrl(Map<String, dynamic> json) {
    final embedded = json['_embedded'];
    if (embedded == null) return null;

    final featuredMedia = embedded['wp:featuredmedia'];
    if (featuredMedia == null ||
        featuredMedia is! List ||
        featuredMedia.isEmpty) {
      return null;
    }

    return featuredMedia[0]['source_url'] as String?;
  }

  /// 🔥 Получить отформатированную дату
  String get formattedDate {
    if (date == null) return '';

    final now = DateTime.now();
    final difference = now.difference(date!);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        return '${difference.inMinutes} мин. назад';
      }
      return '${difference.inHours} ч. назад';
    } else if (difference.inDays == 1) {
      return 'Вчера';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} дн. назад';
    } else {
      return '${date!.day}.${date!.month.toString().padLeft(2, '0')}.${date!.year}';
    }
  }

  /// 🔥 Получить чистый текст контента (без HTML)
  String get cleanContent {
    return content
        .replaceAll(RegExp(r'<[^>]*>'), '') // Убираем HTML теги
        .replaceAll(RegExp(r'\s+'), ' ') // Заменяем множественные пробелы
        .trim();
  }

  /// 🔥 Получить превью контента
  String getPreview([int maxLength = 150]) {
    final clean = cleanContent;
    if (clean.length <= maxLength) return clean;

    final preview = clean.substring(0, maxLength);
    final lastSpace = preview.lastIndexOf(' ');

    return lastSpace > 0
        ? '${preview.substring(0, lastSpace)}...'
        : '$preview...';
  }

  /// 🔥 Проверка наличия изображения
  bool get hasImage => imageUrl != null && imageUrl!.isNotEmpty;

  /// 🔥 Получение URL изображения с fallback
  String getImageUrl({String? fallbackUrl}) {
    if (hasImage) return imageUrl!;
    return fallbackUrl ?? 'https://via.placeholder.com/400x200?text=No+Image';
  }

  /// 🔥 Копирование с изменениями
  NewsItem copyWith({
    int? id,
    String? title,
    String? content,
    String? excerpt,
    String? imageUrl,
    String? originalImageUrl,
    DateTime? date,
    String? link,
    List<int>? categories,
    List<int>? tags,
    int? author,
  }) {
    return NewsItem(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      excerpt: excerpt ?? this.excerpt,
      imageUrl: imageUrl ?? this.imageUrl,
      originalImageUrl: originalImageUrl ?? this.originalImageUrl,
      date: date ?? this.date,
      link: link ?? this.link,
      categories: categories ?? this.categories,
      tags: tags ?? this.tags,
      author: author ?? this.author,
    );
  }

  /// 🔥 Конвертация в JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'excerpt': excerpt,
      'imageUrl': imageUrl,
      'originalImageUrl': originalImageUrl,
      'date': date?.toIso8601String(),
      'link': link,
      'categories': categories,
      'tags': tags,
      'author': author,
    };
  }

  @override
  String toString() {
    return 'NewsItem{id: $id, title: $title, hasImage: $hasImage}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NewsItem && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
