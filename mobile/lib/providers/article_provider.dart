import 'package:flutter/foundation.dart';
import '../models/article.dart';
import '../services/api_service.dart';

class ArticleProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Article> _articles = [];
  bool _isLoading = false;
  String? _error;
  int _currentPage = 1;
  int _totalPages = 1;
  bool _hasMoreData = true;

  List<Article> get articles => _articles;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get currentPage => _currentPage;
  bool get hasMoreData => _hasMoreData;

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  Future<void> loadArticles({
    bool refresh = false,
    String? search,
    String? category,
  }) async {
    if (refresh) {
      _currentPage = 1;
      _articles.clear();
      _hasMoreData = true;
    }

    if (_isLoading || !_hasMoreData) return;

    _setLoading(true);
    _setError(null);

    try {
      final result = await _apiService.getArticles(
        page: _currentPage,
        search: search,
        category: category,
      );

      final newArticles = result['articles'] as List<Article>;
      _totalPages = result['totalPages'];

      if (refresh) {
        _articles = newArticles;
      } else {
        _articles.addAll(newArticles);
      }

      _currentPage++;
      _hasMoreData = _currentPage <= _totalPages;

      notifyListeners();
    } catch (e) {
      _setError(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      _setLoading(false);
    }
  }

  Future<Article?> createArticle({
    required String title,
    required String content,
    required String category,
    List<String> tags = const [],
    String? imageUrl,
    bool isPublished = false,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      final article = await _apiService.createArticle(
        title: title,
        content: content,
        category: category,
        tags: tags,
        imageUrl: imageUrl,
        isPublished: isPublished,
      );

      _articles.insert(0, article);
      notifyListeners();
      return article;
    } catch (e) {
      _setError(e.toString().replaceFirst('Exception: ', ''));
      return null;
    } finally {
      _setLoading(false);
    }
  }

  Future<Article?> updateArticle({
    required String id,
    required String title,
    required String content,
    required String category,
    List<String> tags = const [],
    String? imageUrl,
    bool? isPublished,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      final updatedArticle = await _apiService.updateArticle(
        id: id,
        title: title,
        content: content,
        category: category,
        tags: tags,
        imageUrl: imageUrl,
        isPublished: isPublished,
      );

      final index = _articles.indexWhere((article) => article.id == id);
      if (index != -1) {
        _articles[index] = updatedArticle;
        notifyListeners();
      }

      return updatedArticle;
    } catch (e) {
      _setError(e.toString().replaceFirst('Exception: ', ''));
      return null;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> deleteArticle(String id) async {
    _setLoading(true);
    _setError(null);

    try {
      await _apiService.deleteArticle(id);
      _articles.removeWhere((article) => article.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString().replaceFirst('Exception: ', ''));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> toggleLike(String articleId) async {
    try {
      final result = await _apiService.toggleLike(articleId);
      final index = _articles.indexWhere((article) => article.id == articleId);
      if (index != -1) {
        final article = _articles[index];
        _articles[index] = Article(
          id: article.id,
          title: article.title,
          content: article.content,
          author: article.author,
          authorId: article.authorId,
          category: article.category,
          tags: article.tags,
          imageUrl: article.imageUrl,
          isPublished: article.isPublished,
          likes: result['likes'],
          views: article.views,
          createdAt: article.createdAt,
          updatedAt: article.updatedAt,
        );
        notifyListeners();
      }
    } catch (e) {
      _setError(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  void clearError() {
    _setError(null);
  }
}
