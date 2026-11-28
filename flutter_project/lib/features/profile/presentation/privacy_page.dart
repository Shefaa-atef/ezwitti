// AI-assisted change: Privacy and data: role-specific privacy choices, clearing on-device history, the privacy policy, and account deletion (through the backend) guarded by a typed confirmation.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/backend/app_backend.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../../auth/domain/models/app_role.dart';
import '../../meal_sponsorships/providers/meal_flow_providers.dart';
import '../providers/profile_providers.dart';
import 'help_pages.dart';
import 'settings_widgets.dart';

class PrivacyPage extends ConsumerWidget {
  const PrivacyPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = l10n(context);
    final profile = ref.watch(profileProvider);
    final vm = ref.read(profileProvider.notifier);
    final role = ref.watch(mealFlowProvider.select((state) => state.role));
    return Scaffold(
      appBar: AppBar(title: Text(s.privacyLabel)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          if (role == AppRole.sponsor || role == AppRole.guest) ...[
            SettingsGroup(
              children: [
                if (role == AppRole.sponsor)
                  SettingsSwitchRow(
                    icon: Icons.visibility_off_outlined,
                    title: s.anonymousGiving,
                    subtitle: s.anonymousGivingHint,
                    value: profile.giveAnonymously,
                    onChanged: vm.setGiveAnonymously,
                  ),
                if (role == AppRole.guest)
                  SettingsSwitchRow(
                    icon: Icons.badge_outlined,
                    title: s.shareFirstName,
                    subtitle: s.shareFirstNameHint,
                    value: profile.shareFirstName,
                    onChanged: vm.setShareFirstName,
                  ),
              ],
            ),
            const SizedBox(height: 16),
          ],
          SettingsGroup(
            children: [
              if (ref.watch(appBackendProvider).canClearHistory)
                SettingsRow(
                  icon: Icons.history,
                  title: s.clearHistory,
                  subtitle: s.clearHistoryHint,
                  onTap: () async {
                    final confirmed = await confirmAction(
                      context,
                      title: s.clearHistory,
                      body: s.clearHistoryHint,
                      confirm: s.clearHistory,
                    );
                    if (!confirmed || !context.mounted) return;
                    await ref.read(appBackendProvider).clearHistory();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(s.historyCleared)));
                  },
                ),
              SettingsRow(
                icon: Icons.privacy_tip_outlined,
                title: s.privacyPolicy,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        LegalPage(title: s.privacyPolicy, body: s.privacyBody),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Container(
            decoration: BoxDecoration(
              color: AppColors.dangerSoft,
              borderRadius: BorderRadius.circular(AppRadii.large),
            ),
            clipBehavior: Clip.antiAlias,
            child: SettingsRow(
              icon: Icons.delete_outline,
              title: s.deleteAccount,
              subtitle: s.deleteAccountHint,
              color: AppColors.danger,
              onTap: () => showDeleteAccountSheet(context, ref),
            ),
          ),
        ],
      ),
    );
  }
}

/// Asks for a typed confirmation, then deletes the stored profile, ends the
/// session and returns to onboarding.
Future<void> showDeleteAccountSheet(BuildContext context, WidgetRef ref) async {
  final deleted = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.paper,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadii.large + 6),
      ),
    ),
    builder: (_) => const _DeleteAccountSheet(),
  );
  if (deleted != true || !context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  final message = l10n(context).accountDeleted;
  try {
    await ref.read(appBackendProvider).deleteAccount();
  } catch (error) {
    if (context.mounted) showAppError(context, error);
    return;
  }
  HapticFeedback.heavyImpact();
  if (context.mounted) {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }
  messenger.showSnackBar(SnackBar(content: Text(message)));
}

class _DeleteAccountSheet extends StatefulWidget {
  const _DeleteAccountSheet();
  @override
  State<_DeleteAccountSheet> createState() => _DeleteAccountSheetState();
}

class _DeleteAccountSheetState extends State<_DeleteAccountSheet> {
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = l10n(context);
    final word = s.deleteConfirmWord;
    final matches = _confirm.text.trim().toUpperCase() == word.toUpperCase();
    return Padding(
      padding: EdgeInsets.fromLTRB(
        22,
        12,
        22,
        MediaQuery.viewInsetsOf(context).bottom +
            MediaQuery.paddingOf(context).bottom +
            20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.line,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.dangerSoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.delete_outline,
              color: AppColors.danger,
              size: 28,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            s.deleteAccountTitle,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            s.deleteAccountBody,
            style: const TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _confirm,
            autocorrect: false,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(labelText: s.deleteConfirmPrompt(word)),
          ),
          const SizedBox(height: 18),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              disabledBackgroundColor: AppColors.dangerSoft,
              disabledForegroundColor: const Color(0xFFD9A19C),
            ),
            onPressed: matches ? () => Navigator.pop(context, true) : null,
            child: Text(s.deleteAccount),
          ),
          const SizedBox(height: 6),
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
        ],
      ),
    );
  }
}
