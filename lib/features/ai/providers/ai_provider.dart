import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/ai_service.dart';

final aiServiceProvider = Provider<AIService>((ref) => AIService());

/// AI bio generation.
final aiBioProvider = FutureProvider.family<Map<String, String>, String>((ref, input) async {
  final ai = ref.read(aiServiceProvider);
  return ai.generateBio(input);
});

/// AI theme suggestions.
final aiThemeProvider = FutureProvider.family<List<Map<String, dynamic>>, String>((ref, category) async {
  final ai = ref.read(aiServiceProvider);
  return ai.suggestThemes(category);
});

/// AI profile review state.
final aiReviewProvider = StateNotifierProvider<AIReviewNotifier, AIReviewState>((ref) {
  return AIReviewNotifier(ref);
});

class AIReviewState {
  final bool isLoading;
  final List<Map<String, String>> suggestions;
  final String? error;

  const AIReviewState({this.isLoading = false, this.suggestions = const [], this.error});
}

class AIReviewNotifier extends StateNotifier<AIReviewState> {
  final Ref _ref;

  AIReviewNotifier(this._ref) : super(const AIReviewState());

  Future<void> reviewProfile({
    required String bio,
    required int linkCount,
    required bool hasPhoto,
    required bool hasCover,
    required String category,
  }) async {
    state = const AIReviewState(isLoading: true);
    try {
      final ai = _ref.read(aiServiceProvider);
      final suggestions = await ai.reviewProfile(
        bio: bio,
        linkCount: linkCount,
        hasPhoto: hasPhoto,
        hasCover: hasCover,
        category: category,
      );
      state = AIReviewState(suggestions: suggestions);
    } catch (e) {
      state = AIReviewState(error: e.toString());
    }
  }
}
