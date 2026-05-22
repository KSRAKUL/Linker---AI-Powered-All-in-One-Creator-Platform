import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/profile_avatar.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/profile_provider.dart';

class EditProfileView extends ConsumerStatefulWidget {
  const EditProfileView({super.key});
  @override
  ConsumerState<EditProfileView> createState() => _EditProfileViewState();
}

class _EditProfileViewState extends ConsumerState<EditProfileView> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  String _category = 'Creator';
  bool _initialized = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _usernameCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(bool isProfile) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery, maxWidth: 800);
    if (file == null) return;
    final uid = ref.read(authStateProvider).valueOrNull?.uid;
    if (uid == null) return;
    if (isProfile) {
      ref.read(profileProvider.notifier).uploadProfileImage(uid, File(file.path));
    } else {
      ref.read(profileProvider.notifier).uploadCoverImage(uid, File(file.path));
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final uid = ref.read(authStateProvider).valueOrNull?.uid;
    if (uid == null) return;
    ref.read(profileProvider.notifier).updateProfile(uid, {
      'displayName': _nameCtrl.text.trim(),
      'username': _usernameCtrl.text.trim().toLowerCase(),
      'bio': _bioCtrl.text.trim(),
      'category': _category,
    });
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(userProfileProvider);
    final profileState = ref.watch(profileProvider);

    ref.listen(profileProvider, (_, state) {
      if (state.isSuccess) {
        Helpers.showSnackBar(context, 'Profile updated!');
        ref.read(profileProvider.notifier).clearState();
      } else if (state.error != null) {
        Helpers.showSnackBar(context, state.error!, isError: true);
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Edit Profile')),
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (profile) {
          if (profile == null) return const SizedBox();
          if (!_initialized) {
            _nameCtrl.text = profile.displayName;
            _usernameCtrl.text = profile.username;
            _bioCtrl.text = profile.bio;
            _category = profile.category;
            _initialized = true;
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  // Avatar
                  ProfileAvatar(
                    imageUrl: profile.photoUrl,
                    radius: 48,
                    onEdit: () => _pickImage(true),
                  ),
                  const SizedBox(height: 24),
                  CustomTextField(
                    controller: _nameCtrl,
                    label: 'Display Name',
                    prefixIcon: Icons.person_outline,
                    validator: Validators.name,
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _usernameCtrl,
                    label: 'Username',
                    prefixIcon: Icons.alternate_email,
                    validator: Validators.username,
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _bioCtrl,
                    label: 'Bio',
                    hint: 'Tell the world about yourself...',
                    prefixIcon: Icons.short_text,
                    maxLines: 3,
                    maxLength: AppConstants.maxBioLength,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _category,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      prefixIcon: Icon(Icons.category_outlined, size: 20),
                    ),
                    items: AppConstants.profileCategories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) => setState(() => _category = v ?? 'Creator'),
                  ),
                  const SizedBox(height: 32),
                  GradientButton(
                    text: 'Save Changes',
                    isLoading: profileState.isLoading,
                    onPressed: _save,
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () => context.push('/theme-customization'),
                    icon: const Icon(Icons.palette_outlined),
                    label: const Text('Customize Theme'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
