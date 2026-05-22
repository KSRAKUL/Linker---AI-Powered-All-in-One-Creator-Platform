import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/helpers.dart';
import '../../auth/providers/auth_provider.dart';
import '../../profile/providers/profile_provider.dart';
import '../providers/settings_provider.dart';

class SettingsView extends ConsumerWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final user = ref.watch(authStateProvider).valueOrNull;
    final profileAsync = ref.watch(userProfileProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('Settings', style: AppTextStyles.h2),
            const SizedBox(height: 4),
            Text(user?.email ?? '', style: AppTextStyles.bodySmall),
            const SizedBox(height: 24),

            // Live Linker Link section
            _SectionHeader(title: 'Live Linker Link'),
            profileAsync.when(
              data: (profile) {
                if (profile == null) return const SizedBox.shrink();
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.link, color: AppColors.primary, size: 22),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Your Live Linker Link:',
                              style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            SelectableText(
                              'http://localhost:8080/p/${profile.username}',
                              style: AppTextStyles.labelMedium.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.copy_rounded, color: AppColors.primary, size: 18),
                        tooltip: 'Copy Link',
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: 'http://localhost:8080/p/${profile.username}'));
                          Helpers.showSnackBar(context, 'Link copied to clipboard! 📋');
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.open_in_new_rounded, color: AppColors.primary, size: 18),
                        tooltip: 'Open Page',
                        onPressed: () async {
                          final uri = Uri.parse('http://localhost:8080/p/${profile.username}');
                          if (await canLaunchUrl(uri)) {
                            await launchUrl(uri, mode: LaunchMode.externalApplication);
                          }
                        },
                      ),
                    ],
                  ),
                );
              },
              loading: () => const Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
              error: (e, _) => Text('Error loading link: $e', style: AppTextStyles.bodySmall),
            ),
            const SizedBox(height: 24),

            // Account section
            _SectionHeader(title: 'Account'),
            _SettingsTile(
              icon: Icons.person_outline,
              title: 'Edit Profile',
              onTap: () => context.push('/edit-profile'),
            ),
            _SettingsTile(
              icon: Icons.palette_outlined,
              title: 'Theme',
              onTap: () => context.push('/theme-customization'),
            ),
            _SettingsTile(
              icon: Icons.work_outline,
              title: 'Portfolio',
              onTap: () => context.push('/portfolio'),
            ),
            _SettingsTile(
              icon: Icons.shopping_bag_outlined,
              title: 'Products',
              onTap: () => context.push('/products'),
            ),
            const SizedBox(height: 20),

            // Preferences section
            _SectionHeader(title: 'Preferences'),
            _SettingsToggle(
              icon: Icons.notifications_outlined,
              title: 'Notifications',
              value: settings.notificationsEnabled,
              onChanged: (v) => ref.read(settingsProvider.notifier).toggleNotifications(v),
            ),
            _SettingsToggle(
              icon: Icons.public_outlined,
              title: 'Public Profile',
              value: settings.profilePublic,
              onChanged: (v) => ref.read(settingsProvider.notifier).toggleProfilePublic(v),
            ),
            const SizedBox(height: 20),

            // About section
            _SectionHeader(title: 'About'),
            _SettingsTile(
              icon: Icons.info_outline,
              title: 'About Linker',
              subtitle: 'Version 1.0.0',
              onTap: () {},
            ),
            const SizedBox(height: 20),

            // Sign out
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  await ref.read(authProvider.notifier).signOut();
                  if (context.mounted) context.go('/login');
                },
                icon: const Icon(Icons.logout, color: AppColors.error),
                label: Text('Sign Out', style: TextStyle(color: AppColors.error)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.error),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title, style: AppTextStyles.labelMedium.copyWith(
        color: AppColors.textTertiary, letterSpacing: 0.5)),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  const _SettingsTile({required this.icon, required this.title, this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 4),
      child: ListTile(
        leading: Icon(icon, color: AppColors.textSecondary, size: 22),
        title: Text(title, style: AppTextStyles.bodyMedium),
        subtitle: subtitle != null ? Text(subtitle!, style: AppTextStyles.caption) : null,
        trailing: const Icon(Icons.chevron_right, color: AppColors.textTertiary, size: 20),
        onTap: onTap,
      ),
    );
  }
}

class _SettingsToggle extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _SettingsToggle({required this.icon, required this.title, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 4),
      child: ListTile(
        leading: Icon(icon, color: AppColors.textSecondary, size: 22),
        title: Text(title, style: AppTextStyles.bodyMedium),
        trailing: Switch(value: value, onChanged: onChanged, activeColor: AppColors.primary),
      ),
    );
  }
}
