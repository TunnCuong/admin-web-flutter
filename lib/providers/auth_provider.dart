import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api_service.dart';

class AuthProvider extends ChangeNotifier {
  bool isAuthenticated = false;
  bool isLoading = true;
  String adminName = 'Admin';
  String adminEmail = 'admin@example.com';

  AuthProvider() {
    _checkSavedSession();
  }

  Future<void> _checkSavedSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('admin_token');
    if (token != null && token.isNotEmpty) {
      isAuthenticated = true;
      adminName = prefs.getString('admin_name') ?? 'Admin';
      adminEmail = prefs.getString('admin_email') ?? 'admin@example.com';
    }
    isLoading = false;
    notifyListeners();
  }

  Future<String?> login(String email, String password) async {
    try {
      final res = await ApiService.post('/auth/login', {
        'email': email.trim(),
        'password': password,
      });

      if (res['success'] == true) {
        final user = res['user'] ?? {};
        if (user['role'] != 'admin') {
          return 'Tài khoản này không có quyền quản trị viên (Admin).';
        }
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('admin_token', res['token'] ?? '');
        await prefs.setString('admin_name', user['fullName'] ?? 'Admin');
        await prefs.setString('admin_email', user['email'] ?? email);

        adminName = user['fullName'] ?? 'Admin';
        adminEmail = user['email'] ?? email;
        isAuthenticated = true;
        notifyListeners();
        return null;
      }
      return res['message'] ?? 'Email hoặc mật khẩu không đúng';
    } catch (e) {
      return e.toString().replaceAll('Exception: ', '');
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('admin_token');
    await prefs.remove('admin_name');
    await prefs.remove('admin_email');
    isAuthenticated = false;
    notifyListeners();
  }
}
