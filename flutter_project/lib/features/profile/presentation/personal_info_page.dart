// AI-assisted change: Form for name, phone and email with validation; saving goes through the profile view model and, in live mode, the API.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../providers/profile_providers.dart';

class PersonalInfoPage extends ConsumerStatefulWidget {
  const PersonalInfoPage({super.key});
  @override
  ConsumerState<PersonalInfoPage> createState() => _PersonalInfoPageState();
}

class _PersonalInfoPageState extends ConsumerState<PersonalInfoPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: ref.read(profileProvider).name,
  );
  late final _phone = TextEditingController(
    text: ref.read(profileProvider).phone,
  );
  late final _email = TextEditingController(
    text: ref.read(profileProvider).email,
  );
  var _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) {
      HapticFeedback.heavyImpact();
      return;
    }
    setState(() => _saving = true);
    try {
      await ref
          .read(profileProvider.notifier)
          .saveDetails(
            name: _name.text,
            phone: _phone.text,
            email: _email.text,
          );
    } catch (error) {
      if (mounted) {
        setState(() => _saving = false);
        showAppError(context, error);
      }
      return;
    }
    if (!mounted) return;
    HapticFeedback.mediumImpact();
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger.showSnackBar(SnackBar(content: Text(l10n(context).changesSaved)));
  }

  @override
  Widget build(BuildContext context) {
    final s = l10n(context);
    InputDecoration field(
      String label,
      IconData icon, {
      bool optional = false,
    }) => InputDecoration(
      labelText: label,
      helperText: optional ? s.optionalLabel : null,
      prefixIcon: Icon(icon),
    );
    return Scaffold(
      appBar: AppBar(title: Text(s.personalInfo)),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            TextFormField(
              controller: _name,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.name],
              decoration: field(s.fullName, Icons.person_outline),
              validator: (value) =>
                  (value ?? '').trim().isEmpty ? s.nameRequired : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              textDirection: TextDirection.ltr,
              autofillHints: const [AutofillHints.telephoneNumber],
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ]')),
              ],
              decoration: field(
                s.phoneNumber,
                Icons.phone_outlined,
                optional: true,
              ),
              validator: (value) {
                final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
                if (digits.isEmpty) return null;
                return digits.length < 7 || digits.length > 15
                    ? s.validation_invalidPhone
                    : null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              textDirection: TextDirection.ltr,
              autofillHints: const [AutofillHints.email],
              decoration: field(
                s.emailAddress,
                Icons.mail_outline,
                optional: true,
              ),
              onFieldSubmitted: (_) => _save(),
              validator: (value) {
                final text = (value ?? '').trim();
                if (text.isEmpty) return null;
                return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text)
                    ? null
                    : s.validation_invalidEmail;
              },
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox.square(
                      dimension: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: AppColors.paper,
                      ),
                    )
                  : Text(s.saveChanges),
            ),
          ],
        ),
      ),
    );
  }
}
