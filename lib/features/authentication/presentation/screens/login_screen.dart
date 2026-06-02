import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:formz/formz.dart';
import 'package:go_router/go_router.dart';
import 'package:prolab/core/services/audio_service.dart';
import 'package:prolab/features/authentication/data/repositories/auth_repository.dart';
import 'package:prolab/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:prolab/features/authentication/presentation/bloc/auth_state.dart';
import 'package:prolab/features/authentication/presentation/login/bloc/login_cubit.dart';
import 'package:prolab/features/authentication/presentation/login/bloc/login_state.dart';
import 'package:prolab/presentation/widgets/background_wrapper.dart';
import 'package:prolab/presentation/widgets/glassmorphic_card.dart';
import 'package:prolab/presentation/widgets/language_picker_widget.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LoginCubit(context.read<AuthRepository>()),
      child: const BackgroundWrapper(
        child: LoginForm(),
      ),
    );
  }
}

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  bool _termsAccepted = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return MultiBlocListener(
      listeners: [
        BlocListener<LoginCubit, LoginState>(
          listener: (context, state) {
            if (state.status.isFailure) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(state.errorMessage ?? 'error_generic').tr(),
                    backgroundColor: Colors.red,
                  ),
                );
            }
          },
        ),
        BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state.status == AuthStatus.authenticated) {
              Future.delayed(const Duration(milliseconds: 100), () {
                if (context.mounted) context.go('/home');
              });
            }
          },
        ),
      ],
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              const Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: EdgeInsets.only(top: 8.0, right: 16.0),
                  child: LanguagePickerWidget(),
                ),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: GlassmorphicCard(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.insights,
                            size: 60,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'welcome_title'.tr(),
                            textAlign: TextAlign.center,
                            style: textTheme.headlineLarge?.copyWith(
                                color: colorScheme.onSurface, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'welcome_subtitle'.tr(),
                            textAlign: TextAlign.center,
                            style: textTheme.titleMedium
                                ?.copyWith(color: colorScheme.onSurface.withOpacity(0.8)),
                          ),
                          const SizedBox(height: 32),
                          _EmailInput(),
                          const SizedBox(height: 16),
                          _PasswordInput(),
                          _ForgotPasswordButton(),
                          _TermsCheckbox(
                            value: _termsAccepted,
                            onChanged: (value) {
                              setState(() {
                                _termsAccepted = value ?? false;
                              });
                            },
                          ),
                          const SizedBox(height: 16),
                          _LoginButton(isEnabled: _termsAccepted),
                          const SizedBox(height: 16),
                          const _OrDivider(),
                          const SizedBox(height: 16),

                          if (Theme.of(context).platform == TargetPlatform.iOS) ...[
                            _AppleLoginButton(isEnabled: _termsAccepted),
                            const SizedBox(height: 12),
                          ],

                          _GoogleLoginButton(isEnabled: _termsAccepted),
                          const SizedBox(height: 24),
                          _SignUpPrompt(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmailInput extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return TextFormField(
      onChanged: (email) => context.read<LoginCubit>().emailChanged(email),
      style: TextStyle(color: theme.colorScheme.onSurface),
      decoration: InputDecoration(
        labelText: 'login_email_hint'.tr(),
        labelStyle: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.7)),
        filled: true,
        fillColor: isDarkMode ? Colors.black.withOpacity(0.2) : Colors.white.withOpacity(0.5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: theme.colorScheme.primary, width: 1.5),
        ),
      ),
      keyboardType: TextInputType.emailAddress,
    );
  }
}

class _PasswordInput extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return TextFormField(
      onChanged: (password) =>
          context.read<LoginCubit>().passwordChanged(password),
      style: TextStyle(color: theme.colorScheme.onSurface),
      obscureText: true,
      decoration: InputDecoration(
        labelText: 'login_password_hint'.tr(),
        labelStyle: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.7)),
        filled: true,
        fillColor: isDarkMode ? Colors.black.withOpacity(0.2) : Colors.white.withOpacity(0.5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: theme.colorScheme.primary, width: 1.5),
        ),
      ),
    );
  }
}

