import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/task.dart';
import '../utils/api_config.dart';
import '../utils/api_exception.dart';

class ApiService {
  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  static Future<Map<String, String>> _getAuthHeaders() async {
    final token = await _getToken();
    if (token == null) {
      throw UnauthorizedException();
    }
    return ApiConfig.getAuthHeaders(token);
  }

  static Future<T> _handleResponse<T>(
    http.Response response,
    T Function(Map<String, dynamic>) fromJson, {
    String? endpoint,
  }) async {
    try {
      switch (response.statusCode) {
        case 200:
        case 201:
          final data = jsonDecode(response.body);
          if (data is Map<String, dynamic>) {
            return fromJson(data);
          } else if (data is List) {
            // Handle list responses
            return data as T;
          }
          throw ApiException(
            message: 'Unexpected response format',
            statusCode: response.statusCode,
            endpoint: endpoint,
          );
        case 401:
          throw UnauthorizedException(endpoint: endpoint);
        case 404:
          throw ApiException(
            message: 'Resource not found',
            statusCode: 404,
            endpoint: endpoint,
          );
        case 500:
          throw ServerException(endpoint: endpoint);
        default:
          final errorData = jsonDecode(response.body);
          throw ApiException(
            message: errorData['message'] ?? 'Unknown error occurred',
            statusCode: response.statusCode,
            endpoint: endpoint,
          );
      }
    } on FormatException {
      throw ApiException(
        message: 'Invalid response format',
        statusCode: response.statusCode,
        endpoint: endpoint,
      );
    }
  }

  static Future<bool> _handleBooleanResponse(
    http.Response response, {
    String? endpoint,
  }) async {
    switch (response.statusCode) {
      case 200:
      case 201:
        return true;
      case 401:
        throw UnauthorizedException(endpoint: endpoint);
      case 404:
        throw ApiException(
          message: 'Resource not found',
          statusCode: 404,
          endpoint: endpoint,
        );
      case 500:
        throw ServerException(endpoint: endpoint);
      default:
        return false;
    }
  }

