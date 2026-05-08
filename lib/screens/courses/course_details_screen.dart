import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'video_screen.dart';

class CourseDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> course;

  const CourseDetailsScreen({super.key, required this.course});

  @override
  State<CourseDetailsScreen> createState() => _CourseDetailsScreenState();
}

class _CourseDetailsScreenState extends State<CourseDetailsScreen> {
  final user = FirebaseAuth.instance.currentUser;

  final TextEditingController couponController = TextEditingController();

  bool isPurchased = false;
  bool isLoading = true;
  bool isActivating = false;

  @override
  void initState() {
    super.initState();
    checkPurchase();
  }

  @override
  void dispose() {
    couponController.dispose();
    super.dispose();
  }

  // ✅ فحص شراء الكورس
  Future<void> checkPurchase() async {
    final courseId = widget.course['courseId'] ?? widget.course['title'];

    final doc = await FirebaseFirestore.instance
        .collection('purchases')
        .doc(user!.uid)
        .collection('courses')
        .doc(courseId)
        .get();

    if (doc.exists) {
      isPurchased = true;
    }

    setState(() {
      isLoading = false;
    });
  }

  // ✅ تفعيل الكوبون
  Future<void> activateCoupon() async {
    final code = couponController.text.trim();

    if (code.isEmpty) {
      showMessage("أدخل الكوبون");

      return;
    }

    setState(() {
      isActivating = true;
    });

    try {
      final couponQuery = await FirebaseFirestore.instance
          .collection('coupons')
          .where('code', isEqualTo: code)
          .limit(1)
          .get();

      // ❌ الكوبون غير موجود
      if (couponQuery.docs.isEmpty) {
        showMessage("الكوبون غير صالح");

        setState(() {
          isActivating = false;
        });

        return;
      }

      final couponDoc = couponQuery.docs.first;

      final coupon = couponDoc.data();

      // ❌ مستخدم مسبقاً
      if (coupon['used'] == true) {
        showMessage("تم استخدام الكوبون مسبقاً");

        setState(() {
          isActivating = false;
        });

        return;
      }

      final currentCourseId =
          widget.course['courseId'] ?? widget.course['title'];

      // ❌ الكورس غير مطابق
      if (coupon['courseId'] != currentCourseId) {
        showMessage("هذا الكوبون لا يخص هذا الكورس");

        setState(() {
          isActivating = false;
        });

        return;
      }

      // ✅ إضافة للمشتريات
      await FirebaseFirestore.instance
          .collection('purchases')
          .doc(user!.uid)
          .collection('courses')
          .doc(currentCourseId)
          .set({
            'title': widget.course['title'],
            'image': widget.course['image'],
            'price': widget.course['price'],
            'courseId': currentCourseId,
            'video': widget.course['video'],
            'createdAt': Timestamp.now(),
          });

      // ✅ تعطيل الكوبون
      await FirebaseFirestore.instance
          .collection('coupons')
          .doc(couponDoc.id)
          .update({'used': true, 'usedBy': user!.uid});

      isPurchased = true;

      if (mounted) {
        Navigator.pop(context);

        setState(() {});

        showMessage("تم تفعيل الكورس بنجاح 🎉");
      }
    } catch (e) {
      showMessage("حدث خطأ أثناء التفعيل");
    }

    setState(() {
      isActivating = false;
    });
  }

