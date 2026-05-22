import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/profile_avatar.dart';
import '../../../core/widgets/shimmer_loading.dart';
import '../../../models/link_model.dart';
import '../../../models/user_model.dart';
import '../../auth/providers/auth_provider.dart';

/// Fetches a public profile by username.
final publicProfileProvider = FutureProvider.family<UserModel?, String>((ref, username) async {
  final db = ref.read(firestoreServiceProvider);
  final data = await db.getUserByUsername(username);
  if (data == null) return null;
  // Increment views
  db.incrementProfileViews(data['uid'] as String);
  return UserModel.fromMap(data);
});

/// Fetches links for a specific user ID.
final publicLinksProvider = FutureProvider.family<List<LinkModel>, String>((ref, userId) async {
  final db = ref.read(firestoreServiceProvider);
  final data = await db.getUserLinks(userId);
  return data.map((m) => LinkModel.fromMap(m)).where((l) => l.isActive).toList();
});

class PublicProfileView extends ConsumerWidget {
  final String username;
  const PublicProfileView({super.key, required this.username});

  Color _themeColor(String theme) {
    final match = AppConstants.themePresets.where((t) => t['name'] == theme);
    if (match.isEmpty) return AppColors.primary;
    return Color(match.first['primary'] as int);
  }

  Color _themeBg(String theme) {
    final match = AppConstants.themePresets.where((t) => t['name'] == theme);
    if (match.isEmpty) return AppColors.background;
    return Color(match.first['bg'] as int);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(publicProfileProvider(username));

    return profileAsync.when(
      loading: () => Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: ShimmerLoading.list(count: 5)),
      ),
      error: (e, _) => Scaffold(
        body: Center(child: Text('Error: $e')),
      ),
      data: (profile) {
        if (profile == null) {
          return Scaffold(
            backgroundColor: AppColors.background,
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('😕', style: TextStyle(fontSize: 56)),
                  const SizedBox(height: 16),
                  Text('Profile not found', style: AppTextStyles.h3),
                  const SizedBox(height: 8),
                  Text('@$username', style: AppTextStyles.bodySmall),
                ],
              ),
            ),
          );
        }

        final color = _themeColor(profile.theme);
        final bg = _themeBg(profile.theme);
        final linksAsync = ref.watch(publicLinksProvider(profile.uid));

        return Scaffold(
          backgroundColor: bg,
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
                children: [
                  // Avatar
                  Center(
                    child: ProfileAvatar(imageUrl: profile.photoUrl, radius: 48),
                  ).animate().fadeIn(duration: 500.ms).scale(
                    begin: const Offset(0.9, 0.9),
                    end: const Offset(1, 1),
                    duration: 500.ms,
                  ),
                  const SizedBox(height: 16),

                  // Name & username
                  Text(
                    profile.displayName,
                    style: AppTextStyles.h2.copyWith(color: AppColors.textPrimary),
                    textAlign: TextAlign.center,
                  ).animate().fadeIn(delay: 100.ms),
                  const SizedBox(height: 4),
                  Text(
                    '@${profile.username}',
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                    textAlign: TextAlign.center,
                  ).animate().fadeIn(delay: 150.ms),

                  if (profile.bio.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      profile.bio,
                      style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                      textAlign: TextAlign.center,
                    ).animate().fadeIn(delay: 200.ms),
                  ],

                  // Views count
                  const SizedBox(height: 12),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${Helpers.formatCount(profile.profileViews)} views',
                        style: AppTextStyles.caption.copyWith(color: color, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Owner Quick Edit Banner
                  if (ref.watch(authStateProvider).valueOrNull?.uid == profile.uid) ...[
                    Container(
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: AppColors.softShadow,
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => context.go('/home'),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                const Icon(Icons.edit_note, color: Colors.white, size: 24),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Viewing Your Public Profile',
                                        style: AppTextStyles.labelLarge.copyWith(color: Colors.white),
                                      ),
                                      Text(
                                        'Tap here to add, edit or toggle your links',
                                        style: AppTextStyles.caption.copyWith(color: Colors.white.withValues(alpha: 0.85)),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 14),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),
                  ],

                  // Links
                  linksAsync.when(
                    loading: () => ShimmerLoading.list(count: 3, itemHeight: 52),
                    error: (e, _) => Text('Failed to load links: $e'),
                    data: (links) => Column(
                      children: links.asMap().entries.map((entry) {
                        final link = entry.value;
                        final delay = (200 + entry.key * 60);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () async {
                                final uri = Uri.tryParse(link.url);
                                if (uri != null && await canLaunchUrl(uri)) {
                                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                                }
                              },
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: AppColors.border),
                                  boxShadow: AppColors.softShadow,
                                ),
                                child: Row(
                                  children: [
                                    Icon(Helpers.getIconData(link.icon), color: color, size: 20),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Text(link.title, style: AppTextStyles.labelLarge, textAlign: TextAlign.center),
                                    ),
                                    Icon(Icons.arrow_outward, color: AppColors.textTertiary, size: 16),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ).animate().fadeIn(delay: delay.ms, duration: 300.ms).slideY(begin: 0.08, end: 0);
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
