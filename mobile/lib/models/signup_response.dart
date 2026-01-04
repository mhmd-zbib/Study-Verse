class SignupResponse {
  final int id;
  final String username;
  final String email;
  final String createdAt;

  SignupResponse({
    required this.id,
    required this.username,
    required this.email,
    required this.createdAt,
  });

  factory SignupResponse.fromJson(Map<String, dynamic> json) {
    return SignupResponse(
      id: json['id'] as int,
      username: json['username'] as String,
      email: json['email'] as String,
      createdAt: json['created_at'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'created_at': createdAt,
    };
  }
}
