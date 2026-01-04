/// Comment data model.
/// Represents a comment on a post.
library;

class Comment {
  final int id;
  final int postId;
  final int userId;
  final String content;
  final String createdAt;
  final String username;

  const Comment({
    required this.id,
    required this.postId,
    required this.userId,
    required this.content,
    required this.createdAt,
    required this.username,
  });

  factory Comment.fromJson(Map<String, Object?> json) => Comment(
        id: _parseInt(json['id']),
        postId: _parseInt(json['post_id']),
        userId: _parseInt(json['user_id']),
        content: json['content'] as String? ?? '',
        createdAt: json['created_at'] as String? ?? '',
        username: json['username'] as String? ?? 'Unknown',
      );

  static int _parseInt(Object? value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  String get userInitial => username.isNotEmpty ? username[0].toUpperCase() : 'U';

  String get timeAgo {
    try {
      final created = DateTime.parse(createdAt);
      final now = DateTime.now();
      final diff = now.difference(created);

      if (diff.inDays > 365) return '${diff.inDays ~/ 365}y ago';
      if (diff.inDays > 30) return '${diff.inDays ~/ 30}mo ago';
      if (diff.inDays > 0) return '${diff.inDays}d ago';
      if (diff.inHours > 0) return '${diff.inHours}h ago';
      if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
      return 'Just now';
    } catch (_) {
      return createdAt;
    }
  }
}
