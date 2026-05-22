import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/profile_avatar.dart';
import '../../../core/widgets/shimmer_loading.dart';
import '../../profile/providers/profile_provider.dart';
import '../../links/providers/links_provider.dart';

class HomeDashboardView extends ConsumerWidget {
  const HomeDashboardView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileProvider);
    final linksAsync = ref.watch(userLinksProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: profileAsync.when(
          loading: () => Padding(
            padding: const EdgeInsets.all(20),
            child: ShimmerLoading.list(count: 6),
          ),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (profile) {
            if (profile == null) {
              return const Center(child: CircularProgressIndicator());
            }
            return CustomScrollView(
              slivers: [
                // ── Header ──
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Row(
                      children: [
                        ProfileAvatar(
                          imageUrl: profile.photoUrl,
                          radius: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Hey, ${profile.displayName.isNotEmpty ? profile.displayName.split(' ').first : 'there'} 👋',
                                style: AppTextStyles.h4,
                              ),
                              Text(
                                '@${profile.username}',
                                style: AppTextStyles.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => context.push('/edit-profile'),
                          icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.textSecondary),
                        ),
                      ],
                    ).animate().fadeIn(duration: 400.ms),
                  ),
                ),


                // ── Stats Cards ──
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        _StatCard(
                          icon: Icons.visibility_outlined,
                          label: 'Views',
                          value: Helpers.formatCount(profile.profileViews),
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 12),
                        _StatCard(
                          icon: Icons.link,
                          label: 'Links',
                          value: linksAsync.valueOrNull?.length.toString() ?? '0',
                          color: AppColors.secondary,
                        ),
                        const SizedBox(width: 12),
                        _StatCard(
                          icon: Icons.touch_app_outlined,
                          label: 'Clicks',
                          value: Helpers.formatCount(
                            linksAsync.valueOrNull?.fold<int>(0, (sum, l) => sum + l.clicks) ?? 0,
                          ),
                          color: AppColors.success,
                        ),
                      ],
                    ).animate().fadeIn(delay: 100.ms, duration: 400.ms).slideY(begin: 0.1, end: 0),
                  ),
                ),

                // ── Quick Actions ──
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Quick Actions', style: AppTextStyles.h4),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            _ActionChip(icon: Icons.add_link, label: 'Add Link', onTap: () => context.push('/add-link')),
                            _ActionChip(icon: Icons.palette_outlined, label: 'Themes', onTap: () => context.push('/theme-customization')),
                            _ActionChip(icon: Icons.auto_awesome, label: 'AI Assistant', onTap: () => context.push('/ai-assistant')),
                            _ActionChip(icon: Icons.work_outline, label: 'Portfolio', onTap: () => context.push('/portfolio')),
                            _ActionChip(icon: Icons.shopping_bag_outlined, label: 'Products', onTap: () => context.push('/products')),
                            _ActionChip(icon: Icons.person_outline, label: 'Public Page', onTap: () {
                              if (profile.username.isNotEmpty) {
                                context.push('/p/${profile.username}');
                              }
                            }),
                          ],
                        ),
                      ],
                    ).animate().fadeIn(delay: 200.ms, duration: 400.ms),
                  ),
                ),

                // ── My Links ──
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('My Links', style: AppTextStyles.h4),
                        TextButton.icon(
                          onPressed: () => context.push('/add-link'),
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('Add'),
                        ),
                      ],
                    ),
                  ),
                ),

                linksAsync.when(
                  loading: () => SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: ShimmerLoading.list(count: 3),
                    ),
                  ),
                  error: (e, _) => SliverToBoxAdapter(child: Center(child: Text('Error: $e'))),
                  data: (links) {
                    if (links.isEmpty) {
                      return SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(40),
                          child: Column(
                            children: [
                              const Text('🔗', style: TextStyle(fontSize: 48)),
                              const SizedBox(height: 12),
                              Text('No links yet', style: AppTextStyles.h4),
                              const SizedBox(height: 4),
                              Text('Add your first link to get started',
                                  style: AppTextStyles.bodySmall),
                            ],
                          ),
                        ),
                      );
                    }
                    return SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final link = links[index];
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                            child: Card(
                              child: ListTile(
                                leading: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    Helpers.getIconData(link.icon),
                                    color: AppColors.primary,
                                    size: 20,
                                  ),
                                ),
                                title: Text(link.title, style: AppTextStyles.labelLarge),
                                subtitle: Text(
                                  '${link.clicks} clicks',
                                  style: AppTextStyles.caption,
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Switch(
                                      value: link.isActive,
                                      onChanged: (val) =>
                                          ref.read(linksProvider.notifier).toggleLink(link.linkId, val),
                                      activeColor: AppColors.primary,
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.edit_outlined, size: 18),
                                      onPressed: () => context.push('/edit-link', extra: link.toMap()),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ).animate().fadeIn(delay: (50 * index).ms, duration: 300.ms);
                        },
                        childCount: links.length,
                      ),
                    );
                  },
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 20)),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({required this.icon, required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 8),
            Text(value, style: AppTextStyles.h3),
            Text(label, style: AppTextStyles.caption),
          ],
        ),
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionChip({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 18, color: AppColors.primary),
      label: Text(label, style: AppTextStyles.labelMedium),
      onPressed: onTap,
      backgroundColor: AppColors.surface,
      side: const BorderSide(color: AppColors.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );
  }
}
