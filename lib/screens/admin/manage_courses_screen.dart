import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'edit_course_screen.dart';

class ManageCoursesScreen extends StatefulWidget {
  const ManageCoursesScreen({super.key});

  @override
  State<ManageCoursesScreen> createState() => _ManageCoursesScreenState();
}

class _ManageCoursesScreenState extends State<ManageCoursesScreen> {
  final TextEditingController searchController = TextEditingController();

  String searchQuery = "";

  // 🔥 حذف كورس
  Future<void> deleteCourse(String id, BuildContext context) async {
    try {
      await FirebaseFirestore.instance.collection('courses').doc(id).delete();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xff0A642B),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          content: const Text(
            "تم حذف الكورس بنجاح",
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          content: const Text(
            "حدث خطأ أثناء الحذف",
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }
  }

  // 🔥 نافذة الحذف
  void showDeleteDialog(String id, BuildContext context) {
    showDialog(
      context: context,

      builder: (_) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),

          title: const Text(
            "حذف الكورس",
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          content: const Text(
            "هل أنت متأكد من حذف هذا الكورس؟",
            textAlign: TextAlign.center,
          ),

          actionsAlignment: MainAxisAlignment.center,

          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);

                deleteCourse(id, context);
              },

              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),

              child: const Text("حذف", style: TextStyle(color: Colors.white)),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },

              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey.shade400,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),

              child: const Text("إلغاء", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  Widget buildInfoChip({
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),

      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(30),
      ),

      child: Row(
        mainAxisSize: MainAxisSize.min,

        children: [
          Icon(icon, color: color, size: 18),

          const SizedBox(width: 6),

          Text(
            text,
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f7fa),

      appBar: AppBar(
        backgroundColor: const Color(0xff0A642B),
        elevation: 0,

        centerTitle: true,

        title: const Text(
          "إدارة الكورسات",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),

      body: Column(
        children: [
          // 🔥 HEADER
          Container(
            width: double.infinity,

            padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),

            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xff0A642B), Color(0xff008000)],
              ),

              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),

            child: Column(
              children: [
                // 🔍 البحث
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),

                  child: TextField(
                    controller: searchController,

                    onChanged: (value) {
                      setState(() {
                        searchQuery = value.toLowerCase();
                      });
                    },

                    decoration: InputDecoration(
                      hintText: "ابحث عن كورس...",
                      hintStyle: TextStyle(color: Colors.grey[600]),

                      prefixIcon: const Icon(
                        Icons.search,
                        color: Color(0xff0A642B),
                      ),

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // 📊 إحصائية
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('courses')
                      .snapshots(),

                  builder: (context, snapshot) {
                    int count = 0;

                    if (snapshot.hasData) {
                      count = snapshot.data!.docs.length;
                    }

                    return Row(
                      children: [
                        const CircleAvatar(
                          radius: 26,
                          backgroundColor: Colors.white,

                          child: Icon(
                            Icons.school,
                            color: Color(0xff0A642B),
                            size: 28,
                          ),
                        ),

                        const SizedBox(width: 15),

                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            const Text(
                              "إجمالي الكورسات",
                              style: TextStyle(color: Colors.white70),
                            ),

                            const SizedBox(height: 4),

                            Text(
                              "$count كورس",

                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),

          // 🔥 LIST
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('courses')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),

              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return const Center(
                    child: Text("حدث خطأ أثناء تحميل البيانات"),
                  );
                }

                final allCourses = snapshot.data!.docs;

                final courses = allCourses.where((course) {
                  final data = course.data() as Map<String, dynamic>;

                  final title = data['title'].toString().toLowerCase();

                  return title.contains(searchQuery);
                }).toList();

                if (courses.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,

                      children: [
                        Icon(
                          Icons.search_off,
                          size: 90,
                          color: Colors.grey[400],
                        ),

                        const SizedBox(height: 18),

                        const Text(
                          "لا يوجد كورسات",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),

                  itemCount: courses.length,

                  itemBuilder: (context, index) {
                    final course = courses[index];

                    final data = course.data() as Map<String, dynamic>;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 20),

                      decoration: BoxDecoration(
                        color: Colors.white,

                        borderRadius: BorderRadius.circular(26),

                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          // 🖼️ الصورة
                          Stack(
                            children: [
                              ClipRRect(
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(26),
                                ),

                                child: Image.network(
                                  data['image'],

                                  width: double.infinity,
                                  height: 210,

                                  fit: BoxFit.cover,

                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      height: 210,
                                      color: Colors.grey[300],

                                      child: const Center(
                                        child: Icon(
                                          Icons.broken_image,
                                          size: 60,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),

                              Positioned(
                                top: 15,
                                right: 15,

                                child: buildInfoChip(
                                  icon: Icons.category,
                                  text: data['category'] ?? "عام",
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),

                          Padding(
                            padding: const EdgeInsets.all(18),

                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,

                              children: [
                                // 📚 الاسم
                                Text(
                                  data['title'],

                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 10),

                                // 📝 الوصف
                                Text(
                                  data['description'],

                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,

                                  style: TextStyle(
                                    color: Colors.grey[700],
                                    height: 1.6,
                                    fontSize: 15,
                                  ),
                                ),

                                const SizedBox(height: 18),

                                // 🔥 INFO
                                Wrap(
                                  spacing: 10,
                                  runSpacing: 10,

                                  children: [
                                    buildInfoChip(
                                      icon: Icons.person,
                                      text: data['teacher'] ?? "غير معروف",
                                      color: Colors.blue,
                                    ),

                                    buildInfoChip(
                                      icon: Icons.timer,
                                      text: data['duration'] ?? "غير محدد",
                                      color: Colors.orange,
                                    ),

                                    buildInfoChip(
                                      icon: Icons.attach_money,
                                      text: "${data['price']}",
                                      color: Colors.green,
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 25),

                                // 🔥 BUTTONS
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        onPressed: () {
                                          Navigator.push(
                                            context,

                                            MaterialPageRoute(
                                              builder: (_) => EditCourseScreen(
                                                courseId: course.id,
                                                course: data,
                                              ),
                                            ),
                                          );
                                        },

                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.blue,

                                          elevation: 0,

                                          padding: const EdgeInsets.symmetric(
                                            vertical: 15,
                                          ),

                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              16,
                                            ),
                                          ),
                                        ),

                                        icon: const Icon(
                                          Icons.edit,
                                          color: Colors.white,
                                        ),

                                        label: const Text(
                                          "تعديل",
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),

                                    const SizedBox(width: 12),

                                    Expanded(
                                      child: ElevatedButton.icon(
                                        onPressed: () {
                                          showDeleteDialog(course.id, context);
                                        },

                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.red,

                                          elevation: 0,

                                          padding: const EdgeInsets.symmetric(
                                            vertical: 15,
                                          ),

                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              16,
                                            ),
                                          ),
                                        ),

                                        icon: const Icon(
                                          Icons.delete,
                                          color: Colors.white,
                                        ),

                                        label: const Text(
                                          "حذف",
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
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
          ),
        ],
      ),
    );
  }
}
