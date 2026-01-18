import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/news_article.dart';

/// Cloud Firestore Service
/// Handles CRUD operations for news articles
class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Collection reference for news articles
  CollectionReference<Map<String, dynamic>> get _articlesCollection =>
      _firestore.collection('articles');

  /// Collection reference for user-specific articles
  CollectionReference<Map<String, dynamic>> _userArticlesCollection(
      String userId) {
    return _firestore.collection('users').doc(userId).collection('articles');
  }

  // ==================== CREATE Operations ====================

  /// Add a new article to Firestore
  Future<String> addArticle(NewsArticle article) async {
    final docRef = await _articlesCollection.add(article.toJson());
    return docRef.id;
  }

  /// Add a new article for a specific user
  Future<String> addUserArticle(String userId, NewsArticle article) async {
    final docRef = await _userArticlesCollection(userId).add(article.toJson());
    return docRef.id;
  }

  /// Add article with custom ID
  Future<void> setArticle(String articleId, NewsArticle article) async {
    await _articlesCollection.doc(articleId).set(article.toJson());
  }

  // ==================== READ Operations ====================

  /// Get a single article by ID
  Future<NewsArticle?> getArticle(String articleId) async {
    final doc = await _articlesCollection.doc(articleId).get();
    if (doc.exists && doc.data() != null) {
      final data = doc.data()!;
      data['id'] = doc.id;
      return NewsArticle.fromJson(data);
    }
    return null;
  }

  /// Get all articles (one-time fetch)
  Future<List<NewsArticle>> getAllArticles() async {
    final snapshot =
        await _articlesCollection.orderBy('publishedAt', descending: true).get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return NewsArticle.fromJson(data);
    }).toList();
  }

  /// Get articles by category
  Future<List<NewsArticle>> getArticlesByCategory(String category) async {
    final snapshot = await _articlesCollection
        .where('category', isEqualTo: category)
        .orderBy('publishedAt', descending: true)
        .get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return NewsArticle.fromJson(data);
    }).toList();
  }

  /// Get user's favorite articles
  Future<List<NewsArticle>> getFavoriteArticles(String userId) async {
    final snapshot = await _userArticlesCollection(userId)
        .where('isFavorite', isEqualTo: true)
        .get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return NewsArticle.fromJson(data);
    }).toList();
  }

  // ==================== UPDATE Operations ====================

  /// Update an article
  Future<void> updateArticle(String articleId, NewsArticle article) async {
    await _articlesCollection.doc(articleId).update(article.toJson());
  }

  /// Update specific fields of an article
  Future<void> updateArticleFields(
      String articleId, Map<String, dynamic> fields) async {
    await _articlesCollection.doc(articleId).update(fields);
  }

  /// Toggle favorite status
  Future<void> toggleFavorite(String articleId, bool isFavorite) async {
    await _articlesCollection.doc(articleId).update({
      'isFavorite': isFavorite,
    });
  }

  /// Toggle favorite for user article
  Future<void> toggleUserFavorite(
      String userId, String articleId, bool isFavorite) async {
    await _userArticlesCollection(userId).doc(articleId).update({
      'isFavorite': isFavorite,
    });
  }

  // ==================== DELETE Operations ====================

  /// Delete an article
  Future<void> deleteArticle(String articleId) async {
    await _articlesCollection.doc(articleId).delete();
  }

  /// Delete a user's article
  Future<void> deleteUserArticle(String userId, String articleId) async {
    await _userArticlesCollection(userId).doc(articleId).delete();
  }

  /// Delete all articles in a category
  Future<void> deleteArticlesByCategory(String category) async {
    final snapshot =
        await _articlesCollection.where('category', isEqualTo: category).get();
    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  // ==================== STREAM Operations (Real-time) ====================

  /// Stream of all articles (real-time updates)
  Stream<List<NewsArticle>> streamArticles() {
    return _articlesCollection
        .orderBy('publishedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return NewsArticle.fromJson(data);
      }).toList();
    });
  }

  /// Stream of articles by category
  Stream<List<NewsArticle>> streamArticlesByCategory(String category) {
    return _articlesCollection
        .where('category', isEqualTo: category)
        .orderBy('publishedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return NewsArticle.fromJson(data);
      }).toList();
    });
  }

  /// Stream of user's articles
  Stream<List<NewsArticle>> streamUserArticles(String userId) {
    return _userArticlesCollection(userId)
        .orderBy('publishedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return NewsArticle.fromJson(data);
      }).toList();
    });
  }

  /// Stream of user's favorite articles
  Stream<List<NewsArticle>> streamUserFavorites(String userId) {
    return _userArticlesCollection(userId)
        .where('isFavorite', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return NewsArticle.fromJson(data);
      }).toList();
    });
  }

  // ==================== BATCH Operations ====================

  /// Add multiple articles at once
  Future<void> addArticlesBatch(List<NewsArticle> articles) async {
    final batch = _firestore.batch();
    for (final article in articles) {
      final docRef = _articlesCollection.doc();
      batch.set(docRef, article.toJson());
    }
    await batch.commit();
  }

  /// Delete multiple articles at once
  Future<void> deleteArticlesBatch(List<String> articleIds) async {
    final batch = _firestore.batch();
    for (final id in articleIds) {
      batch.delete(_articlesCollection.doc(id));
    }
    await batch.commit();
  }
}
