import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:logger/logger.dart';

class AppInit {
  static final Logger _logger = Logger();

  static Future<void> initialize() async {
    try {
      // Load environment variables (skip on web if file doesn't exist)
      try {
        await dotenv.load(fileName: '.env');
        _logger.i('Environment variables loaded');
      } catch (e) {
        _logger.w('Could not load .env file (this is normal on web): $e');
      }

      // Initialize Hive for local storage (skip on web if problematic)
      try {
        if (!kIsWeb) {
          await Hive.initFlutter();
          _logger.i('Hive initialized');
        } else {
          _logger.i('Skipping Hive initialization on web');
        }
      } catch (e) {
        _logger.w('Hive initialization failed: $e');
      }

      // Register Hive adapters here when needed
      // await _registerHiveAdapters();

      // Initialize Firebase if needed
      // await Firebase.initializeApp();

      _logger.i('App initialization completed');
    } catch (e) {
      _logger.e('App initialization failed: $e');
      // Don't rethrow to allow app to start even if some initialization fails
    }
  }

  // Future<void> _registerHiveAdapters() async {
  //   // Register your Hive type adapters here
  //   // Hive.registerAdapter(UserAdapter());
  //   // Hive.registerAdapter(TicketAdapter());
  // }
}
