import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domin/entities/user_entity.dart';
import '../../models/data/model/user_model.dart';
import '../../domin/repostitories/user_repository.dart';

class UserRepositoryImpl implements UserRepository {
  final FirebaseFirestore _firestore;

  UserRepositoryImpl({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection('users');

  @override
  Future<UserEntity?> getUserById(String uid) async {
    final document = await _usersCollection.doc(uid).get();

    if (!document.exists) {
      return null;
    }

    final data = document.data();

    if (data == null) {
      return null;
    }

    return UserModel.fromMap(document.id, data);
  }

  @override
  Future<void> createUser(UserEntity user) async {
    final model = UserModel(
      uid: user.uid,
      name: user.name,
      email: user.email,
      role: user.role,
      phone: user.phone,
      photoBase64: user.photoBase64,
      createdAt: user.createdAt,
      updatedAt: user.updatedAt,
    );

    await _usersCollection.doc(user.uid).set(model.toMap());
  }

  @override
  Future<void> updateUser(UserEntity user) async {
    final model = UserModel(
      uid: user.uid,
      name: user.name,
      email: user.email,
      role: user.role,
      phone: user.phone,
      photoBase64: user.photoBase64,
      createdAt: user.createdAt,
      updatedAt: user.updatedAt,
    );

    await _usersCollection
        .doc(user.uid)
        .set(model.toMap(), SetOptions(merge: true));
  }
}
