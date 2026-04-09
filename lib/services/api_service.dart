import 'dart:io';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Key storage untuk token JWT
  static const String _tokenKey = 'auth_token';

  final Dio _dio = Dio(
    BaseOptions(
      // 10.0.2.2 adalah IP localhost laptop jika menggunakan Android Emulator.
      // Jika pakai HP fisik, ganti ke IP laptop kamu (misal: 192.168.1.xx).
      baseUrl: 'http://127.0.0.1:8000/api',
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );

  // Helper: Ambil Token dari SharedPreferences
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // ================= AUTH FUNCTIONS =================

  // Fungsi Login
  Future<bool> login(String email, String password) async {
    try {
      final response = await _dio.post(
        '/login',
        data: {'email': email, 'password': password},
      );

      if (response.statusCode == 200) {
        // Simpan token yang didapat dari Laravel
        String token = response.data['access_token'] ?? response.data['token'];
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_tokenKey, token);
        return true;
      }
      return false;
    } catch (e) {
      if (e is DioException) print("Login Error: ${e.response?.data}");
      return false;
    }
  }

  // Fungsi Register (Solusi untuk error merah di RegisterPage)
  Future<bool> register(
    String name,
    String email,
    String password,
    String passwordConfirmation,
  ) async {
    try {
      final response = await _dio.post(
        '/register',
        data: {
          'name': name,
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirmation,
        },
      );

      // Laravel biasanya mengembalikan 201 Created atau 200 OK
      if (response.statusCode == 201 || response.statusCode == 200) {
        return true;
      }
      return false;
    } catch (e) {
      if (e is DioException) print("Register Error: ${e.response?.data}");
      return false;
    }
  }

  // Ambil Data Profile User yang sedang login
  Future<Map<String, dynamic>?> getProfile() async {
    try {
      String? token = await _getToken();
      if (token == null) return null;

      final response = await _dio.get(
        '/user',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return response.data;
    } catch (e) {
      if (e is DioException) print("Get Profile Error: ${e.response?.data}");
      return null;
    }
  }

  // ================= PESERTA FUNCTIONS =================

  // Simpan/Tambah data Biodata Siswa
  Future<Map<String, dynamic>?> storePeserta(Map<String, dynamic> data) async {
    try {
      String? token = await _getToken();

      final response = await _dio.post(
        '/peserta/store', // Pastikan endpoint ini sesuai dengan API Laravel kamu
        data: data,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return response.data;
    } catch (e) {
      if (e is DioException) print("Store Peserta Error: ${e.response?.data}");
      return null;
    }
  }

  // Simpan Pendaftaran (dengan Upload File)
  Future<Map<String, dynamic>?> storePendaftaran({
    required String ptnProdiId,
    required String kodeSeleksi,
    required String pesertaId,
    required String jalur,
    required String kartuIdentitasPath,
    required String raporPath,
    String? dokumenPrestasiPath,
  }) async {
    try {
      String? token = await _getToken();

      // Gunakan FormData untuk mengirim file (Multipart)
      FormData formData = FormData.fromMap({
        "ptn_dan_prodi": ptnProdiId,
        "kode_seleksi": kodeSeleksi,
        "peserta_id": pesertaId,
        "jalur": jalur,
        "kartu_identitas": await MultipartFile.fromFile(kartuIdentitasPath),
        "rapor": await MultipartFile.fromFile(raporPath),
      });

      if (dokumenPrestasiPath != null && dokumenPrestasiPath.isNotEmpty) {
        formData.files.add(
          MapEntry(
            "dokumen_prestasi",
            await MultipartFile.fromFile(dokumenPrestasiPath),
          ),
        );
      }

      final response = await _dio.post(
        '/pendaftaran/store',
        data: formData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'multipart/form-data', // Wajib untuk upload file
          },
        ),
      );
      return response.data;
    } catch (e) {
      if (e is DioException)
        print("Store Pendaftaran Error: ${e.response?.data}");
      return null;
    }
  }
}
