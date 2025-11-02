import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';
import '../models/user.dart';

class UserService {
  Map<String, dynamic> data = {};

  Future<Map<String, dynamic>> loginUser(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$host/api/users/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        data = jsonDecode(response.body);
        return data;
      } else {
        // Parse error message from backend
        final errorData = jsonDecode(response.body);
        throw Exception(
          errorData['error'] ??
              'Login failed with status ${response.statusCode}',
        );
      }
    } catch (e) {
      print('Login error: $e');
      if (e.toString().contains('Exception:')) {
        rethrow;
      }
      throw Exception('Network error: Unable to connect to server');
    }
  }

  Future<Map<String, dynamic>> registerUser({
    required String firstName,
    required String lastName,
    required String email,
    required String username,
    required String password,
    required String age,
    required String gender,
    required String contactNumber,
    required String address,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$host/api/users/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'firstName': firstName,
          'lastName': lastName,
          'email': email,
          'username': username,
          'password': password,
          'age': age,
          'gender': gender,
          'contactNumber': contactNumber,
          'address': address,
        }),
      );

      if (response.statusCode == 201) {
        data = jsonDecode(response.body);
        return data;
      } else {
        // Parse error message from backend
        final errorData = jsonDecode(response.body);
        throw Exception(
          errorData['error'] ??
              'Registration failed with status ${response.statusCode}',
        );
      }
    } catch (e) {
      print('Registration error: $e');
      if (e.toString().contains('Exception:')) {
        rethrow;
      }
      throw Exception('Network error: Unable to connect to server');
    }
  }

  /// **Save User Data to SharedPreferences**
  Future<void> saveUserData(Map<String, dynamic> userData) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', userData['token'] ?? '');
    await prefs.setString(
      'userID',
      userData['userID'] ?? userData['user']?['_id'] ?? '',
    );
    await prefs.setString(
      'type',
      userData['type'] ?? userData['user']?['type'] ?? 'user',
    );
  }

  /// **Retrieve User Data from SharedPreferences**
  Future<Map<String, dynamic>> getUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return {
      'firstName': prefs.getString('firstName') ?? '',
      'token': prefs.getString('token') ?? '',
      'type': prefs.getString('type') ?? '',
      'userID': prefs.getString('userID') ?? '',
    };
  }

  /// **Check if User is Logged In**
  Future<bool> isLoggedIn() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return token != null && token.isNotEmpty;
  }

  /// **Logout and Clear User Data**
  Future<void> logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  Future<User> getUserProfile() async {
    final userData = await getUserData();
    final token = userData['token'];

    if (token == null || token.isEmpty) {
      throw Exception('No authentication token found');
    }

    try {
      final response = await http.get(
        Uri.parse('$host/api/users/profile'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return User.fromJson(data);
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['error'] ?? 'Failed to get user profile');
      }
    } catch (e) {
      print('Get profile error: $e');
      if (e.toString().contains('Exception:')) {
        rethrow;
      }
      throw Exception('Network error: Unable to connect to server');
    }
  }

  Future<User> updateUserProfile(Map<String, dynamic> userData) async {
    final authData = await getUserData();
    final token = authData['token'];

    if (token == null || token.isEmpty) {
      throw Exception('No authentication token found');
    }

    try {
      final response = await http.put(
        Uri.parse('$host/api/users/profile'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(userData),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return User.fromJson(data);
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['error'] ?? 'Failed to update user profile');
      }
    } catch (e) {
      if (e.toString().contains('Exception:')) {
        rethrow;
      }
      throw Exception('Network error: Unable to connect to server');
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final userData = await getUserData();
    final token = userData['token'];

    if (token == null || token.isEmpty) {
      throw Exception('No authentication token found');
    }

    try {
      final response = await http.put(
        Uri.parse('$host/api/users/change-password'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'currentPassword': currentPassword,
          'newPassword': newPassword,
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Helper method to get auth headers
  Future<Map<String, String>> getAuthHeaders() async {
    final userData = await getUserData();
    final token = userData['token'];

    return {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  // Check if user has admin privileges
  Future<bool> isAdmin() async {
    final userData = await getUserData();
    return userData['type']?.toLowerCase() == 'admin';
  }

  // Save additional user info
  Future<void> saveAdditionalUserData({
    String? firstName,
    String? lastName,
    String? userID,
    String? profileImage,
  }) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    if (firstName != null) await prefs.setString('firstName', firstName);
    if (lastName != null) await prefs.setString('lastName', lastName);
    if (userID != null) await prefs.setString('userID', userID);
    if (profileImage != null)
      await prefs.setString('profileImage', profileImage);
  }

  // Get stored user ID
  Future<String?> getUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('userID');
  }

  // Get stored token
  Future<String?> getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }
}
