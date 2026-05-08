import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ManageCouponsScreen extends StatefulWidget {
  const ManageCouponsScreen({super.key});

  @override
  State<ManageCouponsScreen> createState() => _ManageCouponsScreenState();
}

class _ManageCouponsScreenState extends State<ManageCouponsScreen> {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  String? selectedCourseId;
  String? selectedCourseTitle;

  bool isLoading = false;

  // ✅ توليد كوبون
  String generateCoupon() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';

    final random = Random();

    return List.generate(
      10,
      (index) => chars[random.nextInt(chars.length)],
    ).join();
  }

  // ✅ إنشاء كوبون
  Future<void> createCoupon() async {
    if (selectedCourseId == null || selectedCourseTitle == null) {
      showMessage("اختر كورس أولاً");

      return;
    }

    try {
      setState(() {
        isLoading = true;
      });

      final code = generateCoupon();

      await firestore.collection('coupons').add({
        'code': code,

        // ✅ بيانات الكورس
        'courseId': selectedCourseId,
        'courseTitle': selectedCourseTitle,

        // ✅ حالة الكوبون
        'used': false,
        'usedBy': '',

        // ✅ تاريخ
        'createdAt': Timestamp.now(),
      });

      showMessage("تم إنشاء الكوبون بنجاح 🎉");
    } catch (e) {
      showMessage("حدث خطأ أثناء إنشاء الكوبون");
    }

    setState(() {
      isLoading = false;
    });
  }

  // ✅ حذف كوبون
  Future<void> deleteCoupon(String id) async {
    await firestore.collection('coupons').doc(id).delete();

    showMessage("تم حذف الكوبون");
  }

  // ✅ نسخ كوبون
  void copyCoupon(String code) {
    Clipboard.setData(ClipboardData(text: code));

    showMessage("تم نسخ الكوبون");
  }

  // ✅ رسالة
  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xff0A642B),

        behavior: SnackBarBehavior.floating,

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),

        content: Text(message, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  // ✅ CARD
  Widget buildCouponCard(Map<String, dynamic> data, String id) {
    final bool used = data['used'] ?? false;

    return Container(
      margin: const EdgeInsets.only(bottom: 18),

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(24),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),

            blurRadius: 14,

            offset: const Offset(0, 5),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              Container(
                width: 62,
                height: 62,

                decoration: BoxDecoration(
                  color: used
                      ? Colors.red.withOpacity(0.1)
                      : const Color(0xff0A642B).withOpacity(0.1),

                  borderRadius: BorderRadius.circular(18),
                ),

                child: Icon(
                  used ? Icons.lock_outline : Icons.discount,

                  color: used ? Colors.red : const Color(0xff0A642B),

                  size: 30,
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      data['code'],

                      style: const TextStyle(
                        fontSize: 22,

                        fontWeight: FontWeight.bold,

                        letterSpacing: 2,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      data['courseTitle'] ?? "",

                      style: TextStyle(color: Colors.grey[700]),
                    ),
                  ],
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),

                decoration: BoxDecoration(
                  color: used
                      ? Colors.red.withOpacity(0.1)
                      : Colors.green.withOpacity(0.1),

                  borderRadius: BorderRadius.circular(30),
                ),

                child: Text(
                  used ? "مستخدم" : "جاهز",

                  style: TextStyle(
                    color: used ? Colors.red : Colors.green,

                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    copyCoupon(data['code']);
                  },

                  icon: const Icon(Icons.copy_rounded, color: Colors.white),

                  label: const Text(
                    "نسخ",

                    style: TextStyle(color: Colors.white),
                  ),

                  style: ElevatedButton.styleFrom(
                    elevation: 0,

                    backgroundColor: const Color(0xff0A642B),

                    padding: const EdgeInsets.symmetric(vertical: 15),

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    deleteCoupon(id);
                  },

                  icon: const Icon(Icons.delete_outline, color: Colors.white),

                  label: const Text(
                    "حذف",

                    style: TextStyle(color: Colors.white),
                  ),

                  style: ElevatedButton.styleFrom(
                    elevation: 0,

                    backgroundColor: Colors.red,

                    padding: const EdgeInsets.symmetric(vertical: 15),

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f6f8),

      appBar: AppBar(
        elevation: 0,

        backgroundColor: const Color(0xff0A642B),

        centerTitle: true,

        title: const Text(
          "إدارة الكوبونات",

          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),

      body: Column(
        children: [
          // ✅ HEADER
          Container(
            width: double.infinity,

            padding: const EdgeInsets.all(22),

            decoration: const BoxDecoration(
              color: Color(0xff0A642B),

              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                const Text(
                  "إنشاء كوبون جديد",

                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  "اختر الكورس ثم أنشئ كوبون تفعيل للطالب",

                  style: TextStyle(color: Colors.white70, height: 1.5),
                ),

                const SizedBox(height: 25),

                // ✅ اختيار الكورس
                StreamBuilder<QuerySnapshot>(
                  stream: firestore.collection('courses').snapshots(),

                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final courses = snapshot.data!.docs;

                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),

                      decoration: BoxDecoration(
                        color: Colors.white,

                        borderRadius: BorderRadius.circular(18),
                      ),

                      child: DropdownButtonHideUnderline(
                        child: DropdownButton(
                          isExpanded: true,

                          value: selectedCourseId,

                          hint: const Text("اختر الكورس"),

                          items: courses.map((course) {
                            final data = course.data() as Map<String, dynamic>;

                            return DropdownMenuItem(
                              value: course.id,

                              child: Text(data['title']),
                            );
                          }).toList(),

                          onChanged: (value) {
                            final selected = courses.firstWhere(
                              (course) => course.id == value,
                            );

                            final data =
                                selected.data() as Map<String, dynamic>;

                            setState(() {
                              selectedCourseId = selected.id;

                              selectedCourseTitle = data['title'];
                            });
                          },
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 22),

                // ✅ زر إنشاء
                SizedBox(
                  width: double.infinity,
                  height: 58,

                  child: ElevatedButton.icon(
                    onPressed: isLoading ? null : createCoupon,

                    icon: isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,

                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.add, color: Colors.white),

                    label: Text(
                      isLoading ? "جاري الإنشاء..." : "إنشاء كوبون",

                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    style: ElevatedButton.styleFrom(
                      elevation: 0,

                      backgroundColor: Colors.black,

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // ✅ العنوان
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),

            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,

              children: [
                const Text(
                  "الكوبونات",

                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),

                StreamBuilder<QuerySnapshot>(
                  stream: firestore.collection('coupons').snapshots(),

                  builder: (context, snapshot) {
                    final count = snapshot.hasData
                        ? snapshot.data!.docs.length
                        : 0;

                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),

                      decoration: BoxDecoration(
                        color: const Color(0xff0A642B).withOpacity(0.1),

                        borderRadius: BorderRadius.circular(30),
                      ),

                      child: Text(
                        "$count كوبون",

                        style: const TextStyle(
                          color: Color(0xff0A642B),

                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // ✅ القائمة
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: firestore
                  .collection('coupons')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),

              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final coupons = snapshot.data!.docs;

                if (coupons.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,

                      children: [
                        Icon(
                          Icons.discount_outlined,

                          size: 90,

                          color: Colors.grey[400],
                        ),

                        const SizedBox(height: 16),

                        const Text(
                          "لا يوجد كوبونات",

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

                  itemCount: coupons.length,

                  itemBuilder: (context, index) {
                    final coupon = coupons[index];

                    final data = coupon.data() as Map<String, dynamic>;

                    return buildCouponCard(data, coupon.id);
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
