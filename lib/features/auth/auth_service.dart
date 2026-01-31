import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService extends ChangeNotifier {
  bool _isAuthenticated = false;
  String? _name;
  String? _email;

  bool get isAuthenticated => _isAuthenticated;
  String? get name => _name;
  String? get email => _email;

  Future<void> checkAuth() async {
    final prefs = await SharedPreferences.getInstance();
    _isAuthenticated = prefs.getBool('is_authenticated') ?? false;
    if (_isAuthenticated) {
      _name = prefs.getString('user_name');
      _email = prefs.getString('user_email');
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final storedEmail = prefs.getString('user_email');
    final storedPassword = prefs.getString('user_password');

    if (storedEmail == email && storedPassword == password) {
      await prefs.setBool('is_authenticated', true);
      _isAuthenticated = true;
      _name = prefs.getString(
        'user_name',
      );
      _email = storedEmail;
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> register(String email, String password, String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_email', email);
    await prefs.setString('user_password', password);
    await prefs.setString('user_name', name);
    await prefs.setBool('is_authenticated', true);
    _isAuthenticated = true;
    _name = name;
    _email = email;
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_authenticated', false);
    _isAuthenticated = false;
    notifyListeners();
  }
}
