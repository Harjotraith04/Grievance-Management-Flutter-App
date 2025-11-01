import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';

import '../../../core/models/user.dart';
import '../../auth/providers/auth_provider.dart';

// User state
class UserState {
  final List<User> users;
  final bool isLoading;
  final String? error;
  final Map<String, int> statistics;

  const UserState({
    this.users = const [],
    this.isLoading = false,
    this.error,
    this.statistics = const {},
  });

  UserState copyWith({
    List<User>? users,
    bool? isLoading,
    String? error,
    Map<String, int>? statistics,
  }) {
    return UserState(
      users: users ?? this.users,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      statistics: statistics ?? this.statistics,
    );
  }
}

// User notifier
class UserNotifier extends StateNotifier<UserState> {
  final Logger _logger;

  // In-memory storage for development
  static final List<User> _memoryUsers = [
    // Default admin user
    User(
      id: 'admin001',
      email: 'admin@college.edu',
      name: 'System Administrator',
      role: 'admin',
      collegeId: 'COLLEGE001',
    ),
    // Default officer users
    User(
      id: 'officer001',
      email: 'academic.officer@college.edu',
      name: 'Academic Officer',
      role: 'officer',
      collegeId: 'COLLEGE001',
      department: 'Academic Affairs',
    ),
    User(
      id: 'officer002',
      email: 'hostel.officer@college.edu',
      name: 'Hostel Officer',
      role: 'officer',
      collegeId: 'COLLEGE001',
      department: 'Hostel Management',
    ),
    // Sample student users
    User(
      id: 'student001',
      email: 'john.doe@student.college.edu',
      name: 'John Doe',
      role: 'student',
      collegeId: 'COLLEGE001',
      department: 'Computer Science',
    ),
    User(
      id: 'student002',
      email: 'jane.smith@student.college.edu',
      name: 'Jane Smith',
      role: 'student',
      collegeId: 'COLLEGE001',
      department: 'Electrical Engineering',
    ),
  ];