  // Authentication
  static Future<Map<String, dynamic>?> login(
    String email,
    String password,
  ) async {
    try {
      final String url = '${ApiConfig.baseUrl}${ApiConfig.loginEndpoint}';

      // Print the full URL for debugging
      print('Attempting login API call to: $url');
      print("---------------------------------");
      final response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}${ApiConfig.loginEndpoint}'),
            headers: ApiConfig.defaultHeaders,
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } on SocketException {
      throw NetworkException(endpoint: ApiConfig.loginEndpoint);
    } on HttpException {
      throw NetworkException(endpoint: ApiConfig.loginEndpoint);
    } catch (e) {
      throw ApiException(
        message: 'Login failed: ${e.toString()}',
        endpoint: ApiConfig.loginEndpoint,
      );
    }
  }

  // Admin - Member Management
  static Future<bool> createMember(Map<String, dynamic> memberData) async {
    try {
      final response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}${ApiConfig.adminMembersEndpoint}'),
            headers: await _getAuthHeaders(),
            body: jsonEncode(memberData),
          )
          .timeout(const Duration(seconds: 10));

      return await _handleBooleanResponse(
        response,
        endpoint: ApiConfig.adminMembersEndpoint,
      );
    } on SocketException {
      throw NetworkException(endpoint: ApiConfig.adminMembersEndpoint);
    }
  }

  static Future<List<User>> getAllMembers() async {
    try {
      final response = await http
          .get(
            Uri.parse('${ApiConfig.baseUrl}${ApiConfig.adminMembersEndpoint}'),
            headers: await _getAuthHeaders(),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => User.fromJson(json)).toList();
      }
      return [];
    } on SocketException {
      throw NetworkException(endpoint: ApiConfig.adminMembersEndpoint);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(
        message: 'Failed to load members: ${e.toString()}',
        endpoint: ApiConfig.adminMembersEndpoint,
      );
    }
  }

  static Future<User?> getMember(int id) async {
    try {
      final response = await http
          .get(
            Uri.parse(
              '${ApiConfig.baseUrl}${ApiConfig.adminMembersEndpoint}/$id',
            ),
            headers: await _getAuthHeaders(),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return User.fromJson(jsonDecode(response.body));
      }
      return null;
    } on SocketException {
      throw NetworkException(endpoint: '${ApiConfig.adminMembersEndpoint}/$id');
    }
  }

  static Future<bool> updateMember(
    int id,
    Map<String, dynamic> memberData,
  ) async {
    try {
      final response = await http
          .put(
            Uri.parse(
              '${ApiConfig.baseUrl}${ApiConfig.adminMembersEndpoint}/$id',
            ),
            headers: await _getAuthHeaders(),
            body: jsonEncode(memberData),
          )
          .timeout(const Duration(seconds: 10));

      return await _handleBooleanResponse(
        response,
        endpoint: '${ApiConfig.adminMembersEndpoint}/$id',
      );
    } on SocketException {
      throw NetworkException(endpoint: '${ApiConfig.adminMembersEndpoint}/$id');
    }
  }

  static Future<bool> deleteMember(int id) async {
    try {
      final response = await http
          .delete(
            Uri.parse(
              '${ApiConfig.baseUrl}${ApiConfig.adminMembersEndpoint}/$id',
            ),
            headers: await _getAuthHeaders(),
          )
          .timeout(const Duration(seconds: 10));

      return await _handleBooleanResponse(
        response,
        endpoint: '${ApiConfig.adminMembersEndpoint}/$id',
      );
    } on SocketException {
      throw NetworkException(endpoint: '${ApiConfig.adminMembersEndpoint}/$id');
    }
  }

  // Admin - Task Management
  static Future<int?> createTask(Map<String, dynamic> taskData) async {
    try {
      final response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}${ApiConfig.adminTasksEndpoint}'),
            headers: await _getAuthHeaders(),
            body: jsonEncode(taskData),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['id'];
      }
      return null;
    } on SocketException {
      throw NetworkException(endpoint: ApiConfig.adminTasksEndpoint);
    }
  }

  static Future<List<Task>> getAllTasks({
    String? status,
    DateTime? deadline,
  }) async {
    try {
      String url = '${ApiConfig.baseUrl}${ApiConfig.adminTasksEndpoint}';
      List<String> queryParams = [];

      if (status != null) queryParams.add('status=$status');
      if (deadline != null)
        queryParams.add('deadline=${deadline.toIso8601String()}');

      if (queryParams.isNotEmpty) {
        url += '?${queryParams.join('&')}';
      }

      final response = await http
          .get(Uri.parse(url), headers: await _getAuthHeaders())
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Task.fromJson(json)).toList();
      }
      return [];
    } on SocketException {
      throw NetworkException(endpoint: ApiConfig.adminTasksEndpoint);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(
        message: 'Failed to load tasks: ${e.toString()}',
        endpoint: ApiConfig.adminTasksEndpoint,
      );
    }
  }

  static Future<Task?> getTask(int id) async {
    try {
      final response = await http
          .get(
            Uri.parse(
              '${ApiConfig.baseUrl}${ApiConfig.adminTasksEndpoint}/$id',
            ),
            headers: await _getAuthHeaders(),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return Task.fromJson(jsonDecode(response.body));
      }
      return null;
    } on SocketException {
      throw NetworkException(endpoint: '${ApiConfig.adminTasksEndpoint}/$id');
    }
  }

  static Future<bool> updateTask(int id, Map<String, dynamic> taskData) async {
    try {
      final response = await http
          .put(
            Uri.parse(
              '${ApiConfig.baseUrl}${ApiConfig.adminTasksEndpoint}/$id',
            ),
            headers: await _getAuthHeaders(),
            body: jsonEncode(taskData),
          )
          .timeout(const Duration(seconds: 10));

      return await _handleBooleanResponse(
        response,
        endpoint: '${ApiConfig.adminTasksEndpoint}/$id',
      );
    } on SocketException {
      throw NetworkException(endpoint: '${ApiConfig.adminTasksEndpoint}/$id');
    }
  }

  static Future<bool> deleteTask(int id) async {
    try {
      final response = await http
          .delete(
            Uri.parse(
              '${ApiConfig.baseUrl}${ApiConfig.adminTasksEndpoint}/$id',
            ),
            headers: await _getAuthHeaders(),
          )
          .timeout(const Duration(seconds: 10));

      return await _handleBooleanResponse(
        response,
        endpoint: '${ApiConfig.adminTasksEndpoint}/$id',
      );
    } on SocketException {
      throw NetworkException(endpoint: '${ApiConfig.adminTasksEndpoint}/$id');
    }
  }

  // Admin - Task Assignment
  static Future<bool> assignTask(
    int taskId,
    int memberId,
    DateTime deadline,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse(
              '${ApiConfig.baseUrl}${ApiConfig.adminTaskAssignEndpoint}',
            ),
            headers: await _getAuthHeaders(),
            body: jsonEncode({
              'taskId': taskId,
              'memberId': memberId,
              'deadline': deadline.toIso8601String(),
            }),
          )
          .timeout(const Duration(seconds: 10));

      return await _handleBooleanResponse(
        response,
        endpoint: ApiConfig.adminTaskAssignEndpoint,
      );
    } on SocketException {
      throw NetworkException(endpoint: ApiConfig.adminTaskAssignEndpoint);
    }
  }

  static Future<bool> unassignTask(int taskId) async {
    try {
      final response = await http
          .post(
            Uri.parse(
              '${ApiConfig.baseUrl}${ApiConfig.adminTasksEndpoint}/$taskId/unassign',
            ),
            headers: await _getAuthHeaders(),
          )
          .timeout(const Duration(seconds: 10));

      return await _handleBooleanResponse(
        response,
        endpoint: '${ApiConfig.adminTasksEndpoint}/$taskId/unassign',
      );
    } on SocketException {
      throw NetworkException(
        endpoint: '${ApiConfig.adminTasksEndpoint}/$taskId/unassign',
      );
    }
  }

  // Member - Task Management
  static Future<List<Task>> getAssignedTasks() async {
    try {
      final response = await http
          .get(
            Uri.parse('${ApiConfig.baseUrl}${ApiConfig.memberTasksEndpoint}'),
            headers: await _getAuthHeaders(),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Task.fromJson(json)).toList();
      }
      return [];
    } on SocketException {
      throw NetworkException(endpoint: ApiConfig.memberTasksEndpoint);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(
        message: 'Failed to load assigned tasks: ${e.toString()}',
        endpoint: ApiConfig.memberTasksEndpoint,
      );
    }
  }

  static Future<bool> updateTaskStatus(int taskId, String status) async {
    try {
      final response = await http
          .put(
            Uri.parse(
              '${ApiConfig.baseUrl}${ApiConfig.memberTasksEndpoint}/$taskId/status',
            ),
            headers: await _getAuthHeaders(),
            body: jsonEncode({'status': status}),
          )
          .timeout(const Duration(seconds: 10));

      return await _handleBooleanResponse(
        response,
        endpoint: '${ApiConfig.memberTasksEndpoint}/$taskId/status',
      );
    } on SocketException {
      throw NetworkException(
        endpoint: '${ApiConfig.memberTasksEndpoint}/$taskId/status',
      );
    }
  }
}
