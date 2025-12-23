import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/api_service.dart';

class TaskProvider with ChangeNotifier {
  List<Task> _tasks = [];
  List<Task> _assignedTasks = [];
  bool _isLoading = false;

  List<Task> get tasks => _tasks;
  List<Task> get assignedTasks => _assignedTasks;
  bool get isLoading => _isLoading;

  // Admin methods
  Future<void> loadAllTasks({String? status, DateTime? deadline}) async {
    _isLoading = true;
    notifyListeners();

    try {
      _tasks = await ApiService.getAllTasks(status: status, deadline: deadline);
    } catch (e) {
      print('Error loading tasks: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> createTask(Map<String, dynamic> taskData) async {
    try {
      final taskId = await ApiService.createTask(taskData);
      if (taskId != null) {
        await loadAllTasks(); // Refresh the list
        return true;
      }
    } catch (e) {
      print('Error creating task: $e');
    }
    return false;
  }

  Future<bool> updateTask(int id, Map<String, dynamic> taskData) async {
    try {
      final success = await ApiService.updateTask(id, taskData);
      if (success) {
        await loadAllTasks(); // Refresh the list
        return true;
      }
    } catch (e) {
      print('Error updating task: $e');
    }
    return false;
  }

  Future<bool> deleteTask(int id) async {
    try {
      final success = await ApiService.deleteTask(id);
      if (success) {
        await loadAllTasks(); // Refresh the list
        return true;
      }
    } catch (e) {
      print('Error deleting task: $e');
    }
    return false;
  }

  Future<bool> assignTask(int taskId, int memberId, DateTime deadline) async {
    try {
      final success = await ApiService.assignTask(taskId, memberId, deadline);
      if (success) {
        await loadAllTasks(); // Refresh the list
        return true;
      }
    } catch (e) {
      print('Error assigning task: $e');
    }
    return false;
  }

  Future<bool> unassignTask(int taskId) async {
    try {
      final success = await ApiService.unassignTask(taskId);
      if (success) {
        await loadAllTasks(); // Refresh the list
        return true;
      }
    } catch (e) {
      print('Error unassigning task: $e');
    }
    return false;
  }

  // Member methods
  Future<void> loadAssignedTasks() async {
    _isLoading = true;
    notifyListeners();

    try {
      _assignedTasks = await ApiService.getAssignedTasks();
    } catch (e) {
      print('Error loading assigned tasks: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> updateTaskStatus(int taskId, String status) async {
    try {
      final success = await ApiService.updateTaskStatus(taskId, status);
      if (success) {
        await loadAssignedTasks(); // Refresh the list
        return true;
      }
    } catch (e) {
      print('Error updating task status: $e');
    }
    return false;
  }

  // Utility methods
  List<Task> getTasksByStatus(String status) {
    return _tasks.where((task) => task.status == status).toList();
  }

  List<Task> getAssignedTasksByStatus(String status) {
    return _assignedTasks.where((task) => task.status == status).toList();
  }
}
