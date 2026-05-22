import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/links_provider.dart';

class AddEditLinkView extends ConsumerStatefulWidget {
  final Map<String, dynamic>? linkData;
  const AddEditLinkView({super.key, this.linkData});
  @override
  ConsumerState<AddEditLinkView> createState() => _AddEditLinkViewState();
}

class _AddEditLinkViewState extends ConsumerState<AddEditLinkView> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _urlCtrl = TextEditingController();
  String _selectedIcon = 'link';
  bool get _isEditing => widget.linkData != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _titleCtrl.text = widget.linkData!['title'] as String? ?? '';
      _urlCtrl.text = widget.linkData!['url'] as String? ?? '';
      _selectedIcon = widget.linkData!['icon'] as String? ?? 'link';
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _urlCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final uid = ref.read(authStateProvider).valueOrNull?.uid;
    if (uid == null) return;

    if (_isEditing) {
      ref.read(linksProvider.notifier).updateLink(
        widget.linkData!['linkId'] as String,
        {
          'title': _titleCtrl.text.trim(),
          'url': _urlCtrl.text.trim(),
          'icon': _selectedIcon,
        },
      );
    } else {
      final links = ref.read(userLinksProvider).valueOrNull ?? [];
      ref.read(linksProvider.notifier).addLink(
        userId: uid,
        title: _titleCtrl.text.trim(),
        url: _urlCtrl.text.trim(),
        icon: _selectedIcon,
        position: links.length,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final linksState = ref.watch(linksProvider);

    ref.listen(linksProvider, (_, state) {
      if (state.isSuccess) {
        Helpers.showSnackBar(context, _isEditing ? 'Link updated!' : 'Link added!');
        ref.read(linksProvider.notifier).clearState();
        context.pop();
      } else if (state.error != null) {
        Helpers.showSnackBar(context, state.error!, isError: true);
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Link' : 'Add Link'),
        actions: _isEditing
            ? [
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: AppColors.error),
                  onPressed: () {
                    ref.read(linksProvider.notifier).deleteLink(widget.linkData!['linkId'] as String);
                  },
                ),
              ]
            : null,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomTextField(
                controller: _titleCtrl,
                label: 'Title',
                hint: 'My Website',
                prefixIcon: Icons.title,
                validator: Validators.required,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _urlCtrl,
                label: 'URL',
                hint: 'https://example.com',
                prefixIcon: Icons.link,
                validator: Validators.url,
                keyboardType: TextInputType.url,
              ),
              const SizedBox(height: 24),
              Text('Icon', style: AppTextStyles.labelLarge),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AppConstants.linkIcons.map((item) {
                  final iconName = item['icon'] as String;
                  final selected = _selectedIcon == iconName;
                  return ChoiceChip(
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Helpers.getIconData(iconName),
                          size: 16,
                          color: selected ? Colors.white : AppColors.textPrimary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          item['name'] as String,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                            color: selected ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    selected: selected,
                    onSelected: (_) => setState(() => _selectedIcon = iconName),
                    selectedColor: AppColors.primary,
                    backgroundColor: AppColors.surface,
                    showCheckmark: false,
                    side: BorderSide(
                      color: selected ? AppColors.primary : AppColors.border,
                      width: 1.5,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 36),
              GradientButton(
                text: _isEditing ? 'Update Link' : 'Add Link',
                isLoading: linksState.isLoading,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
