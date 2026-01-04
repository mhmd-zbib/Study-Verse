/// Paginated post list response model.
/// Contains posts and pagination metadata.
library;

import 'post.dart';

class PostListResponse {
  final List<Post> posts;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;
  final bool isLast;

  const PostListResponse({
    required this.posts,
    required this.page,
    required this.size,
    required this.totalElements,
    required this.totalPages,
    required this.isLast,
  });

  factory PostListResponse.fromJson(Map<String, Object?> json) {
    final content = json['content'] as List<Object?>?;
    return PostListResponse(
      posts: content?.map((e) => Post.fromJson(e as Map<String, Object?>)).toList() ?? [],
      page: _parseInt(json['page']),
      size: _parseInt(json['size'], fallback: 10),
      totalElements: _parseInt(json['totalElements']),
      totalPages: _parseInt(json['totalPages']),
      isLast: json['last'] == true,
    );
  }

  static int _parseInt(Object? value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }
}
