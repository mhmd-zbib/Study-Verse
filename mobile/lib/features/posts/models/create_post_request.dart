/// Create post request model.
/// Contains data for creating a new post.
library;

import 'post_type.dart';

class CreatePostRequest {
  final String? title;
  final String content;
  final PostType type;
  final String? image;

  const CreatePostRequest({
    this.title,
    required this.content,
    required this.type,
    this.image,
  });

  Map<String, Object> toJson() => {
        if (title != null && title!.isNotEmpty) 'title': title!,
        'content': content,
        'type': type.value,
        if (image != null && image!.isNotEmpty) 'image': image!,
      };
}