  UserNotifier({
    required Logger logger,
  }) : _logger = logger,
       super(const UserState()) {
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      // Load users from memory storage
      final users = List<User>.from(_memoryUsers);
      
      // Calculate statistics
      final stats = _calculateStatistics(users);

      state = state.copyWith(
        users: users,
        statistics: stats,
        isLoading: false,
      );

      _logger.i('Loaded ${users.length} users from storage');
    } catch (e) {
      _logger.e('Failed to load users: $e');
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load users: $e',
      );
    }
  }

  Future<bool> createUser({
    required String email,
    required String name,
    required String role,
    String? department,
  }) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      // Check if user already exists
      if (_memoryUsers.any((user) => user.email == email)) {
        throw Exception('User with this email already exists');
      }

      // Generate user ID
      final userId = 'user_${DateTime.now().millisecondsSinceEpoch}';

      // Create new user
      final newUser = User(
        id: userId,
        email: email,
        name: name,
        role: role,
        collegeId: 'COLLEGE001',
        department: department,
      );

      // Add to memory storage
      _memoryUsers.add(newUser);

      // Update state
      final updatedUsers = List<User>.from(_memoryUsers);
      final stats = _calculateStatistics(updatedUsers);

      state = state.copyWith(
        users: updatedUsers,
        statistics: stats,
        isLoading: false,
      );

      _logger.i('Created new user: ${newUser.email}');
      return true;
    } catch (e) {
      _logger.e('Failed to create user: $e');
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to create user: $e',
      );
      return false;
    }
  }

  Future<bool> updateUser({
    required String userId,
    String? name,
    String? role,
    String? department,
  }) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      // Find user
      final userIndex = _memoryUsers.indexWhere((u) => u.id == userId);
      if (userIndex == -1) {
        throw Exception('User not found');
      }

      final oldUser = _memoryUsers[userIndex];
      final updatedUser = oldUser.copyWith(
        name: name,
        role: role,
        department: department,
      );

      _memoryUsers[userIndex] = updatedUser;

      // Update state
      final updatedUsers = List<User>.from(_memoryUsers);
      final stats = _calculateStatistics(updatedUsers);

      state = state.copyWith(
        users: updatedUsers,
        statistics: stats,
        isLoading: false,
      );

      _logger.i('Updated user: ${updatedUser.email}');
      return true;
    } catch (e) {
      _logger.e('Failed to update user: $e');
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to update user: $e',
      );
      return false;
    }
  }

  Future<bool> deleteUser(String userId) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      // Find and remove user
      final userIndex = _memoryUsers.indexWhere((u) => u.id == userId);
      if (userIndex == -1) {
        throw Exception('User not found');
      }

      final removedUser = _memoryUsers.removeAt(userIndex);

      // Update state
      final updatedUsers = List<User>.from(_memoryUsers);
      final stats = _calculateStatistics(updatedUsers);

      state = state.copyWith(
        users: updatedUsers,
        statistics: stats,
        isLoading: false,
      );

      _logger.i('Deleted user: ${removedUser.email}');
      return true;
    } catch (e) {
      _logger.e('Failed to delete user: $e');
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to delete user: $e',
      );
      return false;
    }
  }

  Future<bool> blockUser(String userId) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      // Find user
      final userIndex = _memoryUsers.indexWhere((u) => u.id == userId);
      if (userIndex == -1) {
        throw Exception('User not found');
      }

      final oldUser = _memoryUsers[userIndex];
      final updatedUser = oldUser.copyWith(isBlocked: true);

      _memoryUsers[userIndex] = updatedUser;

      // Update state
      final updatedUsers = List<User>.from(_memoryUsers);
      final stats = _calculateStatistics(updatedUsers);

      state = state.copyWith(
        users: updatedUsers,
        statistics: stats,
        isLoading: false,
      );

      _logger.i('Blocked user: ${oldUser.email}');
      return true;
    } catch (e) {
      _logger.e('Failed to block user: $e');
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to block user: $e',
      );
      return false;
    }
  }

  Future<bool> unblockUser(String userId) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      // Find user
      final userIndex = _memoryUsers.indexWhere((u) => u.id == userId);
      if (userIndex == -1) {
        throw Exception('User not found');
      }

      final oldUser = _memoryUsers[userIndex];
      final updatedUser = oldUser.copyWith(isBlocked: false);

      _memoryUsers[userIndex] = updatedUser;

      // Update state
      final updatedUsers = List<User>.from(_memoryUsers);
      final stats = _calculateStatistics(updatedUsers);

      state = state.copyWith(
        users: updatedUsers,
        statistics: stats,
        isLoading: false,
      );

      _logger.i('Unblocked user: ${oldUser.email}');
      return true;
    } catch (e) {
      _logger.e('Failed to unblock user: $e');
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to unblock user: $e',
      );
      return false;
    }
  }

  List<User> getUsersByRole(String role) {
    return state.users.where((user) => user.role == role).toList();
  }

  User? getUserById(String userId) {
    try {
      return state.users.firstWhere((user) => user.id == userId);
    } catch (e) {
      return null;
    }
  }

  User? getUserByEmail(String email) {
    try {
      return state.users.firstWhere((user) => user.email == email);
    } catch (e) {
      return null;
    }
  }

  Map<String, int> _calculateStatistics(List<User> users) {
    final stats = <String, int>{};
    
    stats['total'] = users.length;
    stats['students'] = users.where((u) => u.role == 'student').length;
    stats['officers'] = users.where((u) => u.role == 'officer').length;
    stats['admins'] = users.where((u) => u.role == 'admin').length;
    
    return stats;
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  Future<void> refreshUsers() async {
    await _loadUsers();
  }
}

// Providers
final userProvider = StateNotifierProvider<UserNotifier, UserState>((ref) {
  return UserNotifier(
    logger: ref.read(loggerProvider),
  );
});

// Derived providers for specific data
final usersByRoleProvider = Provider.family<List<User>, String>((ref, role) {
  final userState = ref.watch(userProvider);
  return userState.users.where((user) => user.role == role).toList();
});

final userStatisticsProvider = Provider<Map<String, int>>((ref) {
  final userState = ref.watch(userProvider);
  return userState.statistics;
});