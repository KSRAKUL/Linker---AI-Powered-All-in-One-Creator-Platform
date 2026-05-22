import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/product_provider.dart';

class ProductUploadView extends ConsumerStatefulWidget {
  const ProductUploadView({super.key});
  @override
  ConsumerState<ProductUploadView> createState() => _ProductUploadViewState();
}

class _ProductUploadViewState extends ConsumerState<ProductUploadView> {
  void _showAddProduct() {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Add Product', style: AppTextStyles.h4),
              const SizedBox(height: 16),
              CustomTextField(controller: titleCtrl, label: 'Product Name', validator: Validators.required),
              const SizedBox(height: 12),
              CustomTextField(controller: descCtrl, label: 'Description', maxLines: 2),
              const SizedBox(height: 12),
              CustomTextField(
                controller: priceCtrl, label: 'Price (\$)', hint: '0.00',
                keyboardType: TextInputType.number, validator: Validators.price,
              ),
              const SizedBox(height: 20),
              GradientButton(
                text: 'Add Product',
                onPressed: () {
                  if (!formKey.currentState!.validate()) return;
                  final uid = ref.read(authStateProvider).valueOrNull?.uid;
                  if (uid == null) return;
                  ref.read(productProvider.notifier).addProduct(
                    userId: uid,
                    title: titleCtrl.text.trim(),
                    description: descCtrl.text.trim(),
                    price: double.tryParse(priceCtrl.text.trim()) ?? 0,
                  );
                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(userProductsProvider);

    ref.listen(productProvider, (_, state) {
      if (state.isSuccess) {
        Helpers.showSnackBar(context, 'Product saved!');
        ref.read(productProvider.notifier).clearState();
      }
      if (state.error != null) Helpers.showSnackBar(context, state.error!, isError: true);
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Products')),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddProduct,
        child: const Icon(Icons.add),
      ),
      body: productsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (products) {
          if (products.isEmpty) {
            return EmptyStateWidget(
              icon: '🛍️',
              title: 'No products yet',
              subtitle: 'Start selling digital products',
              actionText: 'Add Product',
              onAction: _showAddProduct,
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: products.length,
            itemBuilder: (context, i) {
              final p = products[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.inventory_2_outlined, color: AppColors.accent),
                  ),
                  title: Text(p.title, style: AppTextStyles.labelLarge),
                  subtitle: Text('\$${p.price.toStringAsFixed(2)} • ${p.downloadCount} downloads',
                      style: AppTextStyles.bodySmall),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.error),
                    onPressed: () => ref.read(productProvider.notifier).deleteProduct(p.productId),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
