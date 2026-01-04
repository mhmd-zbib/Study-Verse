/// Signup response model.
/// Contains new user data after registration.
library;

class SignupResponse {
  final int id;
  final String username;
  final String email;
  final String createdAt;

  const SignupResponse({
    required this.id,
    required this.username,
    required this.email,
    required this.createdAt,
  });

  factory SignupResponse.fromJson(Map<String, Object?> json) => SignupResponse(
        id: _parseInt(json['id']),
        username: json['username'] as String? ?? '',
        email: json['email'] as String? ?? '',
        createdAt: json['created_at'] as String? ?? '',
      );

  static int _parseInt(Object? value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}
