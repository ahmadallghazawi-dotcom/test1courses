import 'package:courses/main.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController controller = PageController();

  bool isLastPage = false;

  final List<Map<String, dynamic>> pages = [
    {
      "title": "تعلم من أي مكان",
      "description":
          "ابدأ رحلتك التعليمية وتعلم البرمجة والتصميم والذكاء الاصطناعي بسهولة",
      "icon": Icons.school_rounded,
    },

    {
      "title": "شاهد الكورسات باحتراف",
      "description":
          "تابع الدروس والفيديوهات التعليمية بجودة عالية ومن هاتفك مباشرة",
      "icon": Icons.play_circle_fill_rounded,
    },

    {
      "title": "ابدأ مستقبلك الآن",
      "description":
          "طور مهاراتك وابنِ مستقبلك التقني مع أفضل الكورسات الحديثة",
      "icon": Icons.workspace_premium_rounded,
    },
  ];

  // 🔥 حفظ أن المستخدم شاهد الـ onboarding
  Future<void> finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool('seenOnboarding', true);

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const AuthWrapper()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f5f5),

      body: Stack(
        children: [
          // 🔥 الخلفية
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xff008000), Color(0xff0A642B)],

                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          // 🔥 دوائر الخلفية
          Positioned(
            top: -80,
            left: -50,
            child: Container(
              width: 220,
              height: 220,

              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),

          Positioned(
            bottom: -100,
            right: -60,
            child: Container(
              width: 260,
              height: 260,

              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.06),
                shape: BoxShape.circle,
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // 🔥 زر التخطي
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 15,
                  ),

                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,

                    children: [
                      GestureDetector(
                        onTap: finishOnboarding,

                        child: Text(
                          "تخطي",

                          style: GoogleFonts.cairo(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // 🔥 الصفحات
                Expanded(
                  child: PageView.builder(
                    controller: controller,
                    itemCount: pages.length,

                    onPageChanged: (index) {
                      setState(() {
                        isLastPage = index == pages.length - 1;
                      });
                    },

                    itemBuilder: (context, index) {
                      final page = pages[index];

                      return Padding(
                        padding: const EdgeInsets.all(25),

                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,

                          children: [
                            // 🔥 أيقونة
                            Container(
                              width: 220,
                              height: 220,

                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.12),

                                shape: BoxShape.circle,

                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 30,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),

                              child: Icon(
                                page["icon"],
                                size: 120,
                                color: Colors.white,
                              ),
                            ),

                            const SizedBox(height: 60),

                            // 🔥 العنوان
                            Text(
                              page["title"],

                              textAlign: TextAlign.center,

                              style: GoogleFonts.cairo(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 25),

                            // 🔥 الوصف
                            Text(
                              page["description"],

                              textAlign: TextAlign.center,

                              style: GoogleFonts.cairo(
                                color: Colors.white70,
                                fontSize: 18,
                                height: 1.8,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // 🔥 المؤشر + الأزرار
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 25,
                    vertical: 35,
                  ),

                  child: Column(
                    children: [
                      SmoothPageIndicator(
                        controller: controller,
                        count: pages.length,

                        effect: const ExpandingDotsEffect(
                          dotHeight: 10,
                          dotWidth: 10,
                          activeDotColor: Colors.white,
                          dotColor: Colors.white38,
                        ),
                      ),

                      const SizedBox(height: 35),

                      // 🔥 زر التالي
                      GestureDetector(
                        onTap: () async {
                          if (isLastPage) {
                            await finishOnboarding();
                          } else {
                            controller.nextPage(
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeInOut,
                            );
                          }
                        },

                        child: Container(
                          width: double.infinity,
                          height: 60,

                          decoration: BoxDecoration(
                            color: Colors.white,

                            borderRadius: BorderRadius.circular(18),

                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 15,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),

                          child: Center(
                            child: Text(
                              isLastPage ? "ابدأ الآن" : "التالي",

                              style: GoogleFonts.cairo(
                                color: const Color(0xff0A642B),
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
