import 'package:courses/screens/admin/manage_coupons_screen.dart';
import 'package:courses/screens/admin/manage_courses_screen.dart';
import 'package:courses/screens/admin/manage_users_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'add_course_screen.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f5f5),

      appBar: AppBar(
        backgroundColor: const Color(0xff0A642B),

        title: const Text(
          "لوحة تحكم الأدمن",
          style: TextStyle(color: Colors.white),
        ),

        centerTitle: true,

        actions: [
          IconButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (_) {
                  return AlertDialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),

                    title: const Text(
                      "تسجيل الخروج",
                      textAlign: TextAlign.center,
                    ),

                    content: const Text(
                      "هل تريد تسجيل الخروج؟",
                      textAlign: TextAlign.center,
                    ),

                    actionsAlignment: MainAxisAlignment.center,

                    actions: [
                      ElevatedButton(
                        onPressed: () async {
                          Navigator.pop(context);

                          await FirebaseAuth.instance.signOut();
                        },

                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),

                        child: const Text(
                          "نعم",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),

                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },

                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey,
                        ),

                        child: const Text(
                          "لا",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  );
                },
              );
            },

            icon: const Icon(Icons.logout, color: Colors.white),
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: GridView.count(
          crossAxisCount: 2,

          crossAxisSpacing: 15,
          mainAxisSpacing: 15,

          children: [
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddCourseScreen()),
                );
              },

              child: adminCard(
                title: "إضافة كورس",
                icon: Icons.add_box,
                color: Colors.green,
              ),
            ),

            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ManageCoursesScreen(),
                  ),
                );
              },

              child: adminCard(
                title: "إدارة الكورسات",
                icon: Icons.school,
                color: Colors.orange,
              ),
            ),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ManageUsersScreen()),
                );
              },

              child: adminCard(
                title: "إدارة المستخدمين",
                icon: Icons.people,
                color: Colors.blue,
              ),
            ),

            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ManageCouponsScreen(),
                  ),
                );
              },

              child: adminCard(
                title: "إدارة الكوبونات",
                icon: Icons.discount,
                color: Colors.deepPurple,
              ),
            ),

            adminCard(
              title: "الإحصائيات",
              icon: Icons.bar_chart,
              color: Colors.purple,
            ),
          ],
        ),
      ),
    );
  }

  Widget adminCard({
    required String title,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(20),

        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),

      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,

        children: [
          CircleAvatar(
            radius: 35,
            backgroundColor: color.withOpacity(0.15),

            child: Icon(icon, color: color, size: 35),
          ),

          const SizedBox(height: 20),

          Text(
            title,

            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
