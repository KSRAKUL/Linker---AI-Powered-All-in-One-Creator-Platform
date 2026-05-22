import 'dart:async';
import 'dart:io';
import 'package:rxdart/rxdart.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../firebase_options.dart';
import 'auth_service.dart';
import 'firestore_service.dart';
import 'storage_service.dart';

// Check if Firebase is initialized.
bool get isFirebaseInitialized {
  try {
    final apiKey = DefaultFirebaseOptions.currentPlatform.apiKey;
    if (apiKey.startsWith('YOUR_')) return false;
    Firebase.app();
    return true;
  } catch (_) {
    return false;
  }
}

// ── Mock classes using noSuchMethod to satisfy Firebase types ──

class MockUser implements User {
  @override
  final String uid;
  @override
  final String? email;
  @override
  final String? displayName;
  @override
  final String? photoURL;

  MockUser({
    required this.uid,
    this.email,
    this.displayName,
    this.photoURL,
  });

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockUserCredential implements UserCredential {
  @override
  final User? user;

  MockUserCredential(this.user);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ── In-Memory Database State for Demo Mode ──

class MockDatabase {
  static final Map<String, Map<String, dynamic>> users = {
    'demo-user': {
      'uid': 'demo-user',
      'username': 'creator',
      'displayName': 'Demo Creator',
      'bio': 'A passionate creator building with Linker app ✨',
      'category': 'Creator',
      'theme': 'Indigo Slate',
      'profileViews': 1250,
      'createdAt': DateTime.now().toIso8601String(),
    }
  };

  static final Map<String, Map<String, dynamic>> links = {
    'link1': {
      'linkId': 'link1',
      'userId': 'demo-user',
      'title': 'My Premium Portfolio',
      'url': 'https://linker.app/portfolio',
      'icon': 'link',
      'position': 0,
      'clicks': 340,
      'isActive': true,
      'createdAt': DateTime.now().toIso8601String(),
    },
    'link2': {
      'linkId': 'link2',
      'userId': 'demo-user',
      'title': 'GitHub Repository',
      'url': 'https://github.com',
      'icon': 'code',
      'position': 1,
      'clicks': 185,
      'isActive': true,
      'createdAt': DateTime.now().toIso8601String(),
    },
  };

  static final Map<String, Map<String, dynamic>> products = {};
  static final Map<String, Map<String, dynamic>> portfolios = {
    'demo-user': {
      'userId': 'demo-user',
      'projects': [
        {'name': 'Linker Platform', 'description': 'The ultimate premium creator assistant link-in-bio app.', 'url': 'https://linker.app'}
      ],
      'skills': ['Flutter', 'Riverpod', 'Firebase', 'SaaS Design'],
      'experience': [
        {'title': 'Lead Flutter Architect', 'company': 'Linker Co', 'period': '2024 - Present'}
      ],
      'updatedAt': DateTime.now().toIso8601String(),
    }
  };

  static final List<Map<String, dynamic>> analytics = [];

  static void generateMockAnalytics() {
    if (analytics.isNotEmpty) return;
    final now = DateTime.now();
    for (int i = 0; i < 7; i++) {
      final date = now.subtract(Duration(days: i));
      for (int c = 0; c < (10 + (i * 3)); c++) {
        analytics.add({
          'analyticsId': 'a-$i-$c',
          'userId': 'demo-user',
          'clickedLinkId': 'link1',
          'device': c % 3 == 0 ? 'Mobile' : (c % 3 == 1 ? 'Desktop' : 'Tablet'),
          'country': c % 2 == 0 ? 'US' : 'IN',
          'timestamp': date.toIso8601String(),
        });
      }
    }
  }
}

// ── Mock services that inherit standard services ──

class MockAuthService extends AuthService {
  static final _userSubject = BehaviorSubject<User?>.seeded(MockDatabase.users.containsKey('demo-user')
      ? MockUser(
          uid: 'demo-user',
          email: 'demo@linker.app',
          displayName: 'Demo Creator',
        )
      : null);

  @override
  User? get currentUser => _userSubject.value;

  @override
  Stream<User?> get authStateChanges => _userSubject.stream;

  @override
  Future<UserCredential> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    final user = MockUser(uid: 'user-${DateTime.now().millisecondsSinceEpoch}', email: email);
    _userSubject.add(user);
    return MockUserCredential(user);
  }

  @override
  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final user = MockUser(
      uid: 'demo-user',
      email: email,
      displayName: 'Demo Creator',
    );
    _userSubject.add(user);
    return MockUserCredential(user);
  }

  @override
  Future<UserCredential?> signInWithGoogle() async {
    final user = MockUser(
      uid: 'demo-user',
      email: 'google@linker.app',
      displayName: 'Google User',
    );
    _userSubject.add(user);
    return MockUserCredential(user);
  }

