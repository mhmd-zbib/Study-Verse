class SignupResponse {
  final int id;
  final String username;
  final String email;
  final String token;

  SignupResponse({
    required this.id,
    required this.username,
    required this.email,
    required this.token,
  });

  factory SignupResponse.fromJson(Map<String, dynamic> json) {
    return SignupResponse(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      username: json['username'] as String,
      email: json['email'] as String,
      token: json['token'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'token': token,
    };
  }
}
