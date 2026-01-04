/// Create comment request model.
/// Contains content for a new comment.
library;

class CreateCommentRequest {
  final String content;

  const CreateCommentRequest({required this.content});

  Map<String, Object> toJson() => {
        'content': content,
      };
}
