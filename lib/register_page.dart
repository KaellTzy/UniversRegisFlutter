import 'dart:ui';
import 'package:flutter/material.dart';
import 'services/api_service.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _isLoading = false;

  void _handleRegister() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      bool success = await ApiService().register(
        _nameController.text.trim(),
        _emailController.text.trim(),
        _passwordController.text.trim(),
        _confirmController.text.trim(),
      );
      setState(() => _isLoading = false);

      if (success) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Identity Created! Welcome to the Galaxy."),
            backgroundColor: Colors.greenAccent,
          ),
        );
        Navigator.pop(context);
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Failed to create identity. Try again."),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF08080E), // Ultra Dark sesuai Login Page
      body: Stack(
        children: [
          // 1. Ambient Background (Glow ungu dan biru)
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
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 40),
                    // Tombol Back Minimalis
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // 2. Minimalist Header
                    const Text(
                      "Register",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 42,
                        fontWeight: FontWeight.w200,
                      ),
                    ),
                    const Text(
                      "Create your identity to start expedition",
                      style: TextStyle(color: Colors.white38, fontSize: 14),
                    ),
                    const SizedBox(height: 40),

                    // 3. Modern Bento Input Fields
                    _inputContainer(
                      child: TextFormField(
                        controller: _nameController,
                        style: const TextStyle(color: Colors.white),
                        validator: (v) =>
                            v!.isEmpty ? "Name is required" : null,
                        decoration: _inputDecoration(
                          "Full Name",
                          Icons.badge_outlined,
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    _inputContainer(
                      child: TextFormField(
                        controller: _emailController,
                        style: const TextStyle(color: Colors.white),
                        validator: (v) =>
                            v!.isEmpty ? "Email is required" : null,
                        decoration: _inputDecoration(
                          "Email Address",
                          Icons.alternate_email,
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    _inputContainer(
                      child: TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        style: const TextStyle(color: Colors.white),
                        validator: (v) =>
                            v!.isEmpty ? "Password is required" : null,
                        decoration: _inputDecoration(
                          "Security Key",
                          Icons.vpn_key_outlined,
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    _inputContainer(
                      child: TextFormField(
                        controller: _confirmController,
                        obscureText: true,
                        style: const TextStyle(color: Colors.white),
                        validator: (v) => v != _passwordController.text
                            ? "Password doesn't match"
                            : null,
                        decoration: _inputDecoration(
                          "Confirm Key",
                          Icons.lock_reset_rounded,
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),

                    // 4. Action Row (Sesuai gaya Login Page)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Already an Explorer?",
                              style: TextStyle(color: Colors.white38),
                            ),
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: const Text(
                                "Sign In",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        ),
                        _registerButton(),
                      ],
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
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

  // Container Input bergaya Bento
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
      errorStyle: const TextStyle(
        height: 0,
      ), // Menghilangkan teks error default agar tidak merusak layout
    );
  }

  // Tombol Register Circle Glow
  Widget _registerButton() {
    return GestureDetector(
      onTap: _isLoading ? null : _handleRegister,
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
            : const Icon(Icons.check_rounded, color: Colors.white, size: 35),
      ),
    );
  }
}
