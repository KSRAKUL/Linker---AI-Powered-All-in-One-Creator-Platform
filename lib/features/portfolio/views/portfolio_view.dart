import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../models/portfolio_model.dart';
import '../providers/portfolio_provider.dart';

class PortfolioView extends ConsumerStatefulWidget {
  const PortfolioView({super.key});
  @override
  ConsumerState<PortfolioView> createState() => _PortfolioViewState();
}

class _PortfolioViewState extends ConsumerState<PortfolioView> with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final portfolioAsync = ref.watch(portfolioProvider);

    ref.listen(portfolioNotifierProvider, (_, state) {
      if (state.isSuccess) Helpers.showSnackBar(context, 'Portfolio saved!');
      if (state.error != null) Helpers.showSnackBar(context, state.error!, isError: true);
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Portfolio'),
        bottom: TabBar(
          controller: _tabCtrl,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textTertiary,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(text: 'Projects'),
            Tab(text: 'Skills'),
            Tab(text: 'Experience'),
          ],
        ),
      ),
      body: portfolioAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (portfolio) {
          return TabBarView(
            controller: _tabCtrl,
            children: [
              _ProjectsTab(portfolio: portfolio, ref: ref),
              _SkillsTab(portfolio: portfolio, ref: ref),
              _ExperienceTab(portfolio: portfolio, ref: ref),
            ],
          );
        },
      ),
    );
  }
}

class _ProjectsTab extends StatelessWidget {
  final PortfolioModel portfolio;
  final WidgetRef ref;
  const _ProjectsTab({required this.portfolio, required this.ref});

  void _addProject(BuildContext context) {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final urlCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Add Project', style: AppTextStyles.h4),
            const SizedBox(height: 16),
            CustomTextField(controller: nameCtrl, label: 'Project Name'),
            const SizedBox(height: 12),
            CustomTextField(controller: descCtrl, label: 'Description', maxLines: 2),
            const SizedBox(height: 12),
            CustomTextField(controller: urlCtrl, label: 'URL (optional)'),
            const SizedBox(height: 20),
            GradientButton(
              text: 'Add',
              onPressed: () {
                final updated = List<Map<String, dynamic>>.from(portfolio.projects)
                  ..add({'name': nameCtrl.text, 'description': descCtrl.text, 'url': urlCtrl.text});
                ref.read(portfolioNotifierProvider.notifier).savePortfolio(
                  portfolio.copyWith(projects: updated),
                );
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (portfolio.projects.isEmpty) {
      return EmptyStateWidget(
        icon: '🚀', title: 'No projects yet', subtitle: 'Showcase your work',
        actionText: 'Add Project', onAction: () => _addProject(context),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: portfolio.projects.length + 1,
      itemBuilder: (context, i) {
        if (i == portfolio.projects.length) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: OutlinedButton.icon(
              onPressed: () => _addProject(context),
              icon: const Icon(Icons.add),
              label: const Text('Add Project'),
            ),
          );
        }
        final p = portfolio.projects[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.folder_outlined, color: AppColors.primary),
            ),
            title: Text(p['name'] ?? '', style: AppTextStyles.labelLarge),
            subtitle: Text(p['description'] ?? '', style: AppTextStyles.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.error),
              onPressed: () {
                final updated = List<Map<String, dynamic>>.from(portfolio.projects)..removeAt(i);
                ref.read(portfolioNotifierProvider.notifier).savePortfolio(portfolio.copyWith(projects: updated));
              },
            ),
          ),
        );
      },
    );
  }
}

class _SkillsTab extends StatefulWidget {
  final PortfolioModel portfolio;
  final WidgetRef ref;
  const _SkillsTab({required this.portfolio, required this.ref});
  @override
  State<_SkillsTab> createState() => _SkillsTabState();
}

class _SkillsTabState extends State<_SkillsTab> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: CustomTextField(controller: _ctrl, hint: 'Add a skill...')),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () {
                  if (_ctrl.text.trim().isEmpty) return;
                  final updated = [...widget.portfolio.skills, _ctrl.text.trim()];
                  widget.ref.read(portfolioNotifierProvider.notifier).savePortfolio(
                    widget.portfolio.copyWith(skills: updated),
                  );
                  _ctrl.clear();
                },
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(8)),
                  child: const Icon(Icons.add, color: Colors.white, size: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8, runSpacing: 8,
            children: widget.portfolio.skills.asMap().entries.map((e) => Chip(
              label: Text(e.value),
              deleteIcon: const Icon(Icons.close, size: 16),
              onDeleted: () {
                final updated = List<String>.from(widget.portfolio.skills)..removeAt(e.key);
                widget.ref.read(portfolioNotifierProvider.notifier).savePortfolio(
                  widget.portfolio.copyWith(skills: updated),
                );
              },
            )).toList(),
          ),
        ],
      ),
    );
  }
}

class _ExperienceTab extends StatelessWidget {
  final PortfolioModel portfolio;
  final WidgetRef ref;
  const _ExperienceTab({required this.portfolio, required this.ref});

  void _addExperience(BuildContext context) {
    final titleCtrl = TextEditingController();
    final companyCtrl = TextEditingController();
    final periodCtrl = TextEditingController();
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Add Experience', style: AppTextStyles.h4),
            const SizedBox(height: 16),
            CustomTextField(controller: titleCtrl, label: 'Title'),
            const SizedBox(height: 12),
            CustomTextField(controller: companyCtrl, label: 'Company'),
            const SizedBox(height: 12),
            CustomTextField(controller: periodCtrl, label: 'Period', hint: '2023 - Present'),
            const SizedBox(height: 20),
            GradientButton(text: 'Add', onPressed: () {
              final updated = List<Map<String, dynamic>>.from(portfolio.experience)
                ..add({'title': titleCtrl.text, 'company': companyCtrl.text, 'period': periodCtrl.text});
              ref.read(portfolioNotifierProvider.notifier).savePortfolio(portfolio.copyWith(experience: updated));
              Navigator.pop(ctx);
            }),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (portfolio.experience.isEmpty) {
      return EmptyStateWidget(
        icon: '💼', title: 'No experience yet', subtitle: 'Add your work history',
        actionText: 'Add Experience', onAction: () => _addExperience(context),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: portfolio.experience.length + 1,
      itemBuilder: (context, i) {
        if (i == portfolio.experience.length) {
          return OutlinedButton.icon(
            onPressed: () => _addExperience(context),
            icon: const Icon(Icons.add), label: const Text('Add Experience'),
          );
        }
        final exp = portfolio.experience[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: const Icon(Icons.work_outline, color: AppColors.primary),
            title: Text(exp['title'] ?? '', style: AppTextStyles.labelLarge),
            subtitle: Text('${exp['company'] ?? ''} • ${exp['period'] ?? ''}', style: AppTextStyles.bodySmall),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.error),
              onPressed: () {
                final updated = List<Map<String, dynamic>>.from(portfolio.experience)..removeAt(i);
                ref.read(portfolioNotifierProvider.notifier).savePortfolio(portfolio.copyWith(experience: updated));
              },
            ),
          ),
        );
      },
    );
  }
}
