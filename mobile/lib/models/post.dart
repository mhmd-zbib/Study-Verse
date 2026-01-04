class Post {
  final int id;
  final int userId;
  final String? title;
  final String content;
  final String? image;
  final String type;
  final String createdAt;
  final String updatedAt;
  final String username;
  final String email;
  final int upvotes;
  final int downvotes;
  final int shares;
  final int comments;

  Post({
    required this.id,
    required this.userId,
    this.title,
    required this.content,
    this.image,
    required this.type,
    required this.createdAt,
    required this.updatedAt,
    required this.username,
    required this.email,
    required this.upvotes,
    required this.downvotes,
    required this.shares,
    required this.comments,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: int.parse(json['id'].toString()),
      userId: int.parse(json['user_id'].toString()),
      title: json['title']?.toString(),
      content: json['content']?.toString() ?? '',
      image: json['image']?.toString(),
      type: json['type']?.toString() ?? 'text',
      createdAt: json['created_at']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',
      username: json['username']?.toString() ?? 'Unknown',
      email: json['email']?.toString() ?? '',
      upvotes: int.tryParse(json['upvotes']?.toString() ?? '0') ?? 0,
      downvotes: int.tryParse(json['downvotes']?.toString() ?? '0') ?? 0,
      shares: int.tryParse(json['shares']?.toString() ?? '0') ?? 0,
      comments: int.tryParse(json['comments']?.toString() ?? '0') ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'content': content,
      'image': image,
      'type': type,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'username': username,
      'email': email,
      'upvotes': upvotes,
      'downvotes': downvotes,
      'shares': shares,
      'comments': comments,
    };
  }
}
