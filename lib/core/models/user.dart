class User {
  final String id;
  final String name;
  final String email;
  final String role; // 'student', 'admin', 'officer'
  final String? avatarUrl;
  final String collegeId;
  final String? department;
  final bool isBlocked;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.avatarUrl,
    required this.collegeId,
    this.department,
    this.isBlocked = false,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      role: json['role'] as String,
      avatarUrl: json['avatarUrl'] as String?,
      collegeId: json['collegeId'] as String,
      department: json['department'] as String?,
      isBlocked: json['isBlocked'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'avatarUrl': avatarUrl,
      'collegeId': collegeId,
      'department': department,
      'isBlocked': isBlocked,
    };
  }

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? role,
    String? avatarUrl,
    String? collegeId,
    String? department,
    bool? isBlocked,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      collegeId: collegeId ?? this.collegeId,
      department: department ?? this.department,
      isBlocked: isBlocked ?? this.isBlocked,
    );
  }

  bool get isAdmin => role == 'admin';
  bool get isOfficer => role == 'officer';
  bool get isStudent => role == 'student';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is User && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'User{id: $id, name: $name, email: $email, role: $role}';
  }
}
