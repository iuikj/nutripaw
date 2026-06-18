import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_design_system/mobile_design_system.dart';

import 'auth_controller.dart';

class AuthPanel extends ConsumerStatefulWidget {
  const AuthPanel({
    required this.onSuccess,
    this.contextLabel,
    this.showMockControls = false,
    super.key,
  });

  final ValueChanged<String> onSuccess;
  final String? contextLabel;
  final bool showMockControls;

  @override
  ConsumerState<AuthPanel> createState() => _AuthPanelState();
}

class _AuthPanelState extends ConsumerState<AuthPanel> {
  final _identityController = TextEditingController();
  final _passwordController = TextEditingController();
  final _usernameController = TextEditingController();
  final _resetEmailController = TextEditingController();
  final _resetPasswordController = TextEditingController();
  String _code = '';
  String _resetCode = '';
  String? _error;
  final Map<String, String> _fieldErrors = {};
  var _passwordVisible = false;
  var _codeSent = false;

  @override
  void dispose() {
    _identityController.dispose();
    _passwordController.dispose();
    _usernameController.dispose();
    _resetEmailController.dispose();
    _resetPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final controller = ref.read(authControllerProvider.notifier);
    final view = auth.view;

    ref.listen(authControllerProvider.select((value) => value.resetSignal), (
      _,
      _,
    ) {
      _resetTransient();
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.contextLabel != null) ...[
          Align(
            alignment: Alignment.centerLeft,
            child: NutriBadge(
              label: widget.contextLabel!,
              variant: NutriBadgeVariant.primary,
            ),
          ),
          const SizedBox(height: NutriPawSpacing.md),
        ],
        Text(
          switch (view) {
            AuthView.login => 'Continue your pet nutrition plan',
            AuthView.register => 'Create your NutriPaw account',
            AuthView.reset => 'Reset your password',
          },
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: NutriPawSpacing.sm),
        Text(
          switch (view) {
            AuthView.login =>
              'Sign in to sync pets, meals, plans, and reminders.',
            AuthView.register =>
              'Save pet profiles and personalized diet plans.',
            AuthView.reset => 'Verify your email, then choose a new password.',
          },
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: NutriPawColors.textMutedFor(Theme.of(context).brightness),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: NutriPawSpacing.md),
          NutriInlineAlert(
            title: 'Auth issue',
            message: _error!,
            variant: NutriBadgeVariant.destructive,
            icon: Icons.error_rounded,
          ),
        ],
        const SizedBox(height: NutriPawSpacing.lg),
        if (view == AuthView.reset)
          _ResetForm(
            emailController: _resetEmailController,
            passwordController: _resetPasswordController,
            code: _resetCode,
            passwordVisible: _passwordVisible,
            submitting: auth.submitting,
            errors: _fieldErrors,
            onCodeChanged: (value) => setState(() => _resetCode = value),
            onPasswordVisibilityChanged: () {
              setState(() => _passwordVisible = !_passwordVisible);
            },
            onSendCode: _sendResetCode,
            onSubmit: _submitReset,
            onBackToLogin: () {
              controller.switchView(AuthView.login);
              _clearErrors();
            },
          )
        else
          _LoginRegisterForm(
            view: view,
            identityController: _identityController,
            passwordController: _passwordController,
            usernameController: _usernameController,
            code: _code,
            codeSent: _codeSent,
            passwordVisible: _passwordVisible,
            submitting: auth.submitting,
            errors: _fieldErrors,
            onCodeChanged: (value) => setState(() => _code = value),
            onPasswordVisibilityChanged: () {
              setState(() => _passwordVisible = !_passwordVisible);
            },
            onSendCode: _sendRegisterCode,
            onSubmit: _submitLoginOrRegister,
            onSwitchView: () {
              controller.switchView(
                view == AuthView.login ? AuthView.register : AuthView.login,
              );
              _clearErrors();
            },
            onResetPassword: () {
              _resetEmailController.text =
                  _identityController.text.contains('@')
                  ? _identityController.text.trim().toLowerCase()
                  : '';
              controller.switchView(AuthView.reset);
              _clearErrors();
            },
          ),
        if (widget.showMockControls) ...[
          const SizedBox(height: NutriPawSpacing.lg),
          Material(
            type: MaterialType.transparency,
            child: SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Mock auth'),
              subtitle: const Text(
                'Uses local secure mock tokens until backend auth endpoints land.',
              ),
              value: auth.mockMode,
              onChanged: controller.setMockMode,
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _submitLoginOrRegister() async {
    final auth = ref.read(authControllerProvider);
    final controller = ref.read(authControllerProvider.notifier);
    if (!_validateAuth(auth.view)) {
      return;
    }

    final success = auth.view == AuthView.register
        ? await controller.register(
            username: _usernameController.text.trim(),
            email: _identityController.text.trim().toLowerCase(),
            password: _passwordController.text,
            code: _code,
          )
        : await controller.login(
            identity: _identityController.text.trim(),
            password: _passwordController.text,
          );

    if (!mounted || !success) {
      return;
    }
    NutriToast.show(
      context,
      auth.view == AuthView.register ? 'Account created' : 'Signed in',
      variant: NutriToastVariant.success,
    );
    widget.onSuccess(ref.read(authControllerProvider).target);
  }

  Future<void> _submitReset() async {
    final controller = ref.read(authControllerProvider.notifier);
    if (!_validateReset()) {
      return;
    }

    final success = await controller.resetPassword(
      email: _resetEmailController.text.trim().toLowerCase(),
      code: _resetCode,
      newPassword: _resetPasswordController.text,
    );
    if (!mounted || !success) {
      return;
    }
    NutriToast.show(
      context,
      'Password reset. Sign in with the new password.',
      variant: NutriToastVariant.success,
    );
    _identityController.text = _resetEmailController.text.trim().toLowerCase();
    _passwordController.clear();
    _resetCode = '';
    _resetPasswordController.clear();
    controller.switchView(AuthView.login);
  }

  void _sendRegisterCode() {
    if (_emailError(_identityController.text) case final error?) {
      setState(() => _fieldErrors['identity'] = error);
      return;
    }
    setState(() {
      _codeSent = true;
      _fieldErrors.remove('code');
    });
    NutriToast.show(
      context,
      'Verification code sent',
      variant: NutriToastVariant.info,
      id: 'register-code',
    );
  }

  void _sendResetCode() {
    if (_emailError(_resetEmailController.text) case final error?) {
      setState(() => _fieldErrors['resetEmail'] = error);
      return;
    }
    NutriToast.show(
      context,
      'Reset code sent',
      variant: NutriToastVariant.info,
      id: 'reset-code',
    );
  }

  bool _validateAuth(AuthView view) {
    final errors = <String, String>{};
    final identity = _identityController.text.trim();
    final password = _passwordController.text;

    if (view == AuthView.register) {
      final emailError = _emailError(identity);
      if (emailError != null) {
        errors['identity'] = emailError;
      }
      if (_usernameController.text.trim().length < 3) {
        errors['username'] = 'Use at least 3 characters';
      }
      if (_code.isNotEmpty && !RegExp(r'^\d{6}$').hasMatch(_code)) {
        errors['code'] = 'Use a 6 digit code';
      }
    } else if (identity.isEmpty) {
      errors['identity'] = 'Enter username or email';
    }

    if (password.length < 6) {
      errors['password'] = 'Use at least 6 characters';
    }

    setState(() {
      _error = errors.isEmpty ? null : 'Please check the highlighted fields.';
      _fieldErrors
        ..clear()
        ..addAll(errors);
    });
    return errors.isEmpty;
  }

  bool _validateReset() {
    final errors = <String, String>{};
    final emailError = _emailError(_resetEmailController.text);
    if (emailError != null) {
      errors['resetEmail'] = emailError;
    }
    if (!RegExp(r'^\d{6}$').hasMatch(_resetCode)) {
      errors['resetCode'] = 'Use a 6 digit code';
    }
    if (_resetPasswordController.text.length < 6) {
      errors['resetPassword'] = 'Use at least 6 characters';
    }
    setState(() {
      _error = errors.isEmpty ? null : 'Please check the highlighted fields.';
      _fieldErrors
        ..clear()
        ..addAll(errors);
    });
    return errors.isEmpty;
  }

  String? _emailError(String value) {
    final email = value.trim().toLowerCase();
    if (email.isEmpty) {
      return 'Enter email';
    }
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      return 'Enter a valid email';
    }
    return null;
  }

  void _clearErrors() {
    setState(() {
      _error = null;
      _fieldErrors.clear();
    });
  }

  void _resetTransient() {
    if (!mounted) {
      return;
    }
    setState(() {
      _error = null;
      _fieldErrors.clear();
      _passwordController.clear();
      _usernameController.clear();
      _code = '';
      _resetCode = '';
      _resetPasswordController.clear();
      _codeSent = false;
      _passwordVisible = false;
    });
  }
}

class _LoginRegisterForm extends StatelessWidget {
  const _LoginRegisterForm({
    required this.view,
    required this.identityController,
    required this.passwordController,
    required this.usernameController,
    required this.code,
    required this.codeSent,
    required this.passwordVisible,
    required this.submitting,
    required this.errors,
    required this.onCodeChanged,
    required this.onPasswordVisibilityChanged,
    required this.onSendCode,
    required this.onSubmit,
    required this.onSwitchView,
    required this.onResetPassword,
  });

  final AuthView view;
  final TextEditingController identityController;
  final TextEditingController passwordController;
  final TextEditingController usernameController;
  final String code;
  final bool codeSent;
  final bool passwordVisible;
  final bool submitting;
  final Map<String, String> errors;
  final ValueChanged<String> onCodeChanged;
  final VoidCallback onPasswordVisibilityChanged;
  final VoidCallback onSendCode;
  final VoidCallback onSubmit;
  final VoidCallback onSwitchView;
  final VoidCallback onResetPassword;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (view == AuthView.register) ...[
          NutriTextField(
            controller: usernameController,
            label: 'Username',
            hintText: 'Momo parent',
            prefixIcon: const Icon(Icons.person_rounded),
            errorText: errors['username'],
          ),
          const SizedBox(height: NutriPawSpacing.md),
        ],
        NutriTextField(
          controller: identityController,
          label: view == AuthView.register ? 'Email' : 'Username or email',
          hintText: view == AuthView.register
              ? 'example@email.com'
              : 'momo@example.com',
          prefixIcon: const Icon(Icons.email_rounded),
          keyboardType: view == AuthView.register
              ? TextInputType.emailAddress
              : TextInputType.text,
          errorText: errors['identity'],
        ),
        const SizedBox(height: NutriPawSpacing.md),
        NutriTextField(
          controller: passwordController,
          label: 'Password',
          hintText: 'At least 6 characters',
          prefixIcon: const Icon(Icons.lock_rounded),
          suffixIcon: IconButton(
            tooltip: passwordVisible ? 'Hide password' : 'Show password',
            onPressed: onPasswordVisibilityChanged,
            icon: Icon(
              passwordVisible
                  ? Icons.visibility_off_rounded
                  : Icons.visibility_rounded,
            ),
          ),
          obscureText: !passwordVisible,
          errorText: errors['password'],
        ),
        if (view == AuthView.register) ...[
          const SizedBox(height: NutriPawSpacing.md),
          NutriOtpField(
            label: 'Verification code',
            length: 6,
            value: code,
            onChanged: onCodeChanged,
            helperText: codeSent
                ? 'Code sent to this email.'
                : 'Optional for mock mode.',
            errorText: errors['code'],
          ),
          const SizedBox(height: NutriPawSpacing.sm),
          Align(
            alignment: Alignment.centerLeft,
            child: NutriButton(
              variant: NutriButtonVariant.ghost,
              size: NutriButtonSize.small,
              onPressed: submitting ? null : onSendCode,
              child: Text(codeSent ? 'Resend code' : 'Send code'),
            ),
          ),
        ] else ...[
          const SizedBox(height: NutriPawSpacing.sm),
          Align(
            alignment: Alignment.centerRight,
            child: NutriButton(
              variant: NutriButtonVariant.ghost,
              size: NutriButtonSize.small,
              onPressed: submitting ? null : onResetPassword,
              child: const Text('Forgot password?'),
            ),
          ),
        ],
        const SizedBox(height: NutriPawSpacing.lg),
        NutriButton(
          fullWidth: true,
          isLoading: submitting,
          onPressed: submitting ? null : onSubmit,
          child: Text(view == AuthView.register ? 'Create account' : 'Sign in'),
        ),
        const SizedBox(height: NutriPawSpacing.sm),
        NutriButton(
          fullWidth: true,
          variant: NutriButtonVariant.ghost,
          onPressed: submitting ? null : onSwitchView,
          child: Text(
            view == AuthView.register
                ? 'Already have an account?'
                : 'Create an account',
          ),
        ),
      ],
    );
  }
}

