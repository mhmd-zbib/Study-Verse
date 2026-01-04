/// Vote request model.
/// Contains vote type for upvote/downvote.
library;

enum VoteType {
  upvote,
  downvote;

  String get value => name;
}

class VoteRequest {
  final VoteType type;

  const VoteRequest({required this.type});

  Map<String, Object> toJson() => {
        'type': type.value,
      };
}
