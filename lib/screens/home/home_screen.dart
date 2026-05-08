import 'package:courses/screens/courses/course_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedCategory = "الكل";

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xfff5f5f5),

      body: SafeArea(
        child: Column(
          children: [
            // ================= HEADER =================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 25, 20, 25),

              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xff008000), Color(0xff0A642B)],
                ),

                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(35),
                  bottomRight: Radius.circular(35),
                ),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  const Text(
                    "الكورسات",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 25),

                  // ================= CATEGORIES =================
                  SizedBox(
                    height: 48,

                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('categories')
                          .snapshots(),

                      builder: (context, snapshot) {
                        List<String> categories = ["الكل"];

                        if (snapshot.hasData) {
                          categories.addAll(
                            snapshot.data!.docs.map(
                              (doc) => doc['name'].toString(),
                            ),
                          );
                        }

                        return ListView.builder(
                          scrollDirection: Axis.horizontal,

                          itemCount: categories.length,

                          itemBuilder: (context, index) {
                            final category = categories[index];

                            final isSelected = selectedCategory == category;

                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  selectedCategory = category;
                                });
                              },

                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 250),

                                margin: const EdgeInsets.only(right: 12),

                                padding: const EdgeInsets.symmetric(
                                  horizontal: 22,
                                  vertical: 12,
                                ),

                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.white.withOpacity(0.18),

                                  borderRadius: BorderRadius.circular(30),
                                ),

                                child: Text(
                                  category,

                                  style: TextStyle(
                                    color: isSelected
                                        ? const Color(0xff0A642B)
                                        : Colors.white,

                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            // ================= COURSES =================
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
                    return const Center(child: Text("حدث خطأ"));
                  }

                  final allCourses = snapshot.data!.docs;

                  final courses = selectedCategory == "الكل"
                      ? allCourses
                      : allCourses.where((course) {
                          final data = course.data() as Map<String, dynamic>;

                          return data['category'] == selectedCategory;
                        }).toList();

                  if (courses.isEmpty) {
                    return const Center(
                      child: Text(
                        "لا يوجد كورسات",
                        style: TextStyle(fontSize: 18),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),

                    itemCount: courses.length,

                    itemBuilder: (context, index) {
                      final course = courses[index];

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
                          margin: const EdgeInsets.only(bottom: 18),

                          decoration: BoxDecoration(
                            color: Colors.white,

                            borderRadius: BorderRadius.circular(24),

                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),

                                blurRadius: 12,

                                offset: const Offset(0, 5),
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
                                      top: Radius.circular(24),
                                    ),

                                    child: image.isEmpty
                                        ? Container(
                                            height: 190,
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

                                            height: 190,
                                            width: double.infinity,

                                            fit: BoxFit.cover,

                                            errorBuilder:
                                                (context, error, stackTrace) {
                                                  return Container(
                                                    height: 190,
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

                                  // ================= FAVORITE =================
                                  Positioned(
                                    top: 12,
                                    right: 12,

                                    child: StreamBuilder<DocumentSnapshot>(
                                      stream: FirebaseFirestore.instance
                                          .collection('favorites')
                                          .doc(user!.uid)
                                          .collection('courses')
                                          .doc(course.id)
                                          .snapshots(),

                                      builder: (context, favSnapshot) {
                                        bool isFavorite =
                                            favSnapshot.data?.exists ?? false;

                                        return GestureDetector(
                                          onTap: () async {
                                            final favRef = FirebaseFirestore
                                                .instance
                                                .collection('favorites')
                                                .doc(user.uid)
                                                .collection('courses')
                                                .doc(course.id);

                                            if (isFavorite) {
                                              await favRef.delete();
                                            } else {
                                              await favRef.set(data);
                                            }
                                          },

                                          child: Container(
                                            padding: const EdgeInsets.all(10),

                                            decoration: BoxDecoration(
                                              color: Colors.white,

                                              borderRadius:
                                                  BorderRadius.circular(100),
                                            ),

                                            child: Icon(
                                              isFavorite
                                                  ? Icons.favorite
                                                  : Icons.favorite_border,

                                              color: Colors.red,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),

                              // ================= INFO =================
                              Padding(
                                padding: const EdgeInsets.all(16),

                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,

                                  children: [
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
                                        data['category'] ?? "",

                                        style: const TextStyle(
                                          color: Color(0xff0A642B),

                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),

                                    const SizedBox(height: 12),

                                    Text(
                                      data['title'] ?? "",

                                      style: const TextStyle(
                                        fontSize: 23,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),

                                    const SizedBox(height: 10),

                                    Text(
                                      data['description'] ?? "",

                                      maxLines: 2,

                                      overflow: TextOverflow.ellipsis,

                                      style: TextStyle(
                                        color: Colors.grey[700],
                                        height: 1.5,
                                        fontSize: 15,
                                      ),
                                    ),

                                    const SizedBox(height: 18),

                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,

                                      children: [
                                        Text(
                                          "\$${data['price']}",

                                          style: const TextStyle(
                                            color: Color(0xff008000),

                                            fontSize: 28,

                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),

                                        const Icon(
                                          Icons.arrow_forward_ios,
                                          color: Color(0xff0A642B),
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
            ),
          ],
        ),
      ),
    );
  }
}
