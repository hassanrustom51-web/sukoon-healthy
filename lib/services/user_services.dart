import 'package:cloud_firestore/cloud_firestore.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ============================================================
  // إنشاء ملف المستخدم
  // ============================================================

  Future<void> createUserProfile({
    required String uid,
    required String name,
    required String email,
  }) async {
    await _firestore.collection('users').doc(uid).set({
      'name': name.trim(),
      'email': email.trim(),
      'role': 'user',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // ============================================================
  // جلب بيانات المستخدم
  // ============================================================

  Future<Map<String, dynamic>?> getUserProfile(String uid) async {
    final document = await _firestore.collection('users').doc(uid).get();

    if (!document.exists) {
      return null;
    }

    return document.data();
  }

  // ============================================================
  // تحديث اسم المستخدم
  // ============================================================

  Future<void> updateUserName({
    required String uid,
    required String name,
  }) async {
    await _firestore.collection('users').doc(uid).update({'name': name.trim()});
  }

  // ============================================================
  // تحديث رقم الهاتف
  // ============================================================

  Future<void> updateUserPhone({
    required String uid,
    required String phone,
  }) async {
    await _firestore.collection('users').doc(uid).set({
      'phone': phone.trim(),
    }, SetOptions(merge: true));
  }
}
