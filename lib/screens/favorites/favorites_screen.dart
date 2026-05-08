import 'package:courses/screens/courses/course_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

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
          "المفضلة",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('favorites')
            .doc(user!.uid)
            .collection('courses')
            .snapshots(),

        builder: (context, snapshot) {
          // 🔄 تحميل
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // ❌ خطأ
          if (snapshot.hasError) {
            return const Center(child: Text("حدث خطأ أثناء تحميل المفضلة"));
          }

          final favorites = snapshot.data!.docs;

          // 📭 فارغة
          if (favorites.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(25),

                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,

                  children: [
                    Container(
                      width: 120,
                      height: 120,

                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(100),
                      ),

                      child: const Icon(
                        Icons.favorite_border,
                        size: 60,
                        color: Colors.red,
                      ),
                    ),

                    const SizedBox(height: 25),

                    const Text(
                      "لا يوجد كورسات بالمفضلة",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      "قم بإضافة الكورسات التي تحبها للوصول إليها بسرعة ❤️",
                      textAlign: TextAlign.center,

                      style: TextStyle(
                        color: Colors.grey[700],
                        height: 1.5,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          // ✅ عرض الكورسات
          return ListView.builder(
            padding: const EdgeInsets.all(16),

            itemCount: favorites.length,

            itemBuilder: (context, index) {
              final course = favorites[index];

              final data = course.data() as Map<String, dynamic>;

              final image = data['image']?.toString() ?? "";

              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,

                    MaterialPageRoute(
                      builder: (_) => CourseDetailsScreen(course: data),
                    ),
                  );
                },

                child: Container(
                  margin: const EdgeInsets.only(bottom: 20),

                  decoration: BoxDecoration(
                    color: Colors.white,

                    borderRadius: BorderRadius.circular(26),

                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      // ================= IMAGE =================
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(26),
                            ),

                            child: image.isEmpty
                                ? Container(
                                    height: 200,
                                    width: double.infinity,
                                    color: Colors.grey[300],

                                    child: const Center(
                                      child: Icon(
                                        Icons.image,
                                        size: 70,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  )
                                : Image.network(
                                    image,

                                    height: 200,
                                    width: double.infinity,

                                    fit: BoxFit.cover,

                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        height: 200,
                                        color: Colors.grey[300],

                                        child: const Center(
                                          child: Icon(
                                            Icons.broken_image,
                                            size: 70,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                          ),

                          // ❤️ حذف
                          Positioned(
                            top: 14,
                            right: 14,

                            child: GestureDetector(
                              onTap: () async {
                                await FirebaseFirestore.instance
                                    .collection('favorites')
                                    .doc(user.uid)
                                    .collection('courses')
                                    .doc(course.id)
                                    .delete();

                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("تم حذف الكورس من المفضلة"),
                                  ),
                                );
                              },

                              child: Container(
                                padding: const EdgeInsets.all(10),

                                decoration: BoxDecoration(
                                  color: Colors.white,

                                  borderRadius: BorderRadius.circular(100),
                                ),

                                child: const Icon(
                                  Icons.favorite,
                                  color: Colors.red,
                                  size: 28,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      // ================= CONTENT =================
                      Padding(
                        padding: const EdgeInsets.all(18),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            // 📚 التصنيف
                            if (data['category'] != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),

                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xff0A642B,
                                  ).withOpacity(0.1),

                                  borderRadius: BorderRadius.circular(30),
                                ),

                                child: Text(
                                  data['category'],

                                  style: const TextStyle(
                                    color: Color(0xff0A642B),

                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),

                            const SizedBox(height: 14),

                            // 📖 الاسم
                            Text(
                              data['title'] ?? "",

                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 10),

                            // 📝 الوصف
                            Text(
                              data['description'] ?? "",

                              maxLines: 2,

                              overflow: TextOverflow.ellipsis,

                              style: TextStyle(
                                color: Colors.grey[700],
                                fontSize: 15,
                                height: 1.5,
                              ),
                            ),

                            const SizedBox(height: 20),

                            // 💰 السعر + سهم
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,

                              children: [
                                Text(
                                  "\$${data['price']}",

                                  style: const TextStyle(
                                    color: Color(0xff008000),

                                    fontSize: 28,

                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                Container(
                                  padding: const EdgeInsets.all(12),

                                  decoration: BoxDecoration(
                                    color: const Color(0xff0A642B),

                                    borderRadius: BorderRadius.circular(14),
                                  ),

                                  child: const Icon(
                                    Icons.arrow_forward,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
