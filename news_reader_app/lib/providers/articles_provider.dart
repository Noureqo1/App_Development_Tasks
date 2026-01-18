import 'package:flutter/foundation.dart';
import '../models/news_article.dart';
import '../services/firestore_service.dart';

/// Articles Provider
/// Manages news articles state with Firestore integration
class ArticlesProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<NewsArticle> _articles = [];
  List<NewsArticle> _favoriteArticles = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _selectedCategory = 'All';

  /// All articles
  List<NewsArticle> get articles => _articles;

  /// Favorite articles
  List<NewsArticle> get favoriteArticles => _favoriteArticles;

  /// Loading state
  bool get isLoading => _isLoading;

  /// Error message from last operation
  String? get errorMessage => _errorMessage;

  /// Currently selected category
  String get selectedCategory => _selectedCategory;

  /// Available categories
  List<String> get categories => [
        'All',
        'Technology',
        'Business',
        'Sports',
        'Entertainment',
        'Health',
        'Science',
      ];

  // ==================== CRUD Operations ====================

  /// Create: Add a new article
  Future<bool> addArticle(NewsArticle article) async {
    _setLoading(true);
    _clearError();

    try {
      await _firestoreService.addArticle(article);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Failed to add article: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  /// Read: Fetch all articles
  Future<void> fetchArticles() async {
    _setLoading(true);
    _clearError();

    try {
      _articles = await _firestoreService.getAllArticles();
      _setLoading(false);
    } catch (e) {
      _setError('Failed to fetch articles: ${e.toString()}');
      _setLoading(false);
    }
  }

  /// Read: Fetch articles by category
  Future<void> fetchArticlesByCategory(String category) async {
    _selectedCategory = category;
    _setLoading(true);
    _clearError();

    try {
      if (category == 'All') {
        _articles = await _firestoreService.getAllArticles();
      } else {
        _articles = await _firestoreService.getArticlesByCategory(category);
      }
      _setLoading(false);
    } catch (e) {
      _setError('Failed to fetch articles: ${e.toString()}');
      _setLoading(false);
    }
  }

  /// Read: Fetch favorite articles for a user
  Future<void> fetchFavorites(String userId) async {
    _setLoading(true);
    _clearError();

    try {
      _favoriteArticles = await _firestoreService.getFavoriteArticles(userId);
      _setLoading(false);
    } catch (e) {
      _setError('Failed to fetch favorites: ${e.toString()}');
      _setLoading(false);
    }
  }

  /// Update: Update an article
  Future<bool> updateArticle(String articleId, NewsArticle article) async {
    _setLoading(true);
    _clearError();

    try {
      await _firestoreService.updateArticle(articleId, article);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Failed to update article: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  /// Update: Toggle favorite status
  Future<bool> toggleFavorite(String articleId, bool isFavorite) async {
    try {
      await _firestoreService.toggleFavorite(articleId, isFavorite);

      // Update local state
      final index = _articles.indexWhere((a) => a.id == articleId);
      if (index != -1) {
        _articles[index].isFavorite = isFavorite;
        notifyListeners();
      }

      return true;
    } catch (e) {
      _setError('Failed to update favorite: ${e.toString()}');
      return false;
    }
  }

  /// Delete: Remove an article
  Future<bool> deleteArticle(String articleId) async {
    _setLoading(true);
    _clearError();

    try {
      await _firestoreService.deleteArticle(articleId);

      // Remove from local state
      _articles.removeWhere((a) => a.id == articleId);
      _favoriteArticles.removeWhere((a) => a.id == articleId);

      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Failed to delete article: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  // ==================== Stream Operations ====================

  /// Get stream of all articles for real-time updates
  Stream<List<NewsArticle>> get articlesStream =>
      _firestoreService.streamArticles();

  /// Get stream of articles by category
  Stream<List<NewsArticle>> streamByCategory(String category) {
    if (category == 'All') {
      return _firestoreService.streamArticles();
    }
    return _firestoreService.streamArticlesByCategory(category);
  }

  /// Get stream of user's favorites
  Stream<List<NewsArticle>> streamFavorites(String userId) =>
      _firestoreService.streamUserFavorites(userId);

  // ==================== Batch Operations ====================

  /// Add multiple articles
  Future<bool> addArticlesBatch(List<NewsArticle> articles) async {
    _setLoading(true);
    _clearError();

    try {
      await _firestoreService.addArticlesBatch(articles);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Failed to add articles: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  /// Delete multiple articles
  Future<bool> deleteArticlesBatch(List<String> articleIds) async {
    _setLoading(true);
    _clearError();

    try {
      await _firestoreService.deleteArticlesBatch(articleIds);

      // Remove from local state
      _articles.removeWhere((a) => articleIds.contains(a.id));
      _favoriteArticles.removeWhere((a) => articleIds.contains(a.id));

      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Failed to delete articles: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  // ==================== Helper Methods ====================

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  void clearError() {
    _clearError();
    notifyListeners();
  }
}
