class VoteRequest {
  final String type; // "upvote" or "downvote"

  VoteRequest({required this.type});

  Map<String, dynamic> toJson() {
    return {'type': type};
  }
}
