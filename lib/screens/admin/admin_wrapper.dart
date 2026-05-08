import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../navigation/main_navigation_screen.dart';
import 'admin_screen.dart';

class AdminWrapper extends StatelessWidget {
  const AdminWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    // ✅ إذا لا يوجد مستخدم
    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text("لم يتم تسجيل الدخول"),
        ),
      );
    }

    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get(),

      builder: (context, snapshot) {
        // ⏳ تحميل
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // ❌ خطأ
        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(
              child: Text("حدث خطأ"),
            ),
          );
        }

        // ❌ لا يوجد بيانات
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Scaffold(
            body: Center(
              child: Text("المستخدم غير موجود"),
            ),
          );
        }

        final data = snapshot.data!.data() as Map<String, dynamic>;

        final role = data['role'] ?? 'user';

        // ✅ ADMIN
        if (role == 'admin') {
          return const AdminScreen();
        }

        // ✅ USER
        return const MainNavigationScreen();
      },
    );
  }
}