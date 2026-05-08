import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final loginController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLoading = false;

  Future<void> login() async {
    try {
      setState(() {
        isLoading = true;
      });

      String loginInput = loginController.text.trim();
      String password = passwordController.text.trim();

      String email = loginInput;

      // ✅ إذا لم يكن Email نعتبره Username
      if (!loginInput.contains("@")) {
        final result = await FirebaseFirestore.instance
            .collection('users')
            .where('username', isEqualTo: loginInput)
            .get();

        if (result.docs.isEmpty) {
          showMessage("اسم المستخدم غير موجود");

          setState(() {
            isLoading = false;
          });

          return;
        }

        email = result.docs.first['email'];
      }

      // ✅ تسجيل الدخول
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      String message = "حدث خطأ";

      if (e.code == 'user-not-found') {
        message = "المستخدم غير موجود";
      } else if (e.code == 'wrong-password') {
        message = "كلمة المرور غير صحيحة";
      } else if (e.code == 'invalid-email') {
        message = "البريد الإلكتروني غير صالح";
      } else if (e.code == 'invalid-credential') {
        message = "بيانات تسجيل الدخول غير صحيحة";
      }

      showMessage(message);
    }

    setState(() {
      isLoading = false;
    });
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.red,
        content: Text(message, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f5f5),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // 🔥 Header
              Container(
                height: 320,
                width: double.infinity,

                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xff008000), Color(0xff0A642B)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),

                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(40),
                    bottomRight: Radius.circular(40),
                  ),
                ),

                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,

                  children: [
                    Icon(Icons.school, size: 90, color: Colors.white),

                    SizedBox(height: 20),

                    Text(
                      " إتقان ",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: 10),

                    /* Text(
                      "سجل دخولك وأكمل رحلتك التعليمية",
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),*/
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // ✅ Username / Email
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25),

                child: TextField(
                  controller: loginController,
                  textDirection: TextDirection.rtl,

                  decoration: InputDecoration(
                    hintText: "اسم المستخدم أو البريد الإلكتروني",

                    prefixIcon: const Icon(
                      Icons.person,
                      color: Color(0xff0A642B),
                    ),

                    filled: true,
                    fillColor: Colors.white,

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // 🔑 Password
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25),

                child: TextField(
                  controller: passwordController,
                  obscureText: true,
                  textDirection: TextDirection.rtl,

                  decoration: InputDecoration(
                    hintText: "كلمة المرور",

                    prefixIcon: const Icon(
                      Icons.lock,
                      color: Color(0xff0A642B),
                    ),

                    filled: true,
                    fillColor: Colors.white,

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // 🔥 زر تسجيل الدخول
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25),

                child: SizedBox(
                  width: double.infinity,
                  height: 55,

                  child: ElevatedButton(
                    onPressed: isLoading ? null : login,

                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff0A642B),

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),

                    child: isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            "تسجيل الدخول",
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // ✅ إنشاء حساب
              Row(
                mainAxisAlignment: MainAxisAlignment.center,

                children: [
                  const Text("ليس لديك حساب؟"),

                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RegisterScreen(),
                        ),
                      );
                    },

                    child: const Text(
                      "إنشاء حساب",
                      style: TextStyle(
                        color: Color(0xff0A642B),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
