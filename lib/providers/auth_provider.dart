import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'dart:convert';
import '../models/user.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  String? _token;
  bool _isLoading = false;

  User? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null && _token != null;

  Future<void> checkAuthStatus() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      final userJson = prefs.getString('user_data');

      if (token != null && userJson != null) {
        if (!JwtDecoder.isExpired(token)) {
          _token = token;
          _user = User.fromJson(jsonDecode(userJson));
        } else {
          // Token expired, clear stored data
          await logout();
        }
      }
    } catch (e) {
      print('Error checking auth status: $e');
      await logout();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.login(email, password);

      if (response != null && response['token'] != null) {
        _token = response['token'];

        Map<String, dynamic> decodedToken = JwtDecoder.decode(_token!);

        // Extract user information from JWT payload
        _user = User(
          id: decodedToken['id'] ?? decodedToken['userId'] ?? 1,
          email: decodedToken['email'] ?? email,
          name:
              decodedToken['name'] ??
              decodedToken['username'] ??
              email.split('@')[0],
          role: decodedToken['role'] ?? response['role'] ?? 'member',
          createdAt: DateTime.now(),
          isActive: true,
        );

        // Save to SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', _token!);
        await prefs.setString('user_data', jsonEncode(_user!.toJson()));

        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      print('Login error: $e');
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    _user = null;
    _token = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_data');

    notifyListeners();
  }

  bool isTokenExpired() {
    if (_token == null) return true;
    try {
      return JwtDecoder.isExpired(_token!);
    } catch (e) {
      return true;
    }
  }

  DateTime? getTokenExpirationDate() {
    if (_token == null) return null;
    try {
      return JwtDecoder.getExpirationDate(_token!);
    } catch (e) {
      return null;
    }
  }
}
