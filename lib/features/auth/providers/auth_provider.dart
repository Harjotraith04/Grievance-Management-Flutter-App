import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:logger/logger.dart';

import '../../../core/models/user.dart';
import '../../../core/network/api_client.dart';

// Auth state
class AuthState {
  final User? user;
  final bool isLoading;
  final String? error;

  const AuthState({this.user, this.isLoading = false, this.error});

  AuthState copyWith({User? user, bool? isLoading, String? error}) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// Auth notifier
class AuthNotifier extends StateNotifier<AuthState> {
  final ApiClient _apiClient;
  final FlutterSecureStorage _secureStorage;
  final Logger _logger;

  AuthNotifier({
    required ApiClient apiClient,
    required FlutterSecureStorage secureStorage,
    required Logger logger,
  }) : _apiClient = apiClient,
       _secureStorage = secureStorage,
       _logger = logger,
       super(const AuthState()) {
    _checkAuthStatus();
  }

  // Development mode flag - set to true to use mock authentication
  static const bool _isDevelopmentMode = true;

  Future<void> _checkAuthStatus() async {
    try {
      state = state.copyWith(isLoading: true);

      final token = await _secureStorage.read(key: 'jwt_token');
      if (token != null) {
        if (_isDevelopmentMode && token == 'mock-jwt-token') {
          // Restore mock user from stored token - check for admin role
          final email =
              await _secureStorage.read(key: 'user_email') ??
              'john.doe@example.com';

          String role = 'student';
          String name = 'John Doe';
          String department = 'Computer Science';

          if (email.toLowerCase().contains('admin')) {
            role = 'admin';
            name = 'Admin User';
            department = 'Administration';
          } else if (email.toLowerCase().contains('staff') ||
              email.toLowerCase().contains('officer')) {
            role = 'officer';
            name = 'Staff Officer';
            department = 'Student Affairs';
          }

          final mockUser = User(
            id: 'mock-user-${role}-123',
            name: name,
            email: email,
            role: role,
            collegeId: 'COLLEGE001',
            department: department,
          );
          state = state.copyWith(user: mockUser, isLoading: false);
          _logger.i('Mock user session restored');
        } else {
          // For real API, call getMe endpoint
          // final response = await _apiClient.getMe();
          // final user = User.fromJson(response.data);
          // state = state.copyWith(user: user, isLoading: false);
          state = state.copyWith(isLoading: false);
        }
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (e) {
      _logger.e('Auth check failed: $e');
      // Clear any stored tokens on error
      try {
        await _secureStorage.delete(key: 'jwt_token');
        await _secureStorage.delete(key: 'refresh_token');
      } catch (_) {
        // Ignore storage errors
      }
      state = state.copyWith(
        isLoading: false,
        error: null,
      ); // Don't show error for initial auth check
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      if (_isDevelopmentMode) {
        // Mock authentication for development
        _logger.i('Using mock authentication in development mode');

        // Simulate network delay
        await Future.delayed(const Duration(seconds: 1));

        // Determine role based on email
        String role = 'student';
        String name = 'John Doe';
        String department = 'Computer Science';

        if (email.toLowerCase().contains('admin')) {
          role = 'admin';
          name = 'Admin User';
          department = 'Administration';
        } else if (email.toLowerCase().contains('staff') ||
            email.toLowerCase().contains('officer')) {
          role = 'officer';
          name = 'Staff Officer';
          department = 'Student Affairs';
        }

        // Create user based on role
        final mockUser = User(
          id: 'mock-user-${role}-123',
          name: name,
          email: email,
          role: role,
          collegeId: 'COLLEGE001',
          department: department,
        ); // Store mock tokens
        await _secureStorage.write(key: 'jwt_token', value: 'mock-jwt-token');
        await _secureStorage.write(
          key: 'refresh_token',
          value: 'mock-refresh-token',
        );
        await _secureStorage.write(key: 'user_email', value: email);

        state = state.copyWith(user: mockUser, isLoading: false);
        _logger.i('Mock login successful for user: ${mockUser.email}');

        return true;
      }

      // Real API authentication (when not in development mode)
      final response = await _apiClient.login({
        'email': email,
        'password': password,
      });

      final data = response.data;
      final user = User.fromJson(data['user']);
      final token = data['accessToken'];
      final refreshToken = data['refreshToken'];

      await _apiClient.storeTokens(token, refreshToken);

      state = state.copyWith(user: user, isLoading: false);
      _logger.i('Login successful for user: ${user.email}');

      return true;
    } catch (e) {
      _logger.e('Login failed: $e');
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> loginWithSSO() async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      // TODO: Implement OAuth/SSO login
      // This would typically involve using flutter_appauth or similar

      _logger.w('SSO login not implemented yet');
      state = state.copyWith(
        isLoading: false,
        error: 'SSO login not implemented',
      );
      return false;
    } catch (e) {
      _logger.e('SSO login failed: $e');
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<void> logout() async {
    try {
      state = state.copyWith(isLoading: true);

      // Call logout endpoint
      await _apiClient.logout();

      // Clear local tokens
      await _apiClient.clearTokens();

      state = const AuthState();
      _logger.i('Logout successful');
    } catch (e) {
      _logger.e('Logout error: $e');
      // Clear tokens anyway
      await _apiClient.clearTokens();
      state = const AuthState();
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

// Providers
final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient();
});

final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage();
});

final loggerProvider = Provider<Logger>((ref) {
  return Logger();
});

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    apiClient: ref.read(apiClientProvider),
    secureStorage: ref.read(secureStorageProvider),
    logger: ref.read(loggerProvider),
  );
});

// Helper providers
final currentUserProvider = Provider<User?>((ref) {
  return ref.watch(authProvider).user;
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(authProvider).user != null;
});

final isLoadingProvider = Provider<bool>((ref) {
  return ref.watch(authProvider).isLoading;
});
