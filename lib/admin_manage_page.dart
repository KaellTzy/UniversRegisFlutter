import 'package:flutter/material.dart';

class AdminManagePage extends StatelessWidget {
  const AdminManagePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF08080E),
      appBar: AppBar(
        title: const Text("Admin Management"),
        backgroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 15,
          mainAxisSpacing: 15,
          children: [
            _menu(context, "Reviewer", Icons.person),
            _menu(context, "User", Icons.group),
            _menu(context, "Provinsi", Icons.map),
            _menu(context, "Kota", Icons.location_city),
            _menu(context, "Prodi", Icons.school),
            _menu(context, "Universitas", Icons.account_balance),
          ],
        ),
      ),
    );
  }

  Widget _menu(BuildContext context, String title, IconData icon) {
    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Masuk ke $title")));
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white10,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.purpleAccent.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.purpleAccent, size: 30),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );
  }
}
