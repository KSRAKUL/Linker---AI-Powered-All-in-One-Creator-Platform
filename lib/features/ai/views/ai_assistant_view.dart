import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../profile/providers/profile_provider.dart';
import '../../links/providers/links_provider.dart';
import '../providers/ai_provider.dart';

class AIAssistantView extends ConsumerStatefulWidget {
  const AIAssistantView({super.key});
  @override
  ConsumerState<AIAssistantView> createState() => _AIAssistantViewState();
}

class _AIAssistantViewState extends ConsumerState<AIAssistantView> {
  final _inputCtrl = TextEditingController();
  Map<String, String>? _bios;
  bool _loadingBio = false;
  String _selectedTab = 'bio';

  @override
  void dispose() {
    _inputCtrl.dispose();
    super.dispose();
  }

  Future<void> _generateBio() async {
    if (_inputCtrl.text.trim().isEmpty) return;
    setState(() => _loadingBio = true);
    try {
      final ai = ref.read(aiServiceProvider);
      final result = await ai.generateBio(_inputCtrl.text.trim());
      setState(() => _bios = result);
    } finally {
      setState(() => _loadingBio = false);
    }
  }

  void _runProfileReview() {
    final profile = ref.read(userProfileProvider).valueOrNull;
    final links = ref.read(userLinksProvider).valueOrNull ?? [];
    if (profile == null) return;
    ref.read(aiReviewProvider.notifier).reviewProfile(
      bio: profile.bio,
      linkCount: links.length,
      hasPhoto: profile.photoUrl.isNotEmpty,
      hasCover: profile.coverUrl.isNotEmpty,
      category: profile.category,
    );
  }

  @override
  Widget build(BuildContext context) {
    final reviewState = ref.watch(aiReviewProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('AI Assistant')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Tab selector
          Row(
            children: [
              _TabButton(label: 'Bio Generator', selected: _selectedTab == 'bio',
                  onTap: () => setState(() => _selectedTab = 'bio')),
              const SizedBox(width: 8),
              _TabButton(label: 'Profile Review', selected: _selectedTab == 'review',
                  onTap: () => setState(() => _selectedTab = 'review')),
            ],
          ).animate().fadeIn(duration: 300.ms),
          const SizedBox(height: 24),

          if (_selectedTab == 'bio') ...[
            Text('Describe yourself', style: AppTextStyles.labelLarge),
            const SizedBox(height: 8),
            TextField(
              controller: _inputCtrl,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'e.g., I am a Flutter developer and AI enthusiast',
                hintStyle: TextStyle(color: AppColors.textTertiary),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
            ),
            const SizedBox(height: 16),
            GradientButton(
              text: 'Generate Bio',
              icon: Icons.auto_awesome,
              isLoading: _loadingBio,
              onPressed: _generateBio,
            ),
            if (_bios != null) ...[
              const SizedBox(height: 24),
              ..._bios!.entries.map((e) => _BioCard(
                style: e.key,
                bio: e.value,
              )),
            ],
          ],

          if (_selectedTab == 'review') ...[
            Text('Analyze your profile', style: AppTextStyles.labelLarge),
            const SizedBox(height: 8),
            Text('Get AI-powered suggestions to improve your profile',
                style: AppTextStyles.bodySmall),
            const SizedBox(height: 16),
            GradientButton(
              text: 'Run Review',
              icon: Icons.search,
              isLoading: reviewState.isLoading,
              onPressed: _runProfileReview,
            ),
            const SizedBox(height: 20),
            ...reviewState.suggestions.map((s) => _SuggestionCard(
              type: s['type'] ?? 'info',
              title: s['title'] ?? '',
              description: s['description'] ?? '',
            )),
          ],
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _TabButton({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : AppColors.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: selected ? AppColors.primary : AppColors.border),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppTextStyles.labelLarge.copyWith(
              color: selected ? Colors.white : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _BioCard extends StatelessWidget {
  final String style;
  final String bio;
  const _BioCard({required this.style, required this.bio});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(style.toUpperCase(), style: AppTextStyles.caption.copyWith(
                  color: AppColors.primary, fontWeight: FontWeight.w600)),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.copy, size: 18, color: AppColors.textSecondary),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: bio));
                  Helpers.showSnackBar(context, 'Bio copied to clipboard! 📋');
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(bio, style: AppTextStyles.bodyMedium),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1, end: 0);
  }
}

class _SuggestionCard extends StatelessWidget {
  final String type;
  final String title;
  final String description;
  const _SuggestionCard({required this.type, required this.title, required this.description});

  Color get _color {
    switch (type) {
      case 'critical': return AppColors.error;
      case 'improvement': return AppColors.warning;
      case 'success': return AppColors.success;
      default: return AppColors.info;
    }
  }

  IconData get _icon {
    switch (type) {
      case 'critical': return Icons.error_outline;
      case 'improvement': return Icons.lightbulb_outline;
      case 'success': return Icons.check_circle_outline;
      default: return Icons.info_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _color.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(_icon, color: _color, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.labelLarge),
                const SizedBox(height: 4),
                Text(description, style: AppTextStyles.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
