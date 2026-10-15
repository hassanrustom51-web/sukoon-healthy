import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection('users').doc(uid);

  Future<Map<String, dynamic>?> getProfile() async {
    final user = currentUser;
    if (user == null) return null;
    final snap = await _doc(user.uid).get();
    return snap.data();
  }

  Future<void> saveProfile({
    required String name,
    required String phone,
    String? photoBase64,
  }) async {
    final user = currentUser;
    if (user == null) throw Exception('المستخدم غير مسجل دخول');

    await _doc(user.uid).set({
      'name': name.trim(),
      'phone': phone.trim(),
      'email': user.email,
      if (photoBase64 != null) 'photoBase64': photoBase64,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
