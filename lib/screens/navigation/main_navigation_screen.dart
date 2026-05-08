import 'package:flutter/material.dart';

import '../home/home_screen.dart';
import '../courses/my_courses_screen.dart';
import '../favorites/favorites_screen.dart';
import '../profile/profile_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int currentIndex = 0;

  final List<Widget> screens = [
    HomeScreen(),
    const MyCoursesScreen(),
    const FavoritesScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: screens[currentIndex],

      bottomNavigationBar: Container(
        margin: const EdgeInsets.all(12),

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius: BorderRadius.circular(20),

          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 10),
          ],
        ),

        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),

          child: BottomNavigationBar(
            currentIndex: currentIndex,

            onTap: (index) {
              setState(() {
                currentIndex = index;
              });
            },

            type: BottomNavigationBarType.fixed,

            backgroundColor: Colors.white,

            selectedItemColor: const Color(0xff0A642B),

            unselectedItemColor: Colors.grey,

            elevation: 0,

            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home),
                label: "الرئيسية",
              ),

              BottomNavigationBarItem(
                icon: Icon(Icons.play_circle_fill),
                label: "كورساتي",
              ),

              BottomNavigationBarItem(
                icon: Icon(Icons.favorite),
                label: "المفضلة",
              ),

              BottomNavigationBarItem(
                icon: Icon(Icons.person),
                label: "الحساب",
              ),
            ],
          ),
        ),
      ),
    );
  }
}
