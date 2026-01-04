import 'post.dart';

class PostListResponse {
  final List<Post> content;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;
  final bool last;

  PostListResponse({
    required this.content,
    required this.page,
    required this.size,
    required this.totalElements,
    required this.totalPages,
    required this.last,
  });

  factory PostListResponse.fromJson(Map<String, dynamic> json) {
    return PostListResponse(
      content: (json['content'] as List?)
          ?.map((post) => Post.fromJson(post as Map<String, dynamic>))
          .toList() ?? [],
      page: json['page'] is int ? json['page'] : int.tryParse(json['page']?.toString() ?? '0') ?? 0,
      size: json['size'] is int ? json['size'] : int.tryParse(json['size']?.toString() ?? '10') ?? 10,
      totalElements: json['totalElements'] is int ? json['totalElements'] : int.tryParse(json['totalElements']?.toString() ?? '0') ?? 0,
      totalPages: json['totalPages'] is int ? json['totalPages'] : int.tryParse(json['totalPages']?.toString() ?? '0') ?? 0,
      last: json['last'] == true || json['last'] == 'true',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'content': content.map((post) => post.toJson()).toList(),
      'page': page,
      'size': size,
      'totalElements': totalElements,
      'totalPages': totalPages,
      'last': last,
    };
  }
}
