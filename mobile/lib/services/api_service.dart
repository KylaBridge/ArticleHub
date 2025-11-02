import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/article.dart';
import '../models/user.dart';
import '../constants.dart';

class ApiService {
  // Get auth token from SharedPreferences
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // Get headers with auth token
  Future<Map<String, String>> _getHeaders() async {
    final token = await _getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // Handle API errors
  void _handleError(http.Response response) {
    if (response.statusCode >= 400) {
      final errorData = json.decode(response.body);
      throw Exception(errorData['error'] ?? 'Unknown error occurred');
    }
  }

  // Article Methods
  Future<Map<String, dynamic>> getArticles({
    int page = 1,
    int limit = 10,
    String? category,
    String? search,
  }) async {
    final queryParams = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
      if (category != null) 'category': category,
      if (search != null && search.isNotEmpty) 'search': search,
    };

    final uri = Uri.parse(
      '$host/api/articles',
    ).replace(queryParameters: queryParams);
    final response = await http.get(uri);

    _handleError(response);
    final data = json.decode(response.body);

    return {
      'articles': (data['articles'] as List)
          .map((json) => Article.fromJson(json))
          .toList(),
      'totalPages': data['totalPages'] ?? 1,
      'currentPage': data['currentPage'] ?? 1,
      'total': data['total'] ?? 0,
    };
  }

  Future<Article> createArticle({
    required String title,
    required String content,
    required String category,
    List<String> tags = const [],
    String? imageUrl,
    bool isPublished = false,
  }) async {
    final response = await http.post(
      Uri.parse('$host/api/articles'),
      headers: await _getHeaders(),
      body: json.encode({
        'title': title,
        'content': content,
        'category': category,
        'tags': tags,
        'imageUrl': imageUrl,
        'isPublished': isPublished,
      }),
    );

    _handleError(response);
    final data = json.decode(response.body);
    return Article.fromJson(data);
  }

  Future<Article> updateArticle({
    required String id,
    required String title,
    required String content,
    required String category,
    List<String> tags = const [],
    String? imageUrl,
    bool? isPublished,
  }) async {
    final response = await http.put(
      Uri.parse('$host/api/articles/$id'),
      headers: await _getHeaders(),
      body: json.encode({
        'title': title,
        'content': content,
        'category': category,
        'tags': tags,
        'imageUrl': imageUrl,
        if (isPublished != null) 'isPublished': isPublished,
      }),
    );

    _handleError(response);
    final data = json.decode(response.body);
    return Article.fromJson(data);
  }

  Future<void> deleteArticle(String id) async {
    final response = await http.delete(
      Uri.parse('$host/api/articles/$id'),
      headers: await _getHeaders(),
    );

    _handleError(response);
  }

  Future<Map<String, dynamic>> toggleLike(String articleId) async {
    final response = await http.post(
      Uri.parse('$host/api/articles/$articleId/like'),
      headers: await _getHeaders(),
    );

    _handleError(response);
    return json.decode(response.body);
  }
}
