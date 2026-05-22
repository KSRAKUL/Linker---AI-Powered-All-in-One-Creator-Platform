import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../models/product_model.dart';
import '../../auth/providers/auth_provider.dart';

const _uuid = Uuid();

/// Stream of user's products.
final userProductsProvider = StreamProvider<List<ProductModel>>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value([]);
      return ref.watch(firestoreServiceProvider).userProductsStream(user.uid).map(
        (snapshot) => snapshot.docs.map((d) => ProductModel.fromMap(d.data())).toList(),
      );
    },
    loading: () => Stream.value([]),
    error: (_, __) => Stream.value([]),
  );
});

/// Product notifier for CRUD.
final productProvider = StateNotifierProvider<ProductNotifier, ProductState>((ref) {
  return ProductNotifier(ref);
});

class ProductState {
  final bool isLoading;
  final bool isSuccess;
  final String? error;

  const ProductState({this.isLoading = false, this.isSuccess = false, this.error});
}

class ProductNotifier extends StateNotifier<ProductState> {
  final Ref _ref;

  ProductNotifier(this._ref) : super(const ProductState());

  Future<void> addProduct({
    required String userId,
    required String title,
    required String description,
    required double price,
    String fileUrl = '',
    String previewUrl = '',
  }) async {
    state = const ProductState(isLoading: true);
    try {
      final product = ProductModel(
        productId: _uuid.v4(),
        userId: userId,
        title: title,
        description: description,
        price: price,
        fileUrl: fileUrl,
        previewUrl: previewUrl,
        createdAt: DateTime.now(),
      );
      await _ref.read(firestoreServiceProvider).addProduct(product.toMap());
      state = const ProductState(isSuccess: true);
    } catch (e) {
      state = ProductState(error: e.toString());
    }
  }

  Future<void> deleteProduct(String productId) async {
    state = const ProductState(isLoading: true);
    try {
      await _ref.read(firestoreServiceProvider).deleteProduct(productId);
      state = const ProductState(isSuccess: true);
    } catch (e) {
      state = ProductState(error: e.toString());
    }
  }

  void clearState() {
    state = const ProductState();
  }
}
