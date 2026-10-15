import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // المستخدم الحالي
  User? get currentUser => _auth.currentUser;

  // تسجيل حساب جديد
  Future<UserCredential> register({
    required String email,
    required String password,
  }) async {
    return await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  // تسجيل الدخول
  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  // تسجيل الخروج
  Future<void> logout() async {
    await _auth.signOut();
  }

  // إرسال رابط إعادة تعيين كلمة المرور
  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  // مراقبة حالة تسجيل الدخول
  Stream<User?> get authStateChanges {
    return _auth.authStateChanges();
  }
}
