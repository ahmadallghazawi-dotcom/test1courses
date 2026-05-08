import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ManageUsersScreen extends StatefulWidget {
  const ManageUsersScreen({super.key});

  @override
  State<ManageUsersScreen> createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends State<ManageUsersScreen> {
  final TextEditingController searchController = TextEditingController();

  String searchText = "";

  // ✅ حذف مستخدم
  Future<void> deleteUser(
    String uid,
    BuildContext context,
    String username,
  ) async {
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).delete();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.green.shade700,

          content: Text(
            "تم حذف المستخدم $username",
            style: const TextStyle(color: Colors.white),
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,

          content: Text(
            "فشل حذف المستخدم",
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }
  }

  // ✅ تعديل الصلاحية
  Future<void> changeRole(
    String uid,
    String currentRole,
    BuildContext context,
  ) async {
    try {
      String newRole = currentRole == "admin" ? "user" : "admin";

      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'role': newRole,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.green.shade700,

          content: Text(
            "تم تحديث الصلاحية إلى $newRole",
            style: const TextStyle(color: Colors.white),
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,

          content: Text(
            "حدث خطأ أثناء تعديل الصلاحية",
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }
  }

  // ✅ تأكيد الحذف
  void showDeleteDialog(BuildContext context, String uid, String username) {
    showDialog(
      context: context,

      builder: (_) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),

          title: const Text("حذف المستخدم", textAlign: TextAlign.center),

          content: Text(
            "هل تريد حذف ($username) ؟",
            textAlign: TextAlign.center,
          ),

          actionsAlignment: MainAxisAlignment.center,

          actions: [
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);

                await deleteUser(uid, context, username);
              },

              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),

              child: const Text("حذف", style: TextStyle(color: Colors.white)),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },

              style: ElevatedButton.styleFrom(backgroundColor: Colors.grey),

              child: const Text("إلغاء", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  // ✅ سطر معلومات
  Widget infoRow(IconData icon, String title, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Icon(icon, color: const Color(0xff0A642B), size: 20),

          const SizedBox(width: 10),

          Text(
            "$title : ",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),

          Expanded(
            child: Text(
              value?.toString() ?? "-",
              overflow: TextOverflow.ellipsis,

              style: TextStyle(color: Colors.grey[800]),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f6f9),

      appBar: AppBar(
        backgroundColor: const Color(0xff0A642B),

        elevation: 0,

        title: const Text(
          "إدارة المستخدمين",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),

        centerTitle: true,
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .orderBy('createdAt', descending: true)
            .snapshots(),

        builder: (context, snapshot) {
          // 🔥 تحميل
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // ❌ خطأ
          if (snapshot.hasError) {
            return const Center(child: Text("حدث خطأ أثناء تحميل البيانات"));
          }

          final allUsers = snapshot.data?.docs ?? [];

          // ✅ البحث
          final users = allUsers.where((user) {
            final data = user.data() as Map<String, dynamic>;

            final username = data['username'].toString().toLowerCase();

            final email = data['email'].toString().toLowerCase();

            return username.contains(searchText.toLowerCase()) ||
                email.contains(searchText.toLowerCase());
          }).toList();

          int adminCount = allUsers.where((user) {
            final data = user.data() as Map<String, dynamic>;

            return data['role'] == "admin";
          }).length;

          return Column(
            children: [
              // ✅ الإحصائيات
              Padding(
                padding: const EdgeInsets.all(16),

                child: Row(
                  children: [
                    Expanded(
                      child: statCard(
                        "إجمالي المستخدمين",
                        allUsers.length.toString(),
                        Icons.people,
                        Colors.blue,
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: statCard(
                        "عدد الأدمن",
                        adminCount.toString(),
                        Icons.admin_panel_settings,
                        Colors.red,
                      ),
                    ),
                  ],
                ),
              ),

              // ✅ البحث
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),

                child: TextField(
                  controller: searchController,

                  onChanged: (value) {
                    setState(() {
                      searchText = value;
                    });
                  },

                  decoration: InputDecoration(
                    hintText: "ابحث عن مستخدم...",

                    prefixIcon: const Icon(Icons.search),

                    filled: true,
                    fillColor: Colors.white,

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),

                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              // ✅ القائمة
              Expanded(
                child: users.isEmpty
                    ? const Center(child: Text("لا يوجد مستخدمين"))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),

                        itemCount: users.length,

                        itemBuilder: (context, index) {
                          final user = users[index];

                          final data = user.data() as Map<String, dynamic>;

                          final username = data['username'] ?? "Unknown";

                          final email = data['email'] ?? "";

                          final role = data['role'] ?? "user";

                          return Container(
                            margin: const EdgeInsets.only(bottom: 18),

                            decoration: BoxDecoration(
                              color: Colors.white,

                              borderRadius: BorderRadius.circular(24),

                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.04),

                                  blurRadius: 12,

                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),

                            child: Padding(
                              padding: const EdgeInsets.all(18),

                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,

                                children: [
                                  // ✅ الأعلى
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 32,

                                        backgroundColor: role == "admin"
                                            ? Colors.red.withOpacity(0.1)
                                            : const Color(
                                                0xff0A642B,
                                              ).withOpacity(0.1),

                                        child: Icon(
                                          role == "admin"
                                              ? Icons.shield
                                              : Icons.person,

                                          color: role == "admin"
                                              ? Colors.red
                                              : const Color(0xff0A642B),

                                          size: 34,
                                        ),
                                      ),

                                      const SizedBox(width: 15),

                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,

                                          children: [
                                            Text(
                                              username,

                                              style: const TextStyle(
                                                fontSize: 20,

                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),

                                            const SizedBox(height: 5),

                                            Text(
                                              email,

                                              style: TextStyle(
                                                color: Colors.grey[700],
                                              ),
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
                                          color: role == "admin"
                                              ? Colors.red.withOpacity(0.1)
                                              : Colors.blue.withOpacity(0.1),

                                          borderRadius: BorderRadius.circular(
                                            30,
                                          ),
                                        ),

                                        child: Text(
                                          role.toUpperCase(),

                                          style: TextStyle(
                                            color: role == "admin"
                                                ? Colors.red
                                                : Colors.blue,

                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 20),

                                  const Divider(),

                                  const SizedBox(height: 15),

                                  // ✅ المعلومات
                                  infoRow(
                                    Icons.badge,
                                    "اسم المستخدم",
                                    username,
                                  ),

                                  infoRow(
                                    Icons.person_outline,
                                    "الاسم الأول",
                                    data['firstName'],
                                  ),

                                  infoRow(
                                    Icons.person,
                                    "الاسم الثاني",
                                    data['lastName'],
                                  ),

                                  // 🔥 حل مشكلة INT
                                  infoRow(
                                    Icons.cake,
                                    "العمر",
                                    data['age']?.toString(),
                                  ),

                                  infoRow(
                                    Icons.location_city,
                                    "المحافظة",
                                    data['city'],
                                  ),

                                  const SizedBox(height: 25),

                                  // ✅ الأزرار
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ElevatedButton.icon(
                                          onPressed: () {
                                            changeRole(user.id, role, context);
                                          },

                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.orange,

                                            padding: const EdgeInsets.symmetric(
                                              vertical: 15,
                                            ),

                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(15),
                                            ),
                                          ),

                                          icon: const Icon(
                                            Icons.admin_panel_settings,
                                            color: Colors.white,
                                          ),

                                          label: const Text(
                                            "الصلاحيات",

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
                                            showDeleteDialog(
                                              context,
                                              user.id,
                                              username,
                                            );
                                          },

                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.red,

                                            padding: const EdgeInsets.symmetric(
                                              vertical: 15,
                                            ),

                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(15),
                                            ),
                                          ),

                                          icon: const Icon(
                                            Icons.delete_forever,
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
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ✅ كرت الإحصائيات
  Widget statCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(20),

        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10),
        ],
      ),

      child: Column(
        children: [
          CircleAvatar(
            radius: 24,

            backgroundColor: color.withOpacity(0.1),

            child: Icon(icon, color: color),
          ),

          const SizedBox(height: 12),

          Text(
            value,

            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 5),

          Text(title, style: TextStyle(color: Colors.grey[700])),
        ],
      ),
    );
  }
}
