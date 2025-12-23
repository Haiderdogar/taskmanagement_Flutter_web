import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class UserProvider with ChangeNotifier {
  List<User> _users = [];
  bool _isLoading = false;

  List<User> get users => _users;
  bool get isLoading => _isLoading;

  Future<void> loadAllUsers() async {
    _isLoading = true;
    notifyListeners();

    try {
      _users = await ApiService.getAllMembers();
    } catch (e) {
      print('Error loading users: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> createUser(Map<String, dynamic> userData) async {
    try {
      final success = await ApiService.createMember(userData);
      if (success) {
        await loadAllUsers(); // Refresh the list
        return true;
      }
    } catch (e) {
      print('Error creating user: $e');
    }
    return false;
  }

  Future<bool> updateUser(int id, Map<String, dynamic> userData) async {
    try {
      final success = await ApiService.updateMember(id, userData);
      if (success) {
        await loadAllUsers(); // Refresh the list
        return true;
      }
    } catch (e) {
      print('Error updating user: $e');
    }
    return false;
  }

  Future<bool> deleteUser(int id) async {
    try {
      final success = await ApiService.deleteMember(id);
      if (success) {
        await loadAllUsers(); // Refresh the list
        return true;
      }
    } catch (e) {
      print('Error deleting user: $e');
    }
    return false;
  }

  List<User> get activeMembers => _users.where((user) => user.isActive && user.isMember).toList();
  List<User> get activeAdmins => _users.where((user) => user.isActive && user.isAdmin).toList();
}
