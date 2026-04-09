import 'package:flutter/material.dart';
import 'services/api_service.dart';

class PesertaFormPage extends StatefulWidget {
  const PesertaFormPage({super.key});

  @override
  State<PesertaFormPage> createState() => _PesertaFormPageState();
}

class _PesertaFormPageState extends State<PesertaFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _nisnController = TextEditingController();
  final _nikController = TextEditingController();
  final _tempatLahirController = TextEditingController();
  final _tanggalLahirController = TextEditingController();
  final _noHpController = TextEditingController();

  String _jenisKelamin = 'L';
  bool _isLoading = false;

  void _simpanData() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      Map<String, dynamic> dataPeserta = {
        "nama_lengkap": _namaController.text,
        "nisn": _nisnController.text,
        "nik": _nikController.text,
        "tempat_lahir": _tempatLahirController.text,
        "tanggal_lahir": _tanggalLahirController.text, // Format: YYYY-MM-DD
        "jenis_kelamin": _jenisKelamin,
        "no_hp": _noHpController.text,
      };

      var result = await ApiService().storePeserta(dataPeserta);
      setState(() => _isLoading = false);

      if (result != null && result['status'] == 'success') {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Biodata Berhasil Disimpan!"),
            backgroundColor: Colors.greenAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context);
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Gagal menyimpan data! Periksa kembali inputan Anda.",
            ),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF08080E),
      body: Stack(
        children: [
          // Ambient Glow
          Positioned(
            top: -150,
            right: -100,
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6A11CB).withOpacity(0.15),
                    blurRadius: 150,
                    spreadRadius: 50,
                  ),
                ],
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 20,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new,
                          color: Colors.white,
                          size: 20,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Text(
                        "Lengkapi Biodata",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          _buildField(
                            _namaController,
                            "Nama Lengkap",
                            Icons.person_outline,
                          ),
                          const SizedBox(height: 15),
                          _buildField(
                            _nisnController,
                            "NISN",
                            Icons.numbers,
                            isNumber: true,
                          ),
                          const SizedBox(height: 15),
                          _buildField(
                            _nikController,
                            "NIK",
                            Icons.credit_card,
                            isNumber: true,
                          ),
                          const SizedBox(height: 15),

                          Row(
                            children: [
                              Expanded(
                                child: _buildField(
                                  _tempatLahirController,
                                  "Tempat Lahir",
                                  Icons.map_outlined,
                                ),
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                child: _buildField(
                                  _tanggalLahirController,
                                  "YYYY-MM-DD",
                                  Icons.calendar_month_outlined,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 15),

                          _buildField(
                            _noHpController,
                            "Nomor HP",
                            Icons.phone_android,
                            isNumber: true,
                          ),
                          const SizedBox(height: 15),

                          // Dropdown Jenis Kelamin
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.03),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.05),
                              ),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _jenisKelamin,
                                isExpanded: true,
                                dropdownColor: const Color(0xFF1A1A2E),
                                icon: const Icon(
                                  Icons.arrow_drop_down,
                                  color: Colors.white54,
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: 'L',
                                    child: Text(
                                      "Laki-laki",
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ),
                                  DropdownMenuItem(
                                    value: 'P',
                                    child: Text(
                                      "Perempuan",
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ),
                                ],
                                onChanged: (v) =>
                                    setState(() => _jenisKelamin = v!),
                              ),
                            ),
                          ),

                          const SizedBox(height: 40),

                          // Submit Button
                          GestureDetector(
                            onTap: _isLoading ? null : _simpanData,
                            child: Container(
                              width: double.infinity,
                              height: 60,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF6A11CB),
                                    Color(0xFF2575FC),
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(
                                      0xFF6A11CB,
                                    ).withOpacity(0.3),
                                    blurRadius: 20,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: _isLoading
                                    ? const CircularProgressIndicator(
                                        color: Colors.white,
                                      )
                                    : const Text(
                                        "SIMPAN DATA",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 1.2,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 50),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildField(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool isNumber = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          icon: Icon(icon, color: Colors.white24, size: 20),
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white24, fontSize: 14),
          border: InputBorder.none,
        ),
        validator: (v) => v!.isEmpty ? "Wajib" : null,
      ),
    );
  }
}
