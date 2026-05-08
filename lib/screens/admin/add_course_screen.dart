import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AddCourseScreen extends StatefulWidget {
  const AddCourseScreen({super.key});

  @override
  State<AddCourseScreen> createState() => _AddCourseScreenState();
}

class _AddCourseScreenState extends State<AddCourseScreen> {
  final _formKey = GlobalKey<FormState>();

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final imageController = TextEditingController();
  final priceController = TextEditingController();
  final teacherController = TextEditingController();
  final durationController = TextEditingController();
  final categoryController = TextEditingController();
  final whatsappController = TextEditingController();

  bool isLoading = false;
  bool isFree = false;

  final List<String> categories = [
    "برمجة",
    "تصميم",
    "ذكاء اصطناعي",
    "تسويق",
    "أمن سيبراني",
    "تطوير تطبيقات",
  ];

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    imageController.dispose();
    priceController.dispose();
    teacherController.dispose();
    durationController.dispose();
    categoryController.dispose();
    whatsappController.dispose();
    super.dispose();
  }

  Future<void> addCourse() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      setState(() => isLoading = true);

      final courseRef = FirebaseFirestore.instance.collection('courses').doc();

      final category = categoryController.text.trim();

      await courseRef.set({
        'courseId': courseRef.id,
        'title': titleController.text.trim(),
        'description': descriptionController.text.trim(),
        'image': imageController.text.trim(),
        'teacher': teacherController.text.trim(),
        'duration': durationController.text.trim(),
        'category': category,
        'whatsapp': whatsappController.text.trim(),
        'price': isFree ? 0 : int.parse(priceController.text.trim()),
        'isFree': isFree,
        'students': 0,
        'rating': 5.0,
        'createdAt': Timestamp.now(),
      });

      // حفظ التصنيف
      final categoryDoc = FirebaseFirestore.instance
          .collection('categories')
          .doc(category);

      if (!(await categoryDoc.get()).exists) {
        await categoryDoc.set({'name': category, 'createdAt': Timestamp.now()});
      }

      showMessage("تم إضافة الكورس بنجاح ✅");
      clearFields();
    } catch (e) {
      showMessage("حدث خطأ أثناء إضافة الكورس");
    }

    setState(() => isLoading = false);
  }

  void clearFields() {
    titleController.clear();
    descriptionController.clear();
    imageController.clear();
    teacherController.clear();
    durationController.clear();
    categoryController.clear();
    priceController.clear();
    whatsappController.clear();

    setState(() => isFree = false);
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
    bool enabled = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: type,
        enabled: enabled,
        validator: (value) =>
            value == null || value.isEmpty ? "هذا الحقل مطلوب" : null,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon, color: const Color(0xff0A642B)),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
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
        title: const Text("إضافة كورس", style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),

      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Column(
            children: [
              buildField(
                hint: "اسم الكورس",
                controller: titleController,
                icon: Icons.menu_book,
              ),

              buildField(
                hint: "الوصف",
                controller: descriptionController,
                icon: Icons.description,
                maxLines: 3,
              ),

              buildField(
                hint: "المدرب",
                controller: teacherController,
                icon: Icons.person,
              ),

              buildField(
                hint: "مدة الكورس",
                controller: durationController,
                icon: Icons.timer,
              ),

              buildField(
                hint: "رابط الصورة",
                controller: imageController,
                icon: Icons.image,
              ),

              buildField(
                hint: "واتساب المعهد",
                controller: whatsappController,
                icon: Icons.phone,
              ),

              buildField(
                hint: "التصنيف",
                controller: categoryController,
                icon: Icons.category,
              ),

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
                onPressed: isLoading ? null : addCourse,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff0A642B),
                  minimumSize: const Size(double.infinity, 55),
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("إضافة الكورس"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
