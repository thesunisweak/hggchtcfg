class User {
  int? id;
  String username;
  String password; // В продакшене лучше хранить хэш
  String role; // 'realtor' или 'admin'
  bool isActive;

  User({
    this.id,
    required this.username,
    required this.password,
    this.role = 'realtor',
    this.isActive = true,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'username': username,
        'password': password,
        'role': role,
        'isActive': isActive ? 1 : 0,
      };

  factory User.fromMap(Map<String, dynamic> map) => User(
        id: map['id'] as int?,
        username: map['username'] as String,
        password: map['password'] as String,
        role: map['role'] as String? ?? 'realtor',
        isActive: (map['isActive'] as int?) == 1,
      );

  bool get isAdmin => role == 'admin';
}