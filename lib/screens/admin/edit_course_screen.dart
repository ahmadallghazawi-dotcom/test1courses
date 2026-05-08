import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class EditCourseScreen extends StatefulWidget {
  final String courseId;
  final Map<String, dynamic> course;

  const EditCourseScreen({
    super.key,
    required this.courseId,
    required this.course,
  });

  @override
  State<EditCourseScreen> createState() => _EditCourseScreenState();
}

class _EditCourseScreenState extends State<EditCourseScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController titleController;
  late TextEditingController descriptionController;
  late TextEditingController imageController;
  late TextEditingController priceController;
  late TextEditingController teacherController;
  late TextEditingController durationController;
  late TextEditingController categoryController;

  bool isLoading = false;
  bool isFree = false;

  @override
  void initState() {
    super.initState();

    final course = widget.course;

    titleController = TextEditingController(text: course['title'] ?? '');
    descriptionController = TextEditingController(
      text: course['description'] ?? '',
    );
    imageController = TextEditingController(text: course['image'] ?? '');
    priceController = TextEditingController(
      text: (course['price'] ?? 0).toString(),
    );
    teacherController = TextEditingController(text: course['teacher'] ?? '');
    durationController = TextEditingController(text: course['duration'] ?? '');
    categoryController = TextEditingController(text: course['category'] ?? '');

    isFree = course['isFree'] ?? false;
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    imageController.dispose();
    priceController.dispose();
    teacherController.dispose();
    durationController.dispose();
    categoryController.dispose();
    super.dispose();
  }

  Future<void> updateCourse() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      setState(() => isLoading = true);

      await FirebaseFirestore.instance
          .collection('courses')
          .doc(widget.courseId)
          .update({
            'title': titleController.text.trim(),
            'description': descriptionController.text.trim(),
            'image': imageController.text.trim(),
            'price': isFree ? 0 : int.parse(priceController.text),
            'teacher': teacherController.text.trim(),
            'duration': durationController.text.trim(),
            'category': categoryController.text.trim(),
            'isFree': isFree,
            'updatedAt': Timestamp.now(),
          });

      showMessage("تم تعديل الكورس بنجاح ✅");
      Navigator.pop(context);
    } catch (e) {
      showMessage("حدث خطأ أثناء التعديل");
    }

    setState(() => isLoading = false);
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xff0A642B),
        content: Text(message, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget buildField({
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    int maxLines = 1,
    TextInputType type = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: type,
        validator: (value) =>
            value == null || value.isEmpty ? "هذا الحقل مطلوب" : null,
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

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Color(0xff0A642B),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f6f9),

      appBar: AppBar(
        backgroundColor: const Color(0xff0A642B),
        title: const Text(
          "تعديل الكورس",
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
      ),

      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              // صورة
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.network(
                  imageController.text,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const Icon(Icons.image, size: 80),
                ),
              ),

              const SizedBox(height: 25),

              sectionTitle("معلومات الكورس"),

              buildField(
                hint: "اسم الكورس",
                controller: titleController,
                icon: Icons.menu_book,
              ),

              buildField(
                hint: "الوصف",
                controller: descriptionController,
                icon: Icons.description,
                maxLines: 4,
              ),

              buildField(
                hint: "التصنيف",
                controller: categoryController,
                icon: Icons.category,
              ),

              buildField(
                hint: "المدرب",
                controller: teacherController,
                icon: Icons.person,
              ),

              buildField(
                hint: "المدة",
                controller: durationController,
                icon: Icons.timer,
              ),

              sectionTitle("الروابط"),

              buildField(
                hint: "رابط الصورة",
                controller: imageController,
                icon: Icons.image,
              ),

              sectionTitle("السعر"),

              SwitchListTile(
                value: isFree,
                onChanged: (v) => setState(() => isFree = v),
                title: const Text("كورس مجاني"),
              ),

              if (!isFree)
                buildField(
                  hint: "السعر",
                  controller: priceController,
                  icon: Icons.attach_money,
                  type: TextInputType.number,
                ),

              const SizedBox(height: 30),

              ElevatedButton(
                onPressed: isLoading ? null : updateCourse,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff0A642B),
                  minimumSize: const Size(double.infinity, 55),
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("حفظ التعديلات"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
