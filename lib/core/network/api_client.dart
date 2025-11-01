import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:logger/logger.dart';

class ApiClient {
  static const String baseUrl =
      'https://your-api-base-url.com/api'; // TODO: Replace with actual API URL

  late final Dio _dio;
  final FlutterSecureStorage _secureStorage;
  final Logger _logger;

  ApiClient({FlutterSecureStorage? secureStorage, Logger? logger})
    : _secureStorage = secureStorage ?? const FlutterSecureStorage(),
      _logger = logger ?? Logger() {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _setupInterceptors();
  }

  void _setupInterceptors() {
    // Auth interceptor
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _secureStorage.read(key: 'jwt_token');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          _logger.d('Request: ${options.method} ${options.uri}');
          handler.next(options);
        },
        onResponse: (response, handler) {
          _logger.d(
            'Response: ${response.statusCode} ${response.requestOptions.uri}',
          );
          handler.next(response);
        },
        onError: (error, handler) {
          _logger.e(
            'Error: ${error.response?.statusCode} ${error.requestOptions.uri}',
          );
          handler.next(error);
        },
      ),
    );

    // Retry interceptor for network failures
    _dio.interceptors.add(
      InterceptorsWrapper(
        onError: (error, handler) async {
          if (error.type == DioExceptionType.connectionTimeout ||
              error.type == DioExceptionType.receiveTimeout ||
              error.type == DioExceptionType.sendTimeout) {
            // Retry logic can be implemented here
            _logger.w(
              'Network timeout, you might want to implement retry logic',
            );
          }

          // Handle 401 Unauthorized - token might be expired
          if (error.response?.statusCode == 401) {
            await _secureStorage.delete(key: 'jwt_token');
            await _secureStorage.delete(key: 'refresh_token');
            // Navigate to login screen - this should be handled by auth provider
          }

          handler.next(error);
        },
      ),
    );
  }

  Dio get dio => _dio;

  // Auth endpoints
  Future<Response> login(Map<String, dynamic> credentials) {
    return _dio.post('/auth/login', data: credentials);
  }

  Future<Response> getMe() {
    return _dio.get('/auth/me');
  }

  Future<Response> logout() {
    return _dio.post('/auth/logout');
  }

  // Ticket endpoints
  Future<Response> createTicket(Map<String, dynamic> ticketData) {
    return _dio.post('/tickets', data: ticketData);
  }

  Future<Response> getTickets({
    String? userId,
    String? status,
    String? category,
    String? query,
    int? page,
    int? limit,
  }) {
    return _dio.get(
      '/tickets',
      queryParameters: {
        if (userId != null) 'user': userId,
        if (status != null) 'status': status,
        if (category != null) 'category': category,
        if (query != null) 'q': query,
        if (page != null) 'page': page,
        if (limit != null) 'limit': limit,
      },
    );
  }

  Future<Response> getTicket(String ticketId) {
    return _dio.get('/tickets/$ticketId');
  }

  Future<Response> updateTicket(String ticketId, Map<String, dynamic> updates) {
    return _dio.patch('/tickets/$ticketId', data: updates);
  }

  Future<Response> addComment(String ticketId, Map<String, dynamic> comment) {
    return _dio.post('/tickets/$ticketId/comment', data: comment);
  }

  // File upload
  Future<Response> uploadAttachment(String filePath, String ticketId) {
    final formData = FormData.fromMap({
      'file': MultipartFile.fromFileSync(filePath),
      'ticketId': ticketId,
    });
    return _dio.post('/attachments', data: formData);
  }

  // Admin endpoints
  Future<Response> getAdminQueue({
    String? category,
    String? priority,
    String? status,
    int? page,
    int? limit,
  }) {
    return _dio.get(
      '/admin/queue',
      queryParameters: {
        if (category != null) 'category': category,
        if (priority != null) 'priority': priority,
        if (status != null) 'status': status,
        if (page != null) 'page': page,
        if (limit != null) 'limit': limit,
      },
    );
  }

  Future<Response> assignTicket(String ticketId, String assigneeId) {
    return _dio.patch('/tickets/$ticketId', data: {'assigneeId': assigneeId});
  }

  Future<Response> claimTicket(String ticketId) {
    return _dio.patch('/tickets/$ticketId/claim');
  }

  // AI endpoints
  Future<Response> predictTicketCategory(String text) {
    return _dio.post('/ai/predict', data: {'text': text});
  }

  Future<Response> checkDuplicates(String text) {
    return _dio.post('/ai/duplicate-check', data: {'text': text});
  }

  // Analytics endpoints
  Future<Response> getAnalyticsSummary() {
    return _dio.get('/analytics/summary');
  }

  // Notifications
  Future<Response> getNotifications({int? page, int? limit}) {
    return _dio.get(
      '/notifications',
      queryParameters: {
        if (page != null) 'page': page,
        if (limit != null) 'limit': limit,
      },
    );
  }

  Future<Response> markNotificationAsRead(String notificationId) {
    return _dio.patch('/notifications/$notificationId/read');
  }

  Future<Response> markAllNotificationsAsRead() {
    return _dio.patch('/notifications/mark-all-read');
  }

  // Store tokens securely
  Future<void> storeTokens(String accessToken, [String? refreshToken]) async {
    await _secureStorage.write(key: 'jwt_token', value: accessToken);
    if (refreshToken != null) {
      await _secureStorage.write(key: 'refresh_token', value: refreshToken);
    }
  }

  // Clear tokens
  Future<void> clearTokens() async {
    await _secureStorage.delete(key: 'jwt_token');
    await _secureStorage.delete(key: 'refresh_token');
  }
}
