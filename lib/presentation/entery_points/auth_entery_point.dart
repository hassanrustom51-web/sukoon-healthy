import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../services/auth_flow_state.dart';
import '../../screens/auth/login_page.dart';
import 'admin_entry_point.dart';
import 'user_entry_point.dart';

class AuthEntryPoint extends StatelessWidget {
  const AuthEntryPoint({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _LoadingScreen();
        }

        final user = snapshot.data;

        if (user == null) {
          return const LoginPage();
        }

        return _RoleEntryPoint(uid: user.uid);
      },
    );
  }
}

class _RoleEntryPoint extends StatelessWidget {
  final String uid;

  const _RoleEntryPoint({required this.uid});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: AuthFlowState.requireManualLogin,
      builder: (context, requireManualLogin, _) {
        if (requireManualLogin) {
          return const LoginPage();
        }

        return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          future: FirebaseFirestore.instance.collection('users').doc(uid).get(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const _LoadingScreen();
            }

            if (snapshot.hasError) {
              return const Scaffold(
                body: Center(
                  child: Text('حدث خطأ أثناء تحميل بيانات المستخدم'),
                ),
              );
            }

            if (!snapshot.hasData || !snapshot.data!.exists) {
              return const LoginPage();
            }

            final data = snapshot.data!.data();

            if (data == null) {
              return const LoginPage();
            }

            final role = data['role'] as String? ?? 'user';

            if (role == 'admin') {
              return const AdminEntryPoint();
            }

            return const UserEntryPoint();
          },
        );
      },
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