class _ForgotPasswordButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton(
        onPressed: () => context.push('/forgot_password'),
        child: Text(
          'forgot_password_prompt'.tr(),
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8)),
        ),
      ),
    );
  }
}

class _TermsCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool?> onChanged;
  const _TermsCheckbox({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final linkStyle = TextStyle(
        color: theme.colorScheme.primary,
        decoration: TextDecoration.underline,
        fontWeight: FontWeight.bold);

    return CheckboxListTile(
      value: value,
      onChanged: onChanged,
      title: RichText(
        text: TextSpan(
          style: theme.textTheme.bodySmall
              ?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.7)),
          children: <InlineSpan>[
            TextSpan(text: 'terms_and_policy_prompt'.tr().split('{terms}')[0]),
            TextSpan(
              text: 'terms_of_use'.tr(),
              style: linkStyle,
              recognizer: TapGestureRecognizer()
                ..onTap = () => context.push('/legal/terms'),
            ),
            const TextSpan(text: ' & '),
            TextSpan(
              text: 'privacy_policy'.tr(),
              style: linkStyle,
              recognizer: TapGestureRecognizer()
                ..onTap = () => context.push('/legal/privacy'),
            ),
            if ('terms_and_policy_prompt'.tr().split('{policy}').length > 1)
              TextSpan(
                  text: 'terms_and_policy_prompt'.tr().split('{policy}')[1]),
          ],
        ),
      ),
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: EdgeInsets.zero,
      dense: true,
      activeColor: theme.primaryColor,
      checkColor: theme.colorScheme.onPrimary,
    );
  }
}

class _LoginButton extends StatelessWidget {
  final bool isEnabled;
  const _LoginButton({required this.isEnabled});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LoginCubit, LoginState>(
      builder: (context, state) {
        return state.status.isInProgress
            ? const Center(child: CircularProgressIndicator())
            : ElevatedButton(
          onPressed: isEnabled
              ? () {
            AudioService.play(SoundEffect.buttonClick);
            context.read<LoginCubit>().logInWithCredentials();
          }
              : null,
          child: Text('login_button'.tr()),
        );
      },
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(child: Divider(color: theme.dividerColor.withOpacity(0.3))),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text('login_or_divider'.tr(),
              style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.8))),
        ),
        Expanded(child: Divider(color: theme.dividerColor.withOpacity(0.3))),
      ],
    );
  }
}

class _GoogleLoginButton extends StatelessWidget {
  final bool isEnabled;
  const _GoogleLoginButton({required this.isEnabled});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return OutlinedButton.icon(
      onPressed: isEnabled ? () {
        AudioService.play(SoundEffect.buttonClick);
        context.read<LoginCubit>().logInWithGoogle();
      } : null,
      icon:
      Image.asset('assets/images/google_logo.png', height: 24, width: 24),
      label: Text('login_with_google'.tr(),
          style: TextStyle(color: theme.colorScheme.onSurface, fontWeight: FontWeight.bold)),
      style: OutlinedButton.styleFrom(
        backgroundColor: isDarkMode ? Colors.black.withOpacity(0.1) : Colors.white.withOpacity(0.3),
        padding: const EdgeInsets.symmetric(vertical: 14),
        side: BorderSide(color: theme.colorScheme.onSurface.withOpacity(0.3)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        disabledForegroundColor: Colors.grey,
      ),
    );
  }
}

class _AppleLoginButton extends StatelessWidget {
  final bool isEnabled;
  const _AppleLoginButton({required this.isEnabled});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: isEnabled
            ? () {
          AudioService.play(SoundEffect.buttonClick);
          context.read<LoginCubit>().logInWithApple();
        }
            : null,
        icon: const Icon(Icons.apple, size: 28, color: Colors.white),
        label: Text(
          "login_with_apple".tr(),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
    );
  }
}

class _SignUpPrompt extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        text: 'login_signup_prompt'.tr(),
        style: theme.textTheme.bodyMedium
            ?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.8)),
        children: [
          const TextSpan(text: ' '),
          TextSpan(
            text: 'login_signup_button'.tr(),
            style: TextStyle(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
            recognizer: TapGestureRecognizer()
              ..onTap = () => context.push('/signup'),
          ),
        ],
      ),
    );
  }
}