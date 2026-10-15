class UserEntity {
  final String uid;
  final String name;
  final String email;
  final String role;
  final String? phone;
  final String? photoBase64;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const UserEntity({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
    this.photoBase64,
    this.updatedAt,
    this.createdAt,
  });

  bool get isAdmin => role == 'admin';
  bool get isUser => role == 'user';
}
