class ApiConfig {
  // Base URLs for the API
  static const String httpsBaseUrl = 'https://www.dogar.tech/api';
  static const String httpBaseUrl = 'http://www.dogar.tech/api/api';

  static String get baseUrl {
    // Try HTTPS first, fallback to HTTP if needed
    // In production, you might want to make this configurable
    return httpsBaseUrl;
  }

  // Alternative method to use HTTP
  static String get httpUrl => httpBaseUrl;

  // API Endpoints
  static const String loginEndpoint = '/auth/login';

  // Admin endpoints
  static const String adminMembersEndpoint = '/admin/members';
  static const String adminTasksEndpoint = '/admin/tasks';
  static const String adminTaskAssignEndpoint = '/admin/tasks/assign';

  // Member endpoints
  static const String memberTasksEndpoint = '/member/tasks';

  // HTTP Headers
  static Map<String, String> get defaultHeaders => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  static Map<String, String> getAuthHeaders(String token) => {
    ...defaultHeaders,
    'Authorization': 'Bearer $token',
  };

  static void useHttpUrl() {
    // This could be used for development/testing
    // Implementation would require making baseUrl non-static
  }
}