  @override
  Future<void> sendPasswordReset(String email) async {}

  @override
  Future<void> updateDisplayName(String name) async {
    final current = _userSubject.value;
    if (current != null) {
      _userSubject.add(MockUser(
        uid: current.uid,
        email: current.email,
        displayName: name,
        photoURL: current.photoURL,
      ));
    }
  }

  @override
  Future<void> signOut() async {
    _userSubject.add(null);
  }
}

class MockFirestoreService extends FirestoreService {
  final _userControllers = <String, BehaviorSubject<DocumentSnapshot<Map<String, dynamic>>>>{};
  final _linksControllers = <String, BehaviorSubject<QuerySnapshot<Map<String, dynamic>>>>{};
  final _productsControllers = <String, BehaviorSubject<QuerySnapshot<Map<String, dynamic>>>>{};

  // Helper to trigger streams updates
  void _updateUserStream(String uid) {
    if (_userControllers.containsKey(uid)) {
      _userControllers[uid]!.add(_createMockDocumentSnapshot(uid, MockDatabase.users[uid] ?? {}));
    }
  }

  void _updateLinksStream(String userId) {
    if (_linksControllers.containsKey(userId)) {
      final userLinks = MockDatabase.links.values.where((l) => l['userId'] == userId).toList();
      userLinks.sort((a, b) => (a['position'] as int).compareTo(b['position'] as int));
      _linksControllers[userId]!.add(_createMockQuerySnapshot(userLinks));
    }
  }

  void _updateProductsStream(String userId) {
    if (_productsControllers.containsKey(userId)) {
      final userProducts = MockDatabase.products.values.where((p) => p['userId'] == userId).toList();
      _productsControllers[userId]!.add(_createMockQuerySnapshot(userProducts));
    }
  }

  @override
  Future<void> createUser(String uid, Map<String, dynamic> data) async {
    MockDatabase.users[uid] = Map<String, dynamic>.from(data);
    _updateUserStream(uid);
  }

  @override
  Future<Map<String, dynamic>?> getUser(String uid) async {
    return MockDatabase.users[uid];
  }

  @override
  Future<Map<String, dynamic>?> getUserByUsername(String username) async {
    final matches = MockDatabase.users.values.where((u) => u['username'] == username);
    return matches.isNotEmpty ? matches.first : null;
  }

  @override
  Future<bool> isUsernameAvailable(String username) async {
    final matches = MockDatabase.users.values.where((u) => u['username'] == username);
    return matches.isEmpty;
  }

