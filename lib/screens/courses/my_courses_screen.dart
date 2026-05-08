import 'package:courses/screens/courses/course_details_screen.dart';
import 'package:flutter/material.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MyCoursesScreen extends StatelessWidget {
  const MyCoursesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xfff5f5f5),

      appBar: AppBar(
        backgroundColor: const Color(0xff0A642B),

        elevation: 0,

        centerTitle: true,

        title: const Text(
          "كورساتي",

          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('purchases')
            .doc(user!.uid)
            .collection('courses')
            .snapshots(),

        builder: (context, snapshot) {
          // 🔥 تحميل
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // ❌ خطأ
          if (snapshot.hasError) {
            return const Center(child: Text("حدث خطأ"));
          }

          final courses = snapshot.data!.docs;

          // 📭 لا يوجد كورسات
          if (courses.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,

                children: [
                  Icon(
                    Icons.menu_book_rounded,

                    size: 90,

                    color: Colors.grey[400],
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    "لم تقم بشراء أي كورس بعد",

                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    "ابدأ رحلتك التعليمية الآن 🚀",

                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          // ✅ عرض الكورسات
          return ListView.builder(
            padding: const EdgeInsets.all(16),

            itemCount: courses.length,

            itemBuilder: (context, index) {
              final course = courses[index];

              return Container(
                margin: const EdgeInsets.only(bottom: 18),

                decoration: BoxDecoration(
                  color: Colors.white,

                  borderRadius: BorderRadius.circular(20),

                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),

                      blurRadius: 10,

                      offset: const Offset(0, 4),
                    ),
                  ],
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    // 🖼️ صورة الكورس
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),

                      child: Image.network(
                        course['image'],

                        height: 180,

                        width: double.infinity,

                        fit: BoxFit.cover,

                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: 180,

                            color: Colors.grey[300],

                            child: const Center(
                              child: Icon(Icons.broken_image, size: 50),
                            ),
                          );
                        },
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.all(15),

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          // 📚 اسم الكورس
                          Text(
                            course['title'],

                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 10),

                          // 💰 السعر
                          Text(
                            "\$${course['price']}",

                            style: const TextStyle(
                              color: Color(0xff008000),

                              fontSize: 18,

                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 15),

                          // 🔥 شريط التقدم
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,

                            children: [
                              const Text(
                                "تقدمك في الكورس",

                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),

                              const SizedBox(height: 8),

                              ClipRRect(
                                borderRadius: BorderRadius.circular(20),

                                child: LinearProgressIndicator(
                                  value: 0.3,

                                  minHeight: 10,

                                  backgroundColor: Colors.grey[300],

                                  valueColor: const AlwaysStoppedAnimation(
                                    Color(0xff0A642B),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 5),

                              const Text("30%"),
                            ],
                          ),

                          const SizedBox(height: 20),

                          // ▶️ متابعة التعلم
                          SizedBox(
                            width: double.infinity,
                            height: 50,

                            child: ElevatedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,

                                  MaterialPageRoute(
                                    builder: (_) => CourseDetailsScreen(
                                      course:
                                          course.data() as Map<String, dynamic>,
                                    ),
                                  ),
                                );
                              },

                              icon: const Icon(
                                Icons.play_arrow,
                                color: Colors.white,
                              ),

                              label: const Text(
                                "متابعة التعلم",

                                style: TextStyle(
                                  color: Colors.white,

                                  fontSize: 16,

                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xff0A642B),

                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
