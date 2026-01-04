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
      title: json['title'] as String?,
      content: json['content'] as String,
      image: json['image'] as String?,
      type: json['type'] as String,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
      username: json['username'] as String,
      email: json['email'] as String,
      upvotes: int.parse(json['upvotes'].toString()),
      downvotes: int.parse(json['downvotes'].toString()),
      shares: int.parse(json['shares'].toString()),
      comments: int.parse(json['comments'].toString()),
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
