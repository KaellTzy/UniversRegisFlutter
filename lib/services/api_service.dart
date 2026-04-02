import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  final Dio _dio = Dio(
    BaseOptions(
      // Ganti IP ini ke IP Laptopmu jika running di HP Fisik (misal: 192.168.x.x)
      baseUrl: 'http://127.0.0.1:8000/api',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  // Helper untuk mengambil Token dari Storage
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  // ================= AUTH FUNCTIONS =================

  Future<bool> register(
    String name,
    String email,
    String password,
    String passwordConfirm,
  ) async {
    try {
      final response = await _dio.post(
        '/register',
        data: {
          'name': name,
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirm,
        },
      );
      return response.statusCode == 201;
    } catch (e) {
      print("Error Register: $e");
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      final response = await _dio.post(
        '/login',
        data: {'email': email, 'password': password},
      );

      if (response.statusCode == 200) {
        String token = response.data['access_token'];
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', token);
        return true;
      }
      return false;
    } catch (e) {
      print("Error Login: $e");
      return false;
    }
  }

  Future<Map<String, dynamic>?> getProfile() async {
    try {
      String? token = await _getToken();
      final response = await _dio.get(
        '/me',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return response.data;
    } catch (e) {
      print("Error Get Profile: $e");
      return null;
    }
  }

  Future<bool> logout() async {
    try {
      String? token = await _getToken();
      await _dio.post(
        '/logout',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token'); // Hapus token lokal
      return true;
    } catch (e) {
      print("Error Logout: $e");
      return false;
    }
  }

  // ================= ADMIN FUNCTIONS =================

  // Ambil semua daftar user (Admin Only)
  Future<List<dynamic>> getAllUsers() async {
    try {
      String? token = await _getToken();
      final response = await _dio.get(
        '/admin/users',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return response.data; // Mengembalikan List of Users
    } catch (e) {
      print("Error Admin Get Users: $e");
      return [];
    }
  }

  // Update data user lain (Admin Only)
  Future<bool> updateUser(int id, Map<String, dynamic> data) async {
    try {
      String? token = await _getToken();
      final response = await _dio.put(
        '/admin/users/$id',
        data: data,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Error Admin Update User: $e");
      return false;
    }
  }

  // Hapus user (Admin Only)
  Future<bool> deleteUser(int id) async {
    try {
      String? token = await _getToken();
      final response = await _dio.delete(
        '/admin/users/$id',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Error Admin Delete User: $e");
      return false;
    }
  }
}
