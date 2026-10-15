import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../domin/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required String uid,
    required String name,
    required String email,
    required String role,
    String? phone,
    String? photoBase64,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : super(
         uid: uid,
         name: name,
         email: email,
         role: role,
         phone: phone,
         photoBase64: photoBase64,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  factory UserModel.fromMap(String uid, Map<String, dynamic> map) {
    return UserModel(
      uid: uid,
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      role: map['role'] as String? ?? 'user',
      phone: map['phone'] as String?,
      photoBase64: map['photoBase64'] as String?,
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : null,
      updatedAt: map['updatedAt'] is Timestamp
          ? (map['updatedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'role': role,
      'phone': phone,
      'photoBase64': photoBase64,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}
