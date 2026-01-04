class PostCreateRequest {
  final String title;
  final String content;
  final String? image;
  final String type;

  PostCreateRequest({
    required this.title,
    required this.content,
    this.image,
    required this.type,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'content': content,
      if (image != null && image!.isNotEmpty) 'image': image,
      'type': type,
    };
  }
}
