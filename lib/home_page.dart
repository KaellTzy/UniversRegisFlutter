import 'dart:ui';
import 'package:flutter/material.dart';
import 'services/api_service.dart';
import 'login_page.dart';
import 'admin_manage_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Map<String, dynamic>? user;
  String? userRole;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  _loadProfile() async {
    var data = await ApiService().getProfile();
    setState(() {
      user = data;
      userRole = data?['role'];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF08080E),
      body: Stack(
        children: [
          _ambientLight(const Color(0xFF6A11CB).withOpacity(0.1), 400),
          SafeArea(
            child: user == null
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.white24),
                  )
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 25),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        _buildTopBar(),
                        const SizedBox(height: 40),

                        Text(
                          "Level: ${userRole?.toUpperCase()}",
                          style: const TextStyle(
                            color: Colors.purpleAccent,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          user!['name'],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.w200,
                          ),
                        ),

                        const SizedBox(height: 30),

                        if (userRole == 'admin') _buildAdminPanel(),

                        const SizedBox(height: 20),

                        const Text(
                          "Operations",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 15),

                        Expanded(
                          child: GridView.count(
                            crossAxisCount: 2,
                            mainAxisSpacing: 15,
                            crossAxisSpacing: 15,
                            children: [
                              _buildMenuItem(
                                Icons.assignment_ind_outlined,
                                "Formulir",
                                "Complete data",
                              ),
                              _buildMenuItem(
                                Icons.auto_awesome_motion_outlined,
                                "Berkas",
                                "Upload docs",
                              ),
                              if (userRole == 'reviewer')
                                _buildMenuItem(
                                  Icons.rate_review_outlined,
                                  "Review",
                                  "Check submissions",
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  // ================= ADMIN PANEL =================
  Widget _buildAdminPanel() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.purpleAccent.withOpacity(0.2),
            Colors.blueAccent.withOpacity(0.2),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.purpleAccent.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.admin_panel_settings_outlined,
            color: Colors.purpleAccent,
            size: 30,
          ),
          const SizedBox(width: 15),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Admin Console",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                "Manage all user data",
                style: TextStyle(color: Colors.white38, fontSize: 12),
              ),
            ],
          ),
          const Spacer(),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AdminManagePage(),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.purpleAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              "OPEN",
              style: TextStyle(fontSize: 12, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  // ================= TOP BAR =================
  Widget _buildTopBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          "Dashboard",
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
        IconButton(
          onPressed: _handleLogout,
          icon: const Icon(Icons.logout, color: Colors.white),
        ),
      ],
    );
  }

  // ================= MENU ITEM =================
  Widget _buildMenuItem(IconData i, String t, String s) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(i, color: Colors.purpleAccent),
          const Spacer(),
          Text(t, style: const TextStyle(color: Colors.white)),
          Text(s, style: const TextStyle(color: Colors.white38, fontSize: 12)),
        ],
      ),
    );
  }

  // ================= AMBIENT =================
  Widget _ambientLight(Color c, double s) {
    return Positioned(
      top: -100,
      left: -100,
      child: Container(
        width: s,
        height: s,
        decoration: BoxDecoration(shape: BoxShape.circle, color: c),
      ),
    );
  }

  // ================= LOGOUT =================
  void _handleLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (route) => false,
    );
  }
}
