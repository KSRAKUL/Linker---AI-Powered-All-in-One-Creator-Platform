import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/services/firestore_service.dart';
import '../../../models/link_model.dart';
import '../../auth/providers/auth_provider.dart';

const _uuid = Uuid();

/// Stream of user's links, ordered by position.
final userLinksProvider = StreamProvider<List<LinkModel>>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value([]);
      return ref.watch(firestoreServiceProvider).userLinksStream(user.uid).map(
        (snapshot) => snapshot.docs.map((d) => LinkModel.fromMap(d.data())).toList(),
      );
    },
    loading: () => Stream.value([]),
    error: (_, __) => Stream.value([]),
  );
});

/// Links notifier for CRUD and reorder operations.
final linksProvider = StateNotifierProvider<LinksNotifier, LinksState>((ref) {
  return LinksNotifier(ref);
});

class LinksState {
  final bool isLoading;
  final String? error;
  final bool isSuccess;

  const LinksState({this.isLoading = false, this.error, this.isSuccess = false});
}

class LinksNotifier extends StateNotifier<LinksState> {
  final Ref _ref;

  LinksNotifier(this._ref) : super(const LinksState());

  FirestoreService get _db => _ref.read(firestoreServiceProvider);

  /// Add a new link.
  Future<void> addLink({
    required String userId,
    required String title,
    required String url,
    required String icon,
    required int position,
  }) async {
    state = const LinksState(isLoading: true);
    try {
      final link = LinkModel(
        linkId: _uuid.v4(),
        userId: userId,
        title: title,
        url: url,
        icon: icon,
        position: position,
        createdAt: DateTime.now(),
      );
      await _db.addLink(link.toMap());
      state = const LinksState(isSuccess: true);
    } catch (e) {
      state = LinksState(error: e.toString());
    }
  }

  /// Update an existing link.
  Future<void> updateLink(String linkId, Map<String, dynamic> data) async {
    state = const LinksState(isLoading: true);
    try {
      await _db.updateLink(linkId, data);
      state = const LinksState(isSuccess: true);
    } catch (e) {
      state = LinksState(error: e.toString());
    }
  }

  /// Delete a link.
  Future<void> deleteLink(String linkId) async {
    state = const LinksState(isLoading: true);
    try {
      await _db.deleteLink(linkId);
      state = const LinksState(isSuccess: true);
    } catch (e) {
      state = LinksState(error: e.toString());
    }
  }

  /// Toggle link active status.
  Future<void> toggleLink(String linkId, bool isActive) async {
    try {
      await _db.updateLink(linkId, {'isActive': isActive});
    } catch (e) {
      state = LinksState(error: e.toString());
    }
  }

  /// Reorder links after drag-and-drop.
  Future<void> reorderLinks(List<LinkModel> links) async {
    try {
      final updates = links.asMap().entries.map((e) => {
        'linkId': e.value.linkId,
        'position': e.key,
      }).toList();
      await _db.reorderLinks(updates);
    } catch (e) {
      state = LinksState(error: e.toString());
    }
  }

  void clearState() {
    state = const LinksState();
  }
}