  // ✅ نافذة الكوبون
  void showCouponDialog() {
    showDialog(
      context: context,

      builder: (_) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),

          child: Padding(
            padding: const EdgeInsets.all(22),

            child: Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                Container(
                  width: 70,
                  height: 70,

                  decoration: BoxDecoration(
                    color: const Color(0xff0A642B).withOpacity(0.1),

                    shape: BoxShape.circle,
                  ),

                  child: const Icon(
                    Icons.lock_open_rounded,
                    color: Color(0xff0A642B),
                    size: 35,
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  "تفعيل الكورس",

                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),

                Text(
                  "أدخل الكوبون الذي وصلك من المعهد",

                  textAlign: TextAlign.center,

                  style: TextStyle(color: Colors.grey[600], height: 1.5),
                ),

                const SizedBox(height: 25),

                TextField(
                  controller: couponController,

                  textAlign: TextAlign.center,

                  decoration: InputDecoration(
                    hintText: "مثال : ABC123",

                    filled: true,

                    fillColor: Colors.grey.shade100,

                    contentPadding: const EdgeInsets.symmetric(vertical: 18),

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),

                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                SizedBox(
                  width: double.infinity,
                  height: 55,

                  child: ElevatedButton(
                    onPressed: isActivating ? null : activateCoupon,

                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff0A642B),

                      elevation: 0,

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),

                    child: isActivating
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            "تفعيل الكورس",

                            style: TextStyle(
                              color: Colors.white,

                              fontSize: 17,

                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ✅ Snackbar
  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xff0A642B),

        behavior: SnackBarBehavior.floating,

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),

        content: Text(message, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final course = widget.course;

    final image = course['image'] ?? "";

    final title = course['title'] ?? "";

    final description = course['description'] ?? "";

    final category = course['category'] ?? "";

    final teacher = course['teacher'] ?? "المدرب";

    final duration = course['duration'] ?? "غير محدد";

    final price = course['price'] ?? 0;

    final video = course['video'] ?? "";

    return Scaffold(
      backgroundColor: const Color(0xfff4f6f8),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              physics: const BouncingScrollPhysics(),

              slivers: [
                // 🔥 صورة الكورس
                SliverAppBar(
                  expandedHeight: 320,

                  pinned: true,

                  elevation: 0,

                  backgroundColor: Colors.white,

                  leading: Container(
                    margin: const EdgeInsets.all(8),

                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),

                      shape: BoxShape.circle,
                    ),

                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.black),

                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                  ),

                  flexibleSpace: FlexibleSpaceBar(
                    background: Hero(
                      tag: title,

                      child: Image.network(
                        image,

                        fit: BoxFit.cover,

                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[300],

                            child: const Center(
                              child: Icon(
                                Icons.image,
                                size: 70,
                                color: Colors.grey,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),

                // 🔥 المحتوى
                SliverToBoxAdapter(
                  child: Container(
                    padding: const EdgeInsets.all(22),

                    decoration: const BoxDecoration(
                      color: Color(0xfff4f6f8),

                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(30),
                      ),
                    ),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        // 🔥 التصنيف
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 8,
                          ),

                          decoration: BoxDecoration(
                            color: const Color(0xff0A642B).withOpacity(0.08),

                            borderRadius: BorderRadius.circular(30),
                          ),

                          child: Text(
                            category,

                            style: const TextStyle(
                              color: Color(0xff0A642B),

                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                        const SizedBox(height: 22),

                        // 🔥 العنوان
                        Text(
                          title,

                          style: const TextStyle(
                            fontSize: 34,

                            fontWeight: FontWeight.bold,

                            height: 1.2,
                          ),
                        ),

                        const SizedBox(height: 16),

                        // 🔥 الوصف
                        Text(
                          description,

                          style: TextStyle(
                            fontSize: 16,

                            color: Colors.grey[700],

                            height: 1.8,
                          ),
                        ),

                        const SizedBox(height: 28),

                        // 🔥 معلومات
                        Row(
                          children: [
                            Expanded(
                              child: modernInfoCard(
                                icon: Icons.person,
                                title: teacher,
                              ),
                            ),

                            const SizedBox(width: 14),

                            Expanded(
                              child: modernInfoCard(
                                icon: Icons.schedule,
                                title: duration,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 28),

                        // 🔥 السعر
                        Container(
                          padding: const EdgeInsets.all(22),

                          decoration: BoxDecoration(
                            color: Colors.white,

                            borderRadius: BorderRadius.circular(24),

                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.03),

                                blurRadius: 15,

                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),

                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,

                            children: [
                              const Text(
                                "سعر الكورس",

                                style: TextStyle(
                                  fontSize: 20,

                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              Text(
                                "\$$price",

                                style: const TextStyle(
                                  color: Color(0xff0A642B),

                                  fontSize: 34,

                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 40),

                        // 🔥 الزر
                        SizedBox(
                          width: double.infinity,

                          height: 62,

                          child: ElevatedButton(
                            onPressed: () {
                              if (isPurchased) {
                                Navigator.push(
                                  context,

                                  MaterialPageRoute(
                                    builder: (_) =>
                                        VideoScreen(videoUrl: video),
                                  ),
                                );
                              } else {
                                showCouponDialog();
                              }
                            },

                            style: ElevatedButton.styleFrom(
                              elevation: 0,

                              backgroundColor: const Color(0xff0A642B),

                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(22),
                              ),
                            ),

                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,

                              children: [
                                Icon(
                                  isPurchased
                                      ? Icons.play_circle_fill
                                      : Icons.vpn_key_rounded,

                                  color: Colors.white,
                                ),

                                const SizedBox(width: 10),

                                Text(
                                  isPurchased
                                      ? "مشاهدة الكورس"
                                      : "تفعيل الكورس",

                                  style: const TextStyle(
                                    color: Colors.white,

                                    fontSize: 18,

                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 35),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  // 🔥 كرت المعلومات
  Widget modernInfoCard({required IconData icon, required String title}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(22),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),

            blurRadius: 15,

            offset: const Offset(0, 6),
          ),
        ],
      ),

      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,

            decoration: BoxDecoration(
              color: const Color(0xff0A642B).withOpacity(0.1),

              borderRadius: BorderRadius.circular(14),
            ),

            child: Icon(icon, color: const Color(0xff0A642B)),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Text(
              title,

              overflow: TextOverflow.ellipsis,

              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
