import 'dart:ui';
import 'package:flutter/material.dart';
import 'services/api_service.dart';
import 'login_page.dart';
import 'peserta_form_page.dart'; // Import halaman form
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
                        const Text(
                          "Main Menu",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Expanded(
                          child: GridView.count(
                            crossAxisCount: 2,
                            mainAxisSpacing: 15,
                            crossAxisSpacing: 15,
                            children: [
                              _buildMenuItem(
                                Icons.assignment_ind_outlined,
                                "Formulir",
                                "Lengkapi Biodata",
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const PesertaFormPage(),
                                    ),
                                  );
                                },
                              ),
                              _buildMenuItem(
                                Icons.auto_awesome_motion_outlined,
                                "Berkas",
                                "Upload Dokumen",
                                onTap: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text("Fitur segera hadir!"),
                                    ),
                                  );
                                },
                              ),
                              if (userRole == 'reviewer' || userRole == 'admin')
                                _buildMenuItem(
                                  Icons.rate_review_outlined,
                                  "Review",
                                  "Cek Pendaftaran",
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

  Widget _buildTopBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Halo, ${user?['name'] ?? 'User'}",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              userRole?.toUpperCase() ?? "",
              style: const TextStyle(color: Colors.white38, fontSize: 12),
            ),
          ],
        ),
        IconButton(
          onPressed: _handleLogout,
          icon: const Icon(Icons.logout, color: Colors.white70),
        ),
      ],
    );
  }

  Widget _buildMenuItem(IconData i, String t, String s, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.purpleAccent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(i, color: Colors.purpleAccent, size: 20),
            ),
            const Spacer(),
            Text(
              t,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              s,
              style: const TextStyle(color: Colors.white38, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ambientLight(Color c, double s) {
    return Positioned(
      top: -100,
      left: -100,
      child: Container(
        width: s,
        height: s,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: c, blurRadius: 100, spreadRadius: 50)],
        ),
      ),
    );
  }

  void _handleLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (route) => false,
    );
  }
}
