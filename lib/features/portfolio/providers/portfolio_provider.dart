import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/portfolio_model.dart';
import '../../auth/providers/auth_provider.dart';

/// Current user's portfolio.
final portfolioProvider = FutureProvider<PortfolioModel>((ref) async {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) async {
      if (user == null) return PortfolioModel.empty('');
      final db = ref.watch(firestoreServiceProvider);
      final data = await db.getPortfolio(user.uid);
      if (data == null) return PortfolioModel.empty(user.uid);
      return PortfolioModel.fromMap(data);
    },
    loading: () => PortfolioModel.empty(''),
    error: (_, __) => PortfolioModel.empty(''),
  );
});

/// Portfolio notifier for updates.
final portfolioNotifierProvider = StateNotifierProvider<PortfolioNotifier, PortfolioState>((ref) {
  return PortfolioNotifier(ref);
});

class PortfolioState {
  final bool isLoading;
  final bool isSuccess;
  final String? error;

  const PortfolioState({this.isLoading = false, this.isSuccess = false, this.error});
}

class PortfolioNotifier extends StateNotifier<PortfolioState> {
  final Ref _ref;

  PortfolioNotifier(this._ref) : super(const PortfolioState());

  Future<void> savePortfolio(PortfolioModel portfolio) async {
    state = const PortfolioState(isLoading: true);
    try {
      await _ref.read(firestoreServiceProvider).savePortfolio(
        portfolio.userId,
        portfolio.toMap(),
      );
      state = const PortfolioState(isSuccess: true);
    } catch (e) {
      state = PortfolioState(error: e.toString());
    }
  }
}
