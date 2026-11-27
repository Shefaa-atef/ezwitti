// AI-assisted change: Sign-up and log-in screen shown after choosing an account type; it saves contact details to the local profile and then enters the app.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../../meal_sponsorships/providers/meal_flow_providers.dart';
import '../../profile/presentation/help_pages.dart';
import '../../profile/providers/profile_providers.dart';
import '../domain/models/app_role.dart';

/// Accounts are not connected to a server yet. The form validates what a
/// real sign-up needs and stores name, phone and email in the on-device
/// profile. The password is checked for length only and is never stored;
/// Supabase Auth will own credentials when the backend is connected.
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
  // Someone who already has a profile on this device logs in.
  late var _signUp = _profile.phone.isEmpty;
  var _obscure = true;
  var _agreed = false;
  var _showTermsError = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final valid = _form.currentState!.validate();
    setState(() => _showTermsError = _signUp && !_agreed);
    if (!valid || (_signUp && !_agreed)) {
      HapticFeedback.heavyImpact();
      return;
    }
    final profile = ref.read(profileProvider.notifier);
    if (_signUp) {
      await profile.saveDetails(
        name: _name.text,
        phone: _phone.text,
        email: _email.text,
      );
    } else if (_profile.phone.isEmpty) {
      await profile.saveDetails(
        name: _profile.name,
        phone: _phone.text,
        email: _profile.email,
      );
    }
    if (!mounted) return;
    HapticFeedback.mediumImpact();
    ref.read(mealFlowProvider.notifier).chooseRole(widget.role);
    Navigator.of(context).popUntil((route) => route.isFirst);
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

    String? phoneRule(String? value) {
      final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
      if (digits.isEmpty) return s.validation_invalidPhone;
      return digits.length < 7 || digits.length > 15
          ? s.validation_invalidPhone
          : null;
    }

    final phone = TextFormField(
      controller: _phone,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.next,
      textDirection: TextDirection.ltr,
      autofillHints: const [AutofillHints.telephoneNumber],
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ]'))],
      decoration: InputDecoration(
        labelText: s.phoneNumber,
        prefixIcon: const Icon(Icons.phone_outlined),
      ),
      validator: phoneRule,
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
              MotionSize(
                duration: duration,
                child: _signUp
                    ? Column(
                        children: [
                          TextFormField(
                            controller: _name,
                            textInputAction: TextInputAction.next,
                            textCapitalization: TextCapitalization.words,
                            autofillHints: const [AutofillHints.name],
                            decoration: InputDecoration(
                              labelText: s.fullName,
                              prefixIcon: const Icon(Icons.person_outline),
                            ),
                            validator: (value) => (value ?? '').trim().isEmpty
                                ? s.nameRequired
                                : null,
                          ),
                          const SizedBox(height: 14),
                        ],
                      )
                    : const SizedBox(width: double.infinity),
              ),
              phone,
              MotionSize(
                duration: duration,
                child: _signUp
                    ? Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: TextFormField(
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          textDirection: TextDirection.ltr,
                          autofillHints: const [AutofillHints.email],
                          decoration: InputDecoration(
                            labelText: s.emailAddress,
                            helperText: s.optionalLabel,
                            prefixIcon: const Icon(Icons.mail_outline),
                          ),
                          validator: (value) {
                            final text = (value ?? '').trim();
                            if (text.isEmpty) return null;
                            return RegExp(
                                  r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                                ).hasMatch(text)
                                ? null
                                : s.validation_invalidEmail;
                          },
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
              const SizedBox(height: 14),
              password,
              MotionSize(
                duration: duration,
                child: _signUp
                    ? Padding(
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
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text('${s.agreePrefix} '),
                                      _Link(
                                        text: s.termsOfUse,
                                        onTap: () => _openLegal(
                                          s.termsOfUse,
                                          s.termsBody,
                                        ),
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
                                padding: const EdgeInsetsDirectional.only(
                                  start: 14,
                                ),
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
                      )
                    : const SizedBox(width: double.infinity),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _submit,
                child: Text(_signUp ? s.auth_signUp : s.auth_signIn),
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
