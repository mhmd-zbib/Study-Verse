/// Post data model.
/// Represents a post with content, engagement stats, and metadata.
library;

class Post {
  final int id;
  final int userId;
  final String? title;
  final String content;
  final String? imageUrl;
  final String type;
  final String createdAt;
  final String username;
  final int upvotes;
  final int downvotes;
  final int shares;
  final int commentCount;
  final int userVote;

  const Post({
    required this.id,
    required this.userId,
    this.title,
    required this.content,
    this.imageUrl,
    required this.type,
    required this.createdAt,
    required this.username,
    required this.upvotes,
    required this.downvotes,
    required this.shares,
    required this.commentCount,
    this.userVote = 0,
  });

  factory Post.fromJson(Map<String, Object?> json) => Post(
        id: _parseInt(json['id']),
        userId: _parseInt(json['user_id']),
        title: json['title'] as String?,
        content: json['content'] as String? ?? '',
        imageUrl: json['image'] as String?,
        type: json['type'] as String? ?? 'text',
        createdAt: json['created_at'] as String? ?? '',
        username: json['username'] as String? ?? 'Unknown',
        upvotes: _parseInt(json['upvotes']),
        downvotes: _parseInt(json['downvotes']),
        shares: _parseInt(json['shares']),
        commentCount: _parseInt(json['comments']),
        userVote: _parseInt(json['user_vote']),
      );

  static int _parseInt(Object? value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  int get score => upvotes - downvotes;
  String get userInitial => username.isNotEmpty ? username[0].toUpperCase() : 'U';
  bool get hasTitle => title != null && title!.isNotEmpty;
  bool get hasImage => imageUrl != null && imageUrl!.isNotEmpty;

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
