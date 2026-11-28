// AI-assisted change: Email sign-up and log-in shown after choosing an account type. Live mode uses Supabase Auth and the API; on-device mode saves the details locally. Phone is optional.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show Supabase;

import '../../../app/backend/app_backend.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../../profile/presentation/help_pages.dart';
import '../../profile/providers/profile_providers.dart';
import '../domain/models/app_role.dart';

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// In live mode Supabase Auth owns the password. On-device the password is
/// only checked by the form and never stored.
class AuthPage extends ConsumerStatefulWidget {
  const AuthPage({super.key, required this.role});
  final AppRole role;
  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage> {
  final _form = GlobalKey<FormState>();
  late final _profile = ref.read(profileProvider);
  late final _name = TextEditingController(text: _profile.name);
  late final _phone = TextEditingController(text: _profile.phone);
  late final _email = TextEditingController(text: _profile.email);
  final _password = TextEditingController();
  // Someone who already has an account on this device logs in.
  late var _signUp = _profile.email.isEmpty;
  var _obscure = true;
  var _agreed = false;
  var _showTermsError = false;
  var _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    final valid = _form.currentState!.validate();
    setState(() => _showTermsError = _signUp && !_agreed);
    if (!valid || (_signUp && !_agreed)) {
      HapticFeedback.heavyImpact();
      return;
    }
    setState(() => _busy = true);
    final backend = ref.read(appBackendProvider);
    try {
      if (_signUp) {
        await backend.signUp(
          role: widget.role,
          name: _name.text,
          email: _email.text,
          phone: _phone.text,
          password: _password.text,
        );
      } else {
        await backend.signIn(
          role: widget.role,
          email: _email.text,
          password: _password.text,
        );
      }
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (error) {
      if (mounted) showAppError(context, error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _forgotPassword() async {
    final email = _email.text.trim();
    if (!_emailPattern.hasMatch(email)) {
      _form.currentState!.validate();
      return;
    }
    final s = l10n(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await Supabase.instance.client.auth.resetPasswordForEmail(email);
      messenger.showSnackBar(SnackBar(content: Text(s.resetEmailSent)));
    } catch (error) {
      if (mounted) showAppError(context, error);
    }
  }

  void _openLegal(String title, String body) => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => LegalPage(title: title, body: body),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final s = l10n(context);
    final role = roleName(context, widget.role);
    final duration = AppMotion.of(context, AppMotion.base);
    final live = ref.watch(appBackendProvider).live;

    Widget reveal(bool visible, Widget child) => MotionSize(
      duration: duration,
      child: visible ? child : const SizedBox(width: double.infinity),
    );

    final email = TextFormField(
      controller: _email,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      textDirection: TextDirection.ltr,
      autocorrect: false,
      autofillHints: const [AutofillHints.email],
      decoration: InputDecoration(
        labelText: s.emailAddress,
        prefixIcon: const Icon(Icons.mail_outline),
      ),
      validator: (value) => _emailPattern.hasMatch((value ?? '').trim())
          ? null
          : s.validation_invalidEmail,
    );
    final phone = TextFormField(
      controller: _phone,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.next,
      textDirection: TextDirection.ltr,
      autofillHints: const [AutofillHints.telephoneNumber],
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ]'))],
      decoration: InputDecoration(
        labelText: s.phoneNumber,
        helperText: s.optionalLabel,
        prefixIcon: const Icon(Icons.phone_outlined),
      ),
      validator: (value) {
        final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
        if (digits.isEmpty) return null;
        return digits.length < 7 || digits.length > 15
            ? s.validation_invalidPhone
            : null;
      },
    );
    final password = TextFormField(
      controller: _password,
      obscureText: _obscure,
      textInputAction: TextInputAction.done,
      autofillHints: [
        _signUp ? AutofillHints.newPassword : AutofillHints.password,
      ],
      onFieldSubmitted: (_) => _submit(),
      decoration: InputDecoration(
        labelText: s.auth_password,
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          tooltip: _obscure ? s.showPassword : s.hidePassword,
          icon: Icon(
            _obscure
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
          ),
          onPressed: () => setState(() => _obscure = !_obscure),
        ),
      ),
      validator: (value) {
        if ((value ?? '').isEmpty) return s.validation_passwordEmpty;
        return _signUp && value!.length < 8 ? s.passwordTooShort : null;
      },
    );

    return Scaffold(
      appBar: AppBar(),
      body: AutofillGroup(
        child: Form(
          key: _form,
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(22, 0, 22, 32),
            children: [
              Center(child: RoleBadgeAvatar(role: widget.role, size: 96)),
              const SizedBox(height: 18),
              AnimatedSwitcher(
                duration: duration,
                child: Column(
                  key: ValueKey(_signUp),
                  children: [
                    Text(
                      _signUp ? s.signUpTitle(role) : s.logInTitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _signUp ? s.signUpSubtitle : s.logInSubtitle(role),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              reveal(
                _signUp,
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: TextFormField(
                    controller: _name,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.words,
                    autofillHints: const [AutofillHints.name],
                    decoration: InputDecoration(
                      labelText: s.fullName,
                      prefixIcon: const Icon(Icons.person_outline),
                    ),
                    validator: (value) =>
                        _signUp && (value ?? '').trim().isEmpty
                        ? s.nameRequired
                        : null,
                  ),
                ),
              ),
              email,
              reveal(
                _signUp,
                Padding(padding: const EdgeInsets.only(top: 14), child: phone),
              ),
              const SizedBox(height: 14),
              password,
              reveal(
                !_signUp && live,
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    onPressed: _forgotPassword,
                    child: Text(s.auth_forgotPassword),
                  ),
                ),
              ),
              reveal(
                _signUp,
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Checkbox(
                            value: _agreed,
                            onChanged: (value) => setState(() {
                              _agreed = value ?? false;
                              if (_agreed) _showTermsError = false;
                            }),
                          ),
                          Expanded(
                            child: Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text('${s.agreePrefix} '),
                                _Link(
                                  text: s.termsOfUse,
                                  onTap: () =>
                                      _openLegal(s.termsOfUse, s.termsBody),
                                ),
                                Text(' ${s.andLabel} '),
                                _Link(
                                  text: s.privacyPolicy,
                                  onTap: () => _openLegal(
                                    s.privacyPolicy,
                                    s.privacyBody,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (_showTermsError)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(start: 14),
                          child: Text(
                            s.termsRequired,
                            style: const TextStyle(
                              color: AppColors.danger,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _busy ? null : _submit,
                child: _busy
                    ? const SizedBox.square(
                        dimension: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: AppColors.paper,
                        ),
                      )
                    : Text(_signUp ? s.auth_signUp : s.auth_signIn),
              ),
              const SizedBox(height: 10),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    _signUp ? s.haveAccount : s.noAccount,
                    style: const TextStyle(color: AppColors.muted),
                  ),
                  TextButton(
                    onPressed: () => setState(() {
                      _signUp = !_signUp;
                      _showTermsError = false;
                    }),
                    child: Text(_signUp ? s.auth_signIn : s.auth_signUp),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Link extends StatelessWidget {
  const _Link({required this.text, required this.onTap});
  final String text;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    link: true,
    child: GestureDetector(
      onTap: onTap,
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          decoration: TextDecoration.underline,
        ),
      ),
    ),
  );
}
