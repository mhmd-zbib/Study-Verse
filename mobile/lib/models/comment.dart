class Comment {
  final int id;
  final int postId;
  final int userId;
  final String content;
  final String createdAt;
  final String? username;

  Comment({
    required this.id,
    required this.postId,
    required this.userId,
    required this.content,
    required this.createdAt,
    this.username,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      postId: json['post_id'] is int ? json['post_id'] : int.parse(json['post_id'].toString()),
      userId: json['user_id'] is int ? json['user_id'] : int.parse(json['user_id'].toString()),
      content: json['content']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
      username: json['username']?.toString(),
    );
  }
}
