import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  // ✅ تسجيل الخروج
  void logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xfff4f6f9),

      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(user!.uid)
              .snapshots(),

          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xff0A642B)),
              );
            }

            if (!snapshot.hasData || !snapshot.data!.exists) {
              return const Center(child: Text("المستخدم غير موجود"));
            }

            final data = snapshot.data!.data() as Map<String, dynamic>;

            return SingleChildScrollView(
              child: Column(
                children: [
                  // 🔥 HEADER
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.only(
                      top: 40,
                      bottom: 35,
                      left: 25,
                      right: 25,
                    ),

                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xff008000), Color(0xff0A642B)],

                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),

                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(35),
                        bottomRight: Radius.circular(35),
                      ),
                    ),

                    child: Column(
                      children: [
                        // ⚙️ زر الإعدادات
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,

                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),

                                borderRadius: BorderRadius.circular(15),
                              ),

                              child: IconButton(
                                onPressed: () {},

                                icon: const Icon(
                                  Icons.settings,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // 👤 الصورة
                        Stack(
                          children: [
                            Container(
                              width: 130,
                              height: 130,

                              decoration: BoxDecoration(
                                color: Colors.white,

                                borderRadius: BorderRadius.circular(100),

                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.15),
                                    blurRadius: 15,
                                  ),
                                ],
                              ),

                              child: const Icon(
                                Icons.person,
                                size: 75,
                                color: Color(0xff0A642B),
                              ),
                            ),

                            Positioned(
                              bottom: 5,
                              right: 5,

                              child: Container(
                                padding: const EdgeInsets.all(8),

                                decoration: BoxDecoration(
                                  color: const Color(0xff0A642B),

                                  borderRadius: BorderRadius.circular(50),

                                  border: Border.all(
                                    color: Colors.white,
                                    width: 3,
                                  ),
                                ),

                                child: const Icon(
                                  Icons.camera_alt,
                                  size: 18,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // 👤 اسم المستخدم
                        Text(
                          data['username'] ?? "User",

                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 8),

                        // 📧 البريد
                        Text(
                          data['email'] ?? "",

                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 16,
                          ),
                        ),

                        const SizedBox(height: 20),

                        // 🔥 ROLE
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),

                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),

                            borderRadius: BorderRadius.circular(30),
                          ),

                          child: Text(
                            (data['role'] ?? "user").toUpperCase(),

                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  // 🔥 الإحصائيات
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),

                    child: Row(
                      children: [
                        Expanded(
                          child: statCard(
                            icon: Icons.school,
                            title: "الكورسات",
                            value: "12",
                          ),
                        ),

                        const SizedBox(width: 15),

                        Expanded(
                          child: statCard(
                            icon: Icons.favorite,
                            title: "المفضلة",
                            value: "8",
                          ),
                        ),

                        const SizedBox(width: 15),

                        Expanded(
                          child: statCard(
                            icon: Icons.star,
                            title: "التقييم",
                            value: "4.9",
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // 🔥 معلومات الحساب
                  sectionTitle("المعلومات الشخصية"),

                  infoCard(
                    Icons.person,
                    "الاسم الأول",
                    data['firstName'] ?? "-",
                  ),

                  infoCard(
                    Icons.person_outline,
                    "الاسم الثاني",
                    data['lastName'] ?? "-",
                  ),

                  infoCard(Icons.cake, "العمر", data['age'].toString()),

                  infoCard(
                    Icons.location_city,
                    "المحافظة",
                    data['city'] ?? "-",
                  ),

                  const SizedBox(height: 25),

                  // 🔥 الكورسات المشتراة
                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('purchases')
                        .doc(user.uid)
                        .collection('courses')
                        .snapshots(),

                    builder: (context, courseSnapshot) {
                      int count = 0;

                      if (courseSnapshot.hasData) {
                        count = courseSnapshot.data!.docs.length;
                      }

                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20),

                        padding: const EdgeInsets.all(22),

                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xff0A642B), Color(0xff008000)],
                          ),

                          borderRadius: BorderRadius.circular(25),

                          boxShadow: [
                            BoxShadow(
                              color: Colors.green.withOpacity(0.25),
                              blurRadius: 15,
                            ),
                          ],
                        ),

                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(15),

                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),

                                borderRadius: BorderRadius.circular(18),
                              ),

                              child: const Icon(
                                Icons.play_circle_fill,
                                color: Colors.white,
                                size: 35,
                              ),
                            ),

                            const SizedBox(width: 18),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,

                                children: [
                                  const Text(
                                    "الكورسات المشتراة",

                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 16,
                                    ),
                                  ),

                                  const SizedBox(height: 5),

                                  Text(
                                    "$count كورس",

                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 26,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 30),

                  // 🔥 الخيارات
                  sectionTitle("الإعدادات"),

                  profileButton(
                    icon: Icons.edit,
                    title: "تعديل الحساب",
                    onTap: () {},
                  ),

                  profileButton(
                    icon: Icons.lock,
                    title: "تغيير كلمة المرور",
                    onTap: () {},
                  ),

                  profileButton(
                    icon: Icons.favorite,
                    title: "المفضلة",
                    onTap: () {},
                  ),

                  profileButton(
                    icon: Icons.support_agent,
                    title: "الدعم الفني",
                    onTap: () {},
                  ),

                  profileButton(
                    icon: Icons.info,
                    title: "حول التطبيق",
                    onTap: () {},
                  ),

                  profileButton(
                    icon: Icons.logout,
                    title: "تسجيل الخروج",
                    color: Colors.red,
                    onTap: () {
                      logout(context);
                    },
                  ),

                  const SizedBox(height: 35),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // 🔥 عنوان القسم
  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),

      child: Row(
        children: [
          Text(
            title,

            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xff0A642B),
            ),
          ),
        ],
      ),
    );
  }

  // 🔥 بطاقة الإحصائيات
  Widget statCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 22),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(22),

        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10),
        ],
      ),

      child: Column(
        children: [
          Icon(icon, color: const Color(0xff0A642B), size: 32),

          const SizedBox(height: 12),

          Text(
            value,

            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 5),

          Text(title, style: TextStyle(color: Colors.grey[600])),
        ],
      ),
    );
  }

  // 🔥 بطاقة المعلومات
  Widget infoCard(IconData icon, String title, String value) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(22),

        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12),
        ],
      ),

      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),

            decoration: BoxDecoration(
              color: const Color(0xff0A642B).withOpacity(0.1),

              borderRadius: BorderRadius.circular(15),
            ),

            child: Icon(icon, color: const Color(0xff0A642B)),
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  title,

                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                ),

                const SizedBox(height: 5),

                Text(
                  value,

                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 🔥 الأزرار
  Widget profileButton({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color color = const Color(0xff0A642B),
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),

      child: ElevatedButton(
        onPressed: onTap,

        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,

          elevation: 0,

          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 18),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),

        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),

              decoration: BoxDecoration(
                color: color.withOpacity(0.1),

                borderRadius: BorderRadius.circular(14),
              ),

              child: Icon(icon, color: color),
            ),

            const SizedBox(width: 16),

            Expanded(
              child: Text(
                title,

                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            Icon(Icons.arrow_forward_ios, color: Colors.grey[500], size: 18),
          ],
        ),
      ),
    );
  }
}
