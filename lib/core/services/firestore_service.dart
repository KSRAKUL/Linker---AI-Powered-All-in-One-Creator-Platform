import 'package:cloud_firestore/cloud_firestore.dart';
import '../constants/firebase_constants.dart';

/// Generic Firestore CRUD service.
class FirestoreService {
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  // ── Users ──

  Future<void> createUser(String uid, Map<String, dynamic> data) async {
    await _db.collection(FirebaseConstants.usersCollection).doc(uid).set(data);
  }

  Future<Map<String, dynamic>?> getUser(String uid) async {
    final doc = await _db.collection(FirebaseConstants.usersCollection).doc(uid).get();
    return doc.data();
  }

  Future<Map<String, dynamic>?> getUserByUsername(String username) async {
    final query = await _db
        .collection(FirebaseConstants.usersCollection)
        .where('username', isEqualTo: username)
        .limit(1)
        .get();
    if (query.docs.isEmpty) return null;
    return query.docs.first.data();
  }

  Future<bool> isUsernameAvailable(String username) async {
    final query = await _db
        .collection(FirebaseConstants.usersCollection)
        .where('username', isEqualTo: username)
        .limit(1)
        .get();
    return query.docs.isEmpty;
  }

  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    await _db.collection(FirebaseConstants.usersCollection).doc(uid).update(data);
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> userStream(String uid) {
    return _db.collection(FirebaseConstants.usersCollection).doc(uid).snapshots();
  }

  Future<void> incrementProfileViews(String uid) async {
    await _db.collection(FirebaseConstants.usersCollection).doc(uid).update({
      'profileViews': FieldValue.increment(1),
    });
  }

  // ── Links ──

  Future<void> addLink(Map<String, dynamic> data) async {
    await _db
        .collection(FirebaseConstants.linksCollection)
        .doc(data['linkId'] as String)
        .set(data);
  }

  Future<void> updateLink(String linkId, Map<String, dynamic> data) async {
    await _db.collection(FirebaseConstants.linksCollection).doc(linkId).update(data);
  }

  Future<void> deleteLink(String linkId) async {
    await _db.collection(FirebaseConstants.linksCollection).doc(linkId).delete();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> userLinksStream(String userId) {
    return _db
        .collection(FirebaseConstants.linksCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('position')
        .snapshots();
  }

  Future<List<Map<String, dynamic>>> getUserLinks(String userId) async {
    final query = await _db
        .collection(FirebaseConstants.linksCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('position')
        .get();
    return query.docs.map((d) => d.data()).toList();
  }

  Future<void> reorderLinks(List<Map<String, dynamic>> links) async {
    final batch = _db.batch();
    for (final link in links) {
      batch.update(
        _db.collection(FirebaseConstants.linksCollection).doc(link['linkId'] as String),
        {'position': link['position']},
      );
    }
    await batch.commit();
  }

  Future<void> incrementLinkClicks(String linkId) async {
    await _db.collection(FirebaseConstants.linksCollection).doc(linkId).update({
      'clicks': FieldValue.increment(1),
    });
  }

  // ── Analytics ──

  Future<void> logAnalyticsEvent(Map<String, dynamic> data) async {
    await _db
        .collection(FirebaseConstants.analyticsCollection)
        .doc(data['analyticsId'] as String)
        .set(data);
  }

  Future<List<Map<String, dynamic>>> getAnalytics(String userId, {int limit = 500}) async {
    final query = await _db
        .collection(FirebaseConstants.analyticsCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .get();
    return query.docs.map((d) => d.data()).toList();
  }

  // ── Portfolio ──

  Future<void> savePortfolio(String userId, Map<String, dynamic> data) async {
    await _db.collection(FirebaseConstants.portfolioCollection).doc(userId).set(data);
  }

  Future<Map<String, dynamic>?> getPortfolio(String userId) async {
    final doc = await _db.collection(FirebaseConstants.portfolioCollection).doc(userId).get();
    return doc.data();
  }

  // ── Products ──

  Future<void> addProduct(Map<String, dynamic> data) async {
    await _db
        .collection(FirebaseConstants.productsCollection)
        .doc(data['productId'] as String)
        .set(data);
  }

  Future<void> updateProduct(String productId, Map<String, dynamic> data) async {
    await _db.collection(FirebaseConstants.productsCollection).doc(productId).update(data);
  }

  Future<void> deleteProduct(String productId) async {
    await _db.collection(FirebaseConstants.productsCollection).doc(productId).delete();
  }

  Future<List<Map<String, dynamic>>> getUserProducts(String userId) async {
    final query = await _db
        .collection(FirebaseConstants.productsCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .get();
    return query.docs.map((d) => d.data()).toList();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> userProductsStream(String userId) {
    return _db
        .collection(FirebaseConstants.productsCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }
}
