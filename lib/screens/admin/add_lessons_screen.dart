import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AddLessonsScreen extends StatefulWidget {
  final String courseId;

  const AddLessonsScreen({super.key, required this.courseId});

  @override
  State<AddLessonsScreen> createState() => _AddLessonsScreenState();
}

class _AddLessonsScreenState extends State<AddLessonsScreen> {
  final titleController = TextEditingController();
  final videoController = TextEditingController();

  bool isLoading = false;

  // 🔥 إضافة درس
  Future<void> addLesson() async {
    if (titleController.text.isEmpty || videoController.text.isEmpty) {
      showMessage("يرجى تعبئة جميع الحقول");
      return;
    }

    try {
      setState(() => isLoading = true);

      final lessonsRef = FirebaseFirestore.instance
          .collection('courses')
          .doc(widget.courseId)
          .collection('lessons');

      final snapshot = await lessonsRef.get();

      int order = snapshot.docs.length + 1;

      await lessonsRef.add({
        'title': titleController.text.trim(),
        'videoUrl': videoController.text.trim(),
        'order': order,
        'createdAt': Timestamp.now(),
      });

      titleController.clear();
      videoController.clear();

      showMessage("تم إضافة الدرس بنجاح ✅");
    } catch (e) {
      showMessage("حدث خطأ أثناء الإضافة");
    }

    setState(() => isLoading = false);
  }

  // 🔥 حذف درس
  Future<void> deleteLesson(String id) async {
    await FirebaseFirestore.instance
        .collection('courses')
        .doc(widget.courseId)
        .collection('lessons')
        .doc(id)
        .delete();

    showMessage("تم حذف الدرس");
  }

  void showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xff0A642B),
        content: Text(msg, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget buildField({
    required String hint,
    required TextEditingController controller,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon, color: const Color(0xff0A642B)),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f7fa),

      appBar: AppBar(
        backgroundColor: const Color(0xff0A642B),
        title: const Text("إدارة الدروس",
            style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),

      body: Column(
        children: [
          // 🔥 إضافة درس
          Container(
            padding: const EdgeInsets.all(20),
            margin: const EdgeInsets.all(16),

            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                )
              ],
            ),

            child: Column(
              children: [
                buildField(
                  hint: "اسم الدرس",
                  controller: titleController,
                  icon: Icons.menu_book,
                ),

                buildField(
                  hint: "رابط الفيديو (Google Drive)",
                  controller: videoController,
                  icon: Icons.link,
                ),

                const SizedBox(height: 10),

                ElevatedButton(
                  onPressed: isLoading ? null : addLesson,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff0A642B),
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("إضافة درس"),
                ),
              ],
            ),
          ),

          // 🔥 قائمة الدروس
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('courses')
                  .doc(widget.courseId)
                  .collection('lessons')
                  .orderBy('order')
                  .snapshots(),

              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final lessons = snapshot.data!.docs;

                if (lessons.isEmpty) {
                  return const Center(child: Text("لا يوجد دروس"));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: lessons.length,

                  itemBuilder: (context, index) {
                    final lesson = lessons[index];
                    final data = lesson.data() as Map<String, dynamic>;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 15),
                      padding: const EdgeInsets.all(16),

                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 10,
                          )
                        ],
                      ),

                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor:
                                const Color(0xff0A642B).withOpacity(0.1),
                            child: Text("${data['order']}"),
                          ),

                          const SizedBox(width: 15),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  data['title'],
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  data['videoUrl'],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: Colors.grey[600]),
                                ),
                              ],
                            ),
                          ),

                          IconButton(
                            onPressed: () => deleteLesson(lesson.id),
                            icon: const Icon(Icons.delete, color: Colors.red),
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