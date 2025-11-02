class Article {
  final String id;
  final String title;
  final String content;
  final String author;
  final String authorId;
  final String category;
  final List<String> tags;
  final String? imageUrl;
  final bool isPublished;
  final int likes;
  final int views;
  final DateTime createdAt;
  final DateTime updatedAt;

  Article({
    required this.id,
    required this.title,
    required this.content,
    required this.author,
    required this.authorId,
    required this.category,
    this.tags = const [],
    this.imageUrl,
    this.isPublished = false,
    this.likes = 0,
    this.views = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      id: json['_id'] ?? '',
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      // Handle both populated and non-populated author field
      author: json['author'] is Map
          ? (json['author']['username'] ??
                json['author']['firstName'] ??
                'Unknown')
          : 'Unknown',
      // authorId is the same as author field (ObjectId)
      authorId: json['author'] is Map
          ? (json['author']['_id'] ?? json['author'].toString())
          : json['author']?.toString() ?? '',
      category: json['category'] ?? '',
      tags: List<String>.from(json['tags'] ?? []),
      imageUrl: json['imageUrl'],
      isPublished: json['isPublished'] ?? false,
      likes: json['likes'] ?? 0,
      views: json['views'] ?? 0,
      createdAt: DateTime.parse(
        json['createdAt'] ?? DateTime.now().toIso8601String(),
      ),
      updatedAt: DateTime.parse(
        json['updatedAt'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'content': content,
      'category': category,
      'tags': tags,
      'imageUrl': imageUrl,
      'isPublished': isPublished,
    };
  }

  String get formattedDate {
    return "${createdAt.day}/${createdAt.month}/${createdAt.year}";
  }

  String get status => isPublished ? 'active' : 'draft';
}
