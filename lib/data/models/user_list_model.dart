// user_list_model.dart

class UserListItem {
  final String id;
  final String username;
  final String role;
  final DateTime createdAt;
  final int version;

  UserListItem({
    required this.id,
    required this.username,
    required this.role,
    required this.createdAt,
    required this.version,
  });

  factory UserListItem.fromJson(Map<String, dynamic> json) {
    return UserListItem(
      id: json['_id'],
      username: json['username'],
      role: (json['role'] as String).capitalize(),
      createdAt: DateTime.parse(json['createdAt']),
      version: json['__v'] ?? json['version'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'username': username,
      'role': role,
      'createdAt': createdAt.toIso8601String(),
      '__v': version,
    };
  }
}

class UserListResponse {
  final List<UserListItem> users;

  UserListResponse({required this.users});

  factory UserListResponse.fromJson(Map<String, dynamic> json) {
    final List<dynamic> userList = json as List;
    return UserListResponse(
      users: userList.map((item) => UserListItem.fromJson(item)).toList(),
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return this[0].toUpperCase() + substring(1).toLowerCase();
  }
}
