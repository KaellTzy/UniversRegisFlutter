import 'dart:ui';
import 'package:flutter/material.dart';
import 'services/api_service.dart';
import 'home_page.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF08080E), // Ultra Dark
      body: Stack(
        children: [
          // 1. Ambient Background (Bukan lingkaran kaku, tapi gradasi halus)
          Positioned(
            top: -150,
            left: -100,
            child: _ambientLight(
              const Color(0xFF4A00E0).withOpacity(0.15),
              500,
            ),
          ),
          Positioned(
            bottom: -150,
            right: -100,
            child: _ambientLight(
              const Color(0xFF8E2DE2).withOpacity(0.15),
              500,
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 60),
                  // 2. Minimalist Header
                  const Text(
                    "Sign In",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 42,
                      fontWeight:
                          FontWeight.w200, // Light font buat kesan mewah
                    ),
                  ),
                  const Text(
                    "Enter your credentials to proceed",
                    style: TextStyle(color: Colors.white38, fontSize: 14),
                  ),
                  const SizedBox(height: 60),

                  // 3. Modern Bento Input Fields
                  _inputContainer(
                    child: TextField(
                      controller: _emailController,
                      style: const TextStyle(color: Colors.white),
                      decoration: _inputDecoration(
                        "Email Address",
                        Icons.alternate_email,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _inputContainer(
                    child: TextField(
                      controller: _passwordController,
                      obscureText: true,
                      style: const TextStyle(color: Colors.white),
                      decoration: _inputDecoration(
                        "Password",
                        Icons.lock_outline,
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {},
                      child: const Text(
                        "Forgot Key?",
                        style: TextStyle(color: Colors.white24),
                      ),
                    ),
                  ),

                  const Spacer(),

                  // 4. Floating Action Button Style (Bukan Button Lebar Standar)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "New Explorer?",
                            style: TextStyle(color: Colors.white38),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const RegisterPage(),
                              ),
                            ),
                            child: const Text(
                              "Create Identity",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ),
                      _loginButton(),
                    ],
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Efek Cahaya Ambient
  Widget _ambientLight(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: color, blurRadius: 150, spreadRadius: 50)],
      ),
    );
  }

  // Container Input bergaya Bento (Rounded Soft)
  Widget _inputContainer({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      child: child,
    );
  }

  // Dekorasi Input Minimalis
  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      icon: Icon(icon, color: Colors.white24, size: 20),
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white24, fontSize: 14),
      border: InputBorder.none,
      focusedBorder: InputBorder.none,
    );
  }

  // Tombol Login Circle Glow (Lebih Modern daripada tombol kotak)
  Widget _loginButton() {
    return GestureDetector(
      onTap: _isLoading ? null : _handleLoginAction,
      child: Container(
        height: 80,
        width: 80,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2575FC).withOpacity(0.4),
              blurRadius: 25,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Colors.white),
              )
            : const Icon(
                Icons.arrow_forward_rounded,
                color: Colors.white,
                size: 35,
              ),
      ),
    );
  }

  void _handleLoginAction() async {
    setState(() => _isLoading = true);
    bool success = await ApiService().login(
      _emailController.text,
      _passwordController.text,
    );
    setState(() => _isLoading = false);

    if (success) {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomePage()),
      );
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Access Denied"),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }
}
