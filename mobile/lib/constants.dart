import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

// API Configuration based on platform
const String host = 'http://localhost:3000';

// Alternative configurations:
// For Android Emulator: 'http://10.0.2.2:3000'
// For iOS Simulator: 'http://localhost:3000'
// For Physical Device: 'http://YOUR_IP_ADDRESS:3000'

// API Endpoints
class ApiEndpoints {
  static const String login = '$host/api/users/login';
  static const String register = '$host/api/users/register';
  static const String profile = '$host/api/users/profile';
  static const String changePassword = '$host/api/users/change-password';
  static const String articles = '$host/api/articles';
}

// SharedPreferences Keys
class StorageKeys {
  static const String token = 'token';
  static const String userID = 'userID';
  static const String firstName = 'firstName';
  static const String lastName = 'lastName';
  static const String type = 'type';
  static const String profileImage = 'profileImage';
}

// User Types
class UserTypes {
  static const String admin = 'admin';
  static const String user = 'user';
}
