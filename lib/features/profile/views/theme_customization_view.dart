import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/helpers.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/profile_provider.dart';

class ThemeCustomizationView extends ConsumerWidget {
  const ThemeCustomizationView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Theme')),
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (profile) {
          if (profile == null) return const SizedBox();
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text('Choose a Theme', style: AppTextStyles.h3),
              const SizedBox(height: 4),
              Text('This will change your public profile appearance',
                  style: AppTextStyles.bodySmall),
              const SizedBox(height: 20),
              ...AppConstants.themePresets.map((t) {
                final selected = profile.theme == t['name'];
                final primary = Color(t['primary'] as int);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      final uid = ref.read(authStateProvider).valueOrNull?.uid;
                      if (uid != null) {
                        ref.read(profileProvider.notifier).updateProfile(uid, {'theme': t['name']});
                        Helpers.showSnackBar(context, 'Theme updated!');
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: selected ? primary : AppColors.border,
                          width: selected ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(t['name'] as String, style: AppTextStyles.labelLarge),
                          ),
                          if (selected)
                            Icon(Icons.check_circle, color: primary),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