  @override
  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    final existing = MockDatabase.users[uid] ?? {};
    MockDatabase.users[uid] = {...existing, ...data};
    _updateUserStream(uid);
  }

  @override
  Stream<DocumentSnapshot<Map<String, dynamic>>> userStream(String uid) {
    final controller = _userControllers.putIfAbsent(uid, () => BehaviorSubject());
    controller.add(_createMockDocumentSnapshot(uid, MockDatabase.users[uid] ?? {}));
    return controller.stream;
  }

  @override
  Future<void> incrementProfileViews(String uid) async {
    final existing = MockDatabase.users[uid] ?? {};
    final currentViews = existing['profileViews'] as int? ?? 0;
    MockDatabase.users[uid] = {...existing, 'profileViews': currentViews + 1};
    _updateUserStream(uid);
  }

  @override
  Future<void> addLink(Map<String, dynamic> data) async {
    MockDatabase.links[data['linkId'] as String] = Map<String, dynamic>.from(data);
    _updateLinksStream(data['userId'] as String);
  }

  @override
  Future<void> updateLink(String linkId, Map<String, dynamic> data) async {
    final existing = MockDatabase.links[linkId] ?? {};
    MockDatabase.links[linkId] = {...existing, ...data};
    _updateLinksStream(existing['userId'] as String? ?? 'demo-user');
  }

  @override
  Future<void> deleteLink(String linkId) async {
    final existing = MockDatabase.links.remove(linkId);
    if (existing != null) {
      _updateLinksStream(existing['userId'] as String? ?? 'demo-user');
    }
  }

  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> userLinksStream(String userId) {
    final controller = _linksControllers.putIfAbsent(userId, () => BehaviorSubject());
    final userLinks = MockDatabase.links.values.where((l) => l['userId'] == userId).toList();
    userLinks.sort((a, b) => (a['position'] as int).compareTo(b['position'] as int));
    controller.add(_createMockQuerySnapshot(userLinks));
    return controller.stream;
  }

  @override
  Future<List<Map<String, dynamic>>> getUserLinks(String userId) async {
    final userLinks = MockDatabase.links.values.where((l) => l['userId'] == userId).toList();
    userLinks.sort((a, b) => (a['position'] as int).compareTo(b['position'] as int));
    return userLinks;
  }

  @override
  Future<void> reorderLinks(List<Map<String, dynamic>> links) async {
    for (final l in links) {
      final existing = MockDatabase.links[l['linkId'] as String] ?? {};
      MockDatabase.links[l['linkId'] as String] = {...existing, 'position': l['position']};
    }
    if (links.isNotEmpty) {
      final userId = MockDatabase.links[links.first['linkId']]?['userId'] ?? 'demo-user';
      _updateLinksStream(userId);
    }
  }

  @override
  Future<void> incrementLinkClicks(String linkId) async {
    final existing = MockDatabase.links[linkId] ?? {};
    final currentClicks = existing['clicks'] as int? ?? 0;
    MockDatabase.links[linkId] = {...existing, 'clicks': currentClicks + 1};
    _updateLinksStream(existing['userId'] as String? ?? 'demo-user');
  }

  @override
  Future<void> logAnalyticsEvent(Map<String, dynamic> data) async {
    MockDatabase.analytics.add(data);
  }

  @override
  Future<List<Map<String, dynamic>>> getAnalytics(String userId, {int limit = 500}) async {
    MockDatabase.generateMockAnalytics();
    return MockDatabase.analytics.where((a) => a['userId'] == userId).toList();
  }

  @override
  Future<void> savePortfolio(String userId, Map<String, dynamic> data) async {
    MockDatabase.portfolios[userId] = Map<String, dynamic>.from(data);
  }

  @override
  Future<Map<String, dynamic>?> getPortfolio(String userId) async {
    return MockDatabase.portfolios[userId];
  }

  @override
  Future<void> addProduct(Map<String, dynamic> data) async {
    MockDatabase.products[data['productId'] as String] = Map<String, dynamic>.from(data);
    _updateProductsStream(data['userId'] as String);
  }

  @override
  Future<void> updateProduct(String productId, Map<String, dynamic> data) async {
    final existing = MockDatabase.products[productId] ?? {};
    MockDatabase.products[productId] = {...existing, ...data};
    _updateProductsStream(existing['userId'] as String? ?? 'demo-user');
  }

  @override
  Future<void> deleteProduct(String productId) async {
    final existing = MockDatabase.products.remove(productId);
    if (existing != null) {
      _updateProductsStream(existing['userId'] as String? ?? 'demo-user');
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getUserProducts(String userId) async {
    return MockDatabase.products.values.where((p) => p['userId'] == userId).toList();
  }

  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> userProductsStream(String userId) {
    final controller = _productsControllers.putIfAbsent(userId, () => BehaviorSubject());
    final userProducts = MockDatabase.products.values.where((p) => p['userId'] == userId).toList();
    controller.add(_createMockQuerySnapshot(userProducts));
    return controller.stream;
  }

  // ── Stream Creation Helpers ──

  DocumentSnapshot<Map<String, dynamic>> _createMockDocumentSnapshot(String id, Map<String, dynamic> data) {
    return _MockDocumentSnapshot(id, data);
  }

  QuerySnapshot<Map<String, dynamic>> _createMockQuerySnapshot(List<Map<String, dynamic>> docs) {
    return _MockQuerySnapshot(docs.map((d) => _MockQueryDocumentSnapshot(d['linkId'] ?? d['productId'] ?? 'id', d)).toList());
  }
}

class MockStorageService extends StorageService {
  @override
  Future<String> uploadProfileImage(String userId, File file) async {
    return 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&w=300&q=80';
  }

  @override
  Future<String> uploadCoverImage(String userId, File file) async {
    return 'https://images.unsplash.com/photo-1579546929518-9e396f3cc809?auto=format&fit=crop&w=800&q=80';
  }

  @override
  Future<String> uploadProductFile(String productId, File file, String extension) async {
    return 'https://example.com/mock-product-file.$extension';
  }

  @override
  Future<void> deleteFile(String url) async {}
}

// ── Specific Fake classes for Firestore snapshots ──

// ignore: subtype_of_sealed_class
class _MockDocumentSnapshot implements DocumentSnapshot<Map<String, dynamic>> {
  @override
  final String id;
  final Map<String, dynamic> _data;

  _MockDocumentSnapshot(this.id, this._data);

  @override
  Map<String, dynamic>? data() => _data;

  @override
  bool get exists => _data.isNotEmpty;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class _MockQueryDocumentSnapshot implements QueryDocumentSnapshot<Map<String, dynamic>> {
  @override
  final String id;
  final Map<String, dynamic> _data;

  _MockQueryDocumentSnapshot(this.id, this._data);

  @override
  Map<String, dynamic> data() => _data;

  @override
  bool get exists => true;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class _MockQuerySnapshot implements QuerySnapshot<Map<String, dynamic>> {
  @override
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs;

  _MockQuerySnapshot(this.docs);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
