import 'dart:async';

import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../data/providers/learning_provider.dart';
import '../data/providers/learning_scope.dart';
import '../features/lessons/widgets/bouncy_tap.dart';
import '../features/lessons/widgets/learnora_logo_mark.dart';
import '../widgets/learnora_logo.dart';
import 'main_shell.dart';

/// Compact, single-screen Sign-In and Create Account flow matching Learnora's
/// `#F7F8FC` canvas, crisp `#FFFFFF` auth card, and royal-blue brand accents.
class LoginScreen extends StatefulWidget {
  /// Creates a [LoginScreen].
  const LoginScreen({super.key});

  /// Smooth fade transition route to [LoginScreen].
  static Route<void> fadeRoute() {
    return PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (
        BuildContext _,
        Animation<double> _,
        Animation<double> _,
      ) =>
          const LoginScreen(),
      transitionsBuilder: (
        BuildContext _,
        Animation<double> animation,
        Animation<double> _,
        Widget child,
      ) {
        return FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          ),
          child: child,
        );
      },
    );
  }

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;

  bool _isCreateAccount = false;
  bool _obscurePassword = true;
  bool _isSubmitting = false;
  bool _isGuestSubmitting = false;

  bool get _isBusy => _isSubmitting || _isGuestSubmitting;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: 'Maya Lin');
    _emailController = TextEditingController(text: 'maya.lin@learnora.app');
    _passwordController = TextEditingController(text: 'learnora123');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _navigateToHome() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 350),
        reverseTransitionDuration: const Duration(milliseconds: 250),
        pageBuilder: (
          BuildContext _,
          Animation<double> _,
          Animation<double> _,
        ) => const MainShell(),
        transitionsBuilder:
            (
              BuildContext _,
              Animation<double> animation,
              Animation<double> _,
              Widget child,
            ) {
              return FadeTransition(
                opacity: CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutCubic,
                ),
                child: child,
              );
            },
      ),
    );
  }

  Future<void> _handlePrimarySubmit() async {
    if (_isBusy) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);

    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;

    final LearningProvider provider = LearningScope.read(context);
    final bool ok = await provider.signIn(
      fullName: _isCreateAccount ? _nameController.text : null,
      email: _emailController.text,
    );
    if (!mounted) return;

    if (ok) {
      _navigateToHome();
    } else {
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              provider.errorMessage ?? 'Unable to sign in. Please try again.',
            ),
            backgroundColor: AppColors.error,
          ),
        );
    }
  }

  Future<void> _handleGuestContinue() async {
    if (_isBusy) return;

    FocusScope.of(context).unfocus();
    setState(() => _isGuestSubmitting = true);

    final LearningProvider provider = LearningScope.read(context);
    final bool ok = await provider.signInAsGuest();
    if (!mounted) return;

    if (ok) {
      _navigateToHome();
    } else {
      setState(() => _isGuestSubmitting = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              provider.errorMessage ??
                  'Unable to start Guest Demo Mode. Please try again.',
            ),
            backgroundColor: AppColors.error,
          ),
        );
    }
  }

  void _handleForgotPassword() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Password reset link sent to your email')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: LearnoraAmbientCanvas(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              return SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: (constraints.maxHeight - 34).clamp(0.0, 2000.0),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      // 1. Compact Brand Header
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: LearnoraLogo(size: 46, borderRadius: 14),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Welcome to Learnora',
                        style: textTheme.headlineSmall?.copyWith(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppColors.midnightNavy,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Sign in to sync your watched videos & daily streak.',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 13,
                          color: const Color(0xFF64748B),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // 2. Crisp White Auth Card
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: AppColors.slateBorder,
                            width: 1,
                          ),
                          boxShadow: AppConstants.cardShadow,
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              // Mode Toggle: Sign In | Create Account
                              _AuthModeToggle(
                                isCreateAccount: _isCreateAccount,
                                onChanged: (bool createAccount) {
                                  if (_isBusy) return;
                                  setState(
                                    () => _isCreateAccount = createAccount,
                                  );
                                },
                              ),
                              const SizedBox(height: 16),

                              // Animated Full Name field (Create Account only)
                              AnimatedSize(
                                duration: const Duration(milliseconds: 220),
                                curve: Curves.easeOutCubic,
                                alignment: Alignment.topCenter,
                                child: _isCreateAccount
                                    ? Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 12,
                                        ),
                                        child: _AuthTextField(
                                          controller: _nameController,
                                          hintText: 'Full Name',
                                          prefixIcon:
                                              Icons.person_outline_rounded,
                                          textCapitalization:
                                              TextCapitalization.words,
                                          validator: (String? value) {
                                            if (!_isCreateAccount) return null;
                                            if (value == null ||
                                                value.trim().isEmpty) {
                                              return 'Enter your full name.';
                                            }
                                            return null;
                                          },
                                        ),
                                      )
                                    : const SizedBox.shrink(),
                              ),

                              // Email Address field
                              _AuthTextField(
                                controller: _emailController,
                                hintText: 'Email Address',
                                prefixIcon: Icons.mail_outline_rounded,
                                keyboardType: TextInputType.emailAddress,
                                validator: (String? value) {
                                  final String trimmed = (value ?? '').trim();
                                  if (trimmed.isEmpty ||
                                      !trimmed.contains('@') ||
                                      !trimmed.contains('.')) {
                                    return 'Enter a valid email address.';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),

                              // Password field with visibility toggle
                              _AuthTextField(
                                controller: _passwordController,
                                hintText: 'Password',
                                prefixIcon: Icons.lock_outline_rounded,
                                obscureText: _obscurePassword,
                                suffixIcon: IconButton(
                                  splashRadius: 18,
                                  onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    size: 19,
                                    color: const Color(0xFF64748B),
                                  ),
                                ),
                                validator: (String? value) {
                                  if (value == null || value.length < 4) {
                                    return 'Password must be at least 4 characters.';
                                  }
                                  return null;
                                },
                              ),

                              const SizedBox(height: 8),

                              // Forgot Password link
                              Align(
                                alignment: Alignment.centerRight,
                                child: BouncyTap(
                                  onTap: _handleForgotPassword,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 4,
                                    ),
                                    child: Text(
                                      'Forgot password?',
                                      style: AppTheme.metadataTextStyle
                                          .copyWith(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.royalBlue,
                                          ),
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 14),

                              // Primary Royal-Blue Gradient CTA
                              BouncyTap(
                                onTap: _isBusy ? null : _handlePrimarySubmit,
                                child: Container(
                                  height: 48,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    gradient: const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: <Color>[
                                        Color(0xFF2563EB),
                                        Color(0xFF1D4ED8),
                                      ],
                                    ),
                                    boxShadow: <BoxShadow>[
                                      BoxShadow(
                                        color: const Color(0xFF2563EB)
                                            .withValues(alpha: 0.28),
                                        blurRadius: 16,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: _isSubmitting
                                      ? const SizedBox(
                                          width: 19,
                                          height: 19,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : Text(
                                          _isCreateAccount
                                              ? 'Create Account'
                                              : 'Continue Learning',
                                          style: textTheme.labelLarge?.copyWith(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                ),
                              ),

                              const SizedBox(height: 12),

                              Row(
                                children: <Widget>[
                                  const Expanded(
                                    child: Divider(
                                      height: 1,
                                      thickness: 1,
                                      color: AppColors.slateBorder,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                    ),
                                    child: Text(
                                      'or',
                                      style: AppTheme.metadataTextStyle
                                          .copyWith(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w500,
                                        color: const Color(0xFF94A3B8),
                                      ),
                                    ),
                                  ),
                                  const Expanded(
                                    child: Divider(
                                      height: 1,
                                      thickness: 1,
                                      color: AppColors.slateBorder,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 12),

                              // Guest Demo Access CTA
                              BouncyTap(
                                onTap: _isBusy ? null : _handleGuestContinue,
                                child: Container(
                                  height: 46,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: AppColors.slateBorder,
                                      width: 1.2,
                                    ),
                                  ),
                                  child: _isGuestSubmitting
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.2,
                                            color: AppColors.royalBlue,
                                          ),
                                        )
                                      : Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: <Widget>[
                                            const Icon(
                                              Icons.play_circle_outline_rounded,
                                              size: 18,
                                              color: AppColors.royalBlue,
                                            ),
                                            const SizedBox(width: 8),
                                            Flexible(
                                              child: Text(
                                                'Continue as Guest',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: textTheme.labelLarge
                                                    ?.copyWith(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppColors.midnightNavy,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 7,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFEFF6FF),
                                                borderRadius:
                                                    BorderRadius.circular(100),
                                              ),
                                              child: Text(
                                                'Demo',
                                                style: AppTheme
                                                    .metadataTextStyle
                                                    .copyWith(
                                                  fontSize: 10.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.royalBlue,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                ),
                              ),

                              const SizedBox(height: 8),

                              Text(
                                'Explore lessons & progress tracking with sample data.',
                                textAlign: TextAlign.center,
                                style: textTheme.bodySmall?.copyWith(
                                  fontSize: 11.5,
                                  color: const Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _AuthModeToggle extends StatelessWidget {
  const _AuthModeToggle({
    required this.isCreateAccount,
    required this.onChanged,
  });

  final bool isCreateAccount;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: <Widget>[
          AnimatedAlign(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: isCreateAccount
                ? Alignment.centerRight
                : Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1.0,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(9),
                  boxShadow: const <BoxShadow>[
                    BoxShadow(
                      color: Color(0x0F0F172A),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Row(
            children: <Widget>[
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(false),
                  child: Center(
                    child: Text(
                      'Sign In',
                      style: AppTheme.metadataTextStyle.copyWith(
                        fontSize: 12.5,
                        fontWeight: !isCreateAccount
                            ? FontWeight.w700
                            : FontWeight.w600,
                        color: !isCreateAccount
                            ? AppColors.midnightNavy
                            : const Color(0xFF64748B),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(true),
                  child: Center(
                    child: Text(
                      'Create Account',
                      style: AppTheme.metadataTextStyle.copyWith(
                        fontSize: 12.5,
                        fontWeight: isCreateAccount
                            ? FontWeight.w700
                            : FontWeight.w600,
                        color: isCreateAccount
                            ? AppColors.midnightNavy
                            : const Color(0xFF64748B),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AuthTextField extends StatelessWidget {
  const _AuthTextField({
    required this.controller,
    required this.hintText,
    required this.prefixIcon,
    required this.validator,
    this.keyboardType = TextInputType.text,
    this.textCapitalization = TextCapitalization.none,
    this.obscureText = false,
    this.suffixIcon,
  });

  final TextEditingController controller;
  final String hintText;
  final IconData prefixIcon;
  final FormFieldValidator<String> validator;
  final TextInputType keyboardType;
  final TextCapitalization textCapitalization;
  final bool obscureText;
  final Widget? suffixIcon;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      obscureText: obscureText,
      validator: validator,
      style: textTheme.bodyMedium?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.midnightNavy,
      ),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        hintText: hintText,
        hintStyle: textTheme.bodyMedium?.copyWith(
          fontSize: 14,
          color: const Color(0xFF94A3B8),
        ),
        prefixIcon: Icon(prefixIcon, size: 19, color: const Color(0xFF64748B)),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 42,
          minHeight: 46,
        ),
        suffixIcon: suffixIcon,
        suffixIconConstraints: const BoxConstraints(
          minWidth: 42,
          minHeight: 46,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.slateBorder, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.slateBorder, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.royalBlue, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
      ),
    );
  }
}
