class LoginResponse {
  final bool success;
  final String? message;
  final String? token;
  final User? user;
  final String? error;

  LoginResponse({
    required this.success,
    this.message,
    this.token,
    this.user,
    this.error,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    print('Parsing LoginResponse JSON: $json'); // Debug log
    return LoginResponse(
      success: json['token'] != null && json['user'] != null,
      message: json['message'] as String?,
      token: json['token'] as String?,
      user: json['user'] != null
          ? User.fromJson(json['user'] as Map<String, dynamic>)
          : null,
      error: json['error'] as String?,
    );
  }
}

class User {
  final String id;
  final String username;
  final String role;

  User({
    required this.id,
    required this.username,
    required this.role,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    print('Parsing User JSON: $json'); // Debug log
    return User(
      id: json['id'] as String? ?? json['_id'] as String, // Handle id or _id
      username: json['username'] as String,
      role: json['role'] as String? ?? 'user', // Default role if null
    );
  }
}
