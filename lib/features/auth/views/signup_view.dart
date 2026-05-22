import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/gradient_button.dart';
import '../providers/auth_provider.dart';

class SignupView extends ConsumerStatefulWidget {
  const SignupView({super.key});
  @override
  ConsumerState<SignupView> createState() => _SignupViewState();
}

class _SignupViewState extends ConsumerState<SignupView> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController(text: 'Demo Creator');
  final _emailCtrl = TextEditingController(text: 'creator@linker.app');
  final _usernameCtrl = TextEditingController(text: 'creator');
  final _passwordCtrl = TextEditingController(text: 'password123');
  bool _obscure = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _handleSignup() {
    final nameInput = _nameCtrl.text.trim();
    final emailInput = _emailCtrl.text.trim().toLowerCase();
    final usernameInput = _usernameCtrl.text.trim().toLowerCase();
    final passwordInput = _passwordCtrl.text;

    if (nameInput.isEmpty || emailInput.isEmpty || usernameInput.isEmpty || passwordInput.isEmpty) {
      ref.read(demoModeProvider.notifier).state = true;
      ref.read(authProvider.notifier).signIn(
        email: 'creator@linker.app',
        password: 'password123',
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    if (emailInput == 'creator@linker.app') {
      ref.read(demoModeProvider.notifier).state = true;
    }

    ref.read(authProvider.notifier).signUp(
      name: nameInput,
      email: emailInput,
      username: usernameInput,
      password: passwordInput,
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    ref.listen<AuthState>(authProvider, (_, state) {
      if (state.isSuccess) context.go('/home');
      if (state.error != null) {
        Helpers.showSnackBar(context, state.error!, isError: true);
        ref.read(authProvider.notifier).clearError();
      }
    });

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Create account', style: AppTextStyles.h2)
                        .animate().fadeIn(duration: 400.ms),
                    const SizedBox(height: 8),
                    Text('Start building your personal brand',
                      style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                    ).animate().fadeIn(delay: 100.ms),
                    const SizedBox(height: 32),
                    CustomTextField(
                      controller: _nameCtrl, label: 'Full Name', hint: 'John Doe',
                      prefixIcon: Icons.person_outline, validator: Validators.name,
                      textInputAction: TextInputAction.next,
                    ).animate().fadeIn(delay: 200.ms),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: _emailCtrl, label: 'Email', hint: 'you@example.com',
                      prefixIcon: Icons.email_outlined, validator: Validators.email,
                      keyboardType: TextInputType.emailAddress, textInputAction: TextInputAction.next,
                    ).animate().fadeIn(delay: 300.ms),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: _usernameCtrl, label: 'Username', hint: 'johndoe',
                      prefixIcon: Icons.alternate_email, validator: Validators.username,
                      textInputAction: TextInputAction.next,
                    ).animate().fadeIn(delay: 400.ms),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: _passwordCtrl, label: 'Password', hint: '••••••••',
                      prefixIcon: Icons.lock_outline, validator: Validators.password,
                      obscureText: _obscure, textInputAction: TextInputAction.done,
                      suffix: IconButton(
                        icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                          size: 20, color: AppColors.textTertiary),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ).animate().fadeIn(delay: 500.ms),
                    const SizedBox(height: 32),
                    GradientButton(
                      text: 'Create Account', isLoading: authState.isLoading, onPressed: _handleSignup,
                    ).animate().fadeIn(delay: 600.ms),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Already have an account? ',
                          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
                        GestureDetector(
                          onTap: () => context.pop(),
                          child: Text('Sign In', style: AppTextStyles.labelLarge.copyWith(color: AppColors.primary)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
