import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final usernameController = TextEditingController();
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final ageController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLoading = false;

  String? selectedCity;

  final List<String> syrianCities = [
    "دمشق",
    "ريف دمشق",
    "حلب",
    "حمص",
    "حماة",
    "اللاذقية",
    "طرطوس",
    "إدلب",
    "درعا",
    "السويداء",
    "دير الزور",
    "الرقة",
    "الحسكة",
    "القنيطرة",
  ];

  @override
  void dispose() {
    usernameController.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    ageController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  bool isStrongPassword(String password) {
    final regex = RegExp(
      r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&]).{8,}$',
    );

    return regex.hasMatch(password);
  }

  Future<void> register() async {
    final username = usernameController.text.trim();
    final firstName = firstNameController.text.trim();
    final lastName = lastNameController.text.trim();
    final age = ageController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (username.isEmpty ||
        firstName.isEmpty ||
        lastName.isEmpty ||
        age.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        selectedCity == null) {
      showMessage("يرجى تعبئة جميع الحقول");
      return;
    }

    if (username.contains(" ")) {
      showMessage("اسم المستخدم يجب ألا يحتوي على فراغات");
      return;
    }

    if (username.length < 4) {
      showMessage("اسم المستخدم قصير جدًا");
      return;
    }

    if (!RegExp(r'^[0-9]+$').hasMatch(age)) {
      showMessage("العمر يجب أن يحتوي على أرقام فقط");
      return;
    }

    if (!email.contains("@") || !email.contains(".")) {
      showMessage("البريد الإلكتروني غير صالح");
      return;
    }

    if (!isStrongPassword(password)) {
      showMessage(
        "كلمة المرور يجب أن تحتوي على:\n"
        "أحرف كبيرة وصغيرة وأرقام ورمز خاص",
      );
      return;
    }

    try {
      setState(() {
        isLoading = true;
      });

      final usernameCheck = await FirebaseFirestore.instance
          .collection('users')
          .where('username', isEqualTo: username)
          .get();

      if (usernameCheck.docs.isNotEmpty) {
        showMessage("اسم المستخدم مستخدم مسبقًا");

        setState(() {
          isLoading = false;
        });

        return;
      }

      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);

      await FirebaseFirestore.instance
          .collection('users')
          .doc(credential.user!.uid)
          .set({
            'username': username,
            'firstName': firstName,
            'lastName': lastName,
            'age': int.parse(age),
            'city': selectedCity,
            'email': email,
            'role': 'user',
            'createdAt': Timestamp.now(),
          });

      showSuccessMessage("تم إنشاء الحساب بنجاح 🎉");

      await Future.delayed(const Duration(seconds: 1));

      if (mounted) {
        Navigator.pop(context);
      }
    } on FirebaseAuthException catch (e) {
      String message = "حدث خطأ";

      if (e.code == 'email-already-in-use') {
        message = "البريد الإلكتروني مستخدم مسبقًا";
      } else if (e.code == 'invalid-email') {
        message = "صيغة البريد الإلكتروني غير صحيحة";
      } else if (e.code == 'weak-password') {
        message = "كلمة المرور ضعيفة جدًا";
      }

      showMessage(message);
    } catch (e) {
      showMessage("حدث خطأ غير متوقع");
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.red,
        content: Text(message, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  void showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.green,
        content: Text(message, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget buildTextField({
    required TextEditingController controller,
    required String hint,
    bool obscure = false,
    TextInputType type = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: type,
        textDirection: TextDirection.rtl,
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f5f5),

      appBar: AppBar(
        backgroundColor: const Color(0xff0A642B),
        title: const Text("إنشاء حساب", style: TextStyle(color: Colors.white)),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [
            buildTextField(
              controller: usernameController,
              hint: "اسم المستخدم",
            ),

            buildTextField(
              controller: firstNameController,
              hint: "الاسم الأول",
            ),

            buildTextField(
              controller: lastNameController,
              hint: "الاسم الثاني",
            ),

            buildTextField(
              controller: ageController,
              hint: "العمر",
              type: TextInputType.number,
            ),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),

              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedCity,
                  hint: const Text("اختر المحافظة"),
                  isExpanded: true,

                  items: syrianCities.map((city) {
                    return DropdownMenuItem(value: city, child: Text(city));
                  }).toList(),

                  onChanged: (value) {
                    setState(() {
                      selectedCity = value;
                    });
                  },
                ),
              ),
            ),

            const SizedBox(height: 15),

            buildTextField(
              controller: emailController,
              hint: "البريد الإلكتروني",
              type: TextInputType.emailAddress,
            ),

            buildTextField(
              controller: passwordController,
              hint: "كلمة المرور",
              obscure: true,
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 55,

              child: ElevatedButton(
                onPressed: isLoading ? null : register,

                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff0A642B),

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),

                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "إنشاء الحساب",
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