class _ResetForm extends StatelessWidget {
  const _ResetForm({
    required this.emailController,
    required this.passwordController,
    required this.code,
    required this.passwordVisible,
    required this.submitting,
    required this.errors,
    required this.onCodeChanged,
    required this.onPasswordVisibilityChanged,
    required this.onSendCode,
    required this.onSubmit,
    required this.onBackToLogin,
  });

  final TextEditingController emailController;
  final TextEditingController passwordController;
  final String code;
  final bool passwordVisible;
  final bool submitting;
  final Map<String, String> errors;
  final ValueChanged<String> onCodeChanged;
  final VoidCallback onPasswordVisibilityChanged;
  final VoidCallback onSendCode;
  final VoidCallback onSubmit;
  final VoidCallback onBackToLogin;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NutriTextField(
          controller: emailController,
          label: 'Email',
          hintText: 'example@email.com',
          prefixIcon: const Icon(Icons.email_rounded),
          keyboardType: TextInputType.emailAddress,
          errorText: errors['resetEmail'],
        ),
        const SizedBox(height: NutriPawSpacing.md),
        NutriOtpField(
          label: 'Reset code',
          length: 6,
          value: code,
          onChanged: onCodeChanged,
          errorText: errors['resetCode'],
        ),
        const SizedBox(height: NutriPawSpacing.sm),
        Align(
          alignment: Alignment.centerLeft,
          child: NutriButton(
            variant: NutriButtonVariant.ghost,
            size: NutriButtonSize.small,
            onPressed: submitting ? null : onSendCode,
            child: const Text('Send reset code'),
          ),
        ),
        const SizedBox(height: NutriPawSpacing.md),
        NutriTextField(
          controller: passwordController,
          label: 'New password',
          hintText: 'At least 6 characters',
          prefixIcon: const Icon(Icons.lock_rounded),
          suffixIcon: IconButton(
            tooltip: passwordVisible ? 'Hide password' : 'Show password',
            onPressed: onPasswordVisibilityChanged,
            icon: Icon(
              passwordVisible
                  ? Icons.visibility_off_rounded
                  : Icons.visibility_rounded,
            ),
          ),
          obscureText: !passwordVisible,
          errorText: errors['resetPassword'],
        ),
        const SizedBox(height: NutriPawSpacing.lg),
        NutriButton(
          fullWidth: true,
          isLoading: submitting,
          onPressed: submitting ? null : onSubmit,
          child: const Text('Reset password'),
        ),
        const SizedBox(height: NutriPawSpacing.sm),
        NutriButton(
          fullWidth: true,
          variant: NutriButtonVariant.ghost,
          onPressed: submitting ? null : onBackToLogin,
          child: const Text('Back to sign in'),
        ),
      ],
    );
  }
}
