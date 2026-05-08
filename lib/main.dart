import 'package:courses/screens/admin/admin_wrapper.dart';
import 'package:courses/screens/navigation/main_navigation_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';
import 'screens/auth/login_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool? seenOnboarding;

  @override
  void initState() {
    super.initState();
    checkOnboarding();
  }

  Future<void> checkOnboarding() async {
    final prefs = await SharedPreferences.getInstance();

    seenOnboarding = prefs.getBool('seenOnboarding') ?? false;

    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    // 🔥 Loading
    if (seenOnboarding == null) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,

        home: Scaffold(
          body: Center(
            child: CircularProgressIndicator(color: Color(0xff0A642B)),
          ),
        ),
      );
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,

      title: "Courses App",

      theme: ThemeData(
        useMaterial3: true,

        fontFamily: "Cairo",

        scaffoldBackgroundColor: const Color(0xfff5f5f5),

        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff0A642B)),

        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xff0A642B),
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 0,
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xff0A642B),
            foregroundColor: Colors.white,

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),

            elevation: 0,
          ),
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,

          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 18,
          ),

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),

          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),

          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),

            borderSide: const BorderSide(color: Color(0xff0A642B), width: 2),
          ),
        ),
      ),

      home: seenOnboarding! ? const AuthWrapper() : const OnboardingScreen(),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),

      builder: (context, snapshot) {
        // 🔥 تحميل
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: Color(0xff0A642B)),
            ),
          );
        }

        // ❌ غير مسجل دخول
        if (!snapshot.hasData) {
          return const LoginScreen();
        }

        final user = snapshot.data!;

        // ✅ التحقق من وجود المستخدم داخل Firestore
        return FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get(),

          builder: (context, userSnapshot) {
            // 🔥 تحميل
            if (userSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(color: Color(0xff0A642B)),
                ),
              );
            }

            // ❌ المستخدم غير موجود
            if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
              Future.microtask(() async {
                await FirebaseAuth.instance.signOut();
              });

              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(color: Color(0xff0A642B)),
                ),
              );
            }

            // ✅ جلب بيانات المستخدم
            final data = userSnapshot.data!.data() as Map<String, dynamic>;

            final role = data['role'] ?? 'user';

            // ✅ أدمن
            if (role == 'admin') {
              return const AdminWrapper();
            }

            // ✅ مستخدم عادي
            return const MainNavigationScreen();
          },
        );
      },
    );
  }
}
