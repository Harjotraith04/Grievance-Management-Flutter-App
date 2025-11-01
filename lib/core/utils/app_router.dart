import 'package:flutter/material.dart';

import '../../features/auth/screens/login_screen.dart';
import '../../features/tickets/screens/dashboard_screen.dart';
import '../../features/students/screens/student_dashboard_screen.dart';
import '../../features/tickets/screens/new_ticket_screen.dart';
import '../../features/tickets/screens/create_ticket_screen.dart';
import '../../features/tickets/screens/ticket_list_screen.dart';
import '../../features/tickets/screens/ticket_detail_screen.dart';
import '../../features/admin/screens/admin_dashboard_screen.dart';
import '../../features/admin/screens/user_management_screen.dart';
import '../../features/admin/screens/system_settings_screen.dart';
import '../../features/notifications/screens/notifications_screen.dart';
import '../../app.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
      case '/splash':
        return MaterialPageRoute(
          builder: (_) => const SplashScreen(),
          settings: settings,
        );

      case '/login':
        return MaterialPageRoute(
          builder: (_) => const LoginScreen(),
          settings: settings,
        );

      case '/dashboard':
        return MaterialPageRoute(
          builder: (_) => const DashboardScreen(),
          settings: settings,
        );

      case '/student/dashboard':
        return MaterialPageRoute(
          builder: (_) => const StudentDashboardScreen(),
          settings: settings,
        );

      case '/tickets/new':
        return MaterialPageRoute(
          builder: (_) => const NewTicketScreen(),
          settings: settings,
        );

      case '/tickets/create':
        return MaterialPageRoute(
          builder: (_) => const CreateTicketScreen(),
          settings: settings,
        );

      case '/tickets':
        return MaterialPageRoute(
          builder: (_) => const TicketListScreen(),
          settings: settings,
        );

      case '/tickets/detail':
        final ticketId = settings.arguments as String?;
        if (ticketId == null) {
          return _errorRoute(settings);
        }
        return MaterialPageRoute(
          builder: (_) => TicketDetailScreen(ticketId: ticketId),
          settings: settings,
        );

      case '/admin':
        return MaterialPageRoute(
          builder: (_) => const AdminDashboardScreen(),
          settings: settings,
        );

      case '/notifications':
        return MaterialPageRoute(
          builder: (_) => const NotificationsScreen(),
          settings: settings,
        );

      case '/admin/dashboard':
        return MaterialPageRoute(
          builder: (_) => const AdminDashboardScreen(),
          settings: settings,
        );

      case '/admin/users':
        return MaterialPageRoute(
          builder: (_) => const UserManagementScreen(),
          settings: settings,
        );

      case '/admin/settings':
        return MaterialPageRoute(
          builder: (_) => const SystemSettingsScreen(),
          settings: settings,
        );

      default:
        return _errorRoute(settings);
    }
  }

  static Route<dynamic> _errorRoute(RouteSettings settings) {
    return MaterialPageRoute(
      builder: (context) => Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              const Text(
                'Page Not Found',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Route: ${settings.name}',
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () =>
                    Navigator.pushReplacementNamed(context, '/dashboard'),
                child: const Text('Go to Dashboard'),
              ),
            ],
          ),
        ),
      ),
      settings: settings,
    );
  }

  // Navigation helper methods
  static void pushNamed(
    BuildContext context,
    String routeName, {
    Object? arguments,
  }) {
    Navigator.pushNamed(context, routeName, arguments: arguments);
  }

  static void pushReplacementNamed(
    BuildContext context,
    String routeName, {
    Object? arguments,
  }) {
    Navigator.pushReplacementNamed(context, routeName, arguments: arguments);
  }

  static void pushAndRemoveUntil(
    BuildContext context,
    String routeName, {
    Object? arguments,
  }) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      routeName,
      (route) => false,
      arguments: arguments,
    );
  }

  static void pop(BuildContext context, [Object? result]) {
    Navigator.pop(context, result);
  }

  static bool canPop(BuildContext context) {
    return Navigator.canPop(context);
  }
}
