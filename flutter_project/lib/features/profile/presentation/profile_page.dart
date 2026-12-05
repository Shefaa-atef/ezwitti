// AI-assisted change: Complete profile with role-specific figures; restaurant figures follow the restaurant ID in the staff profile. Removes ?? 1 fallbacks so an unlinked restaurant profile shows 0 instead of branch 1's stats.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/backend/app_backend.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/brand_assets.dart';
import '../../../l10n/language_vm/language_providers.dart';
import '../../../shared/widgets/app_widgets.dart';
import '../../auth/domain/models/app_role.dart';
import '../../history/presentation/history_page.dart';
import '../../meal_sponsorships/domain/models/meal_code.dart';
import '../../meal_sponsorships/providers/meal_flow_providers.dart';
import '../providers/profile_providers.dart';
import 'help_pages.dart';
import 'notifications_page.dart';
import 'personal_info_page.dart';
import 'privacy_page.dart';
import 'settings_widgets.dart';

/// Matches `version` in pubspec.yaml.
const appVersion = '0.1.0';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  void _push(BuildContext context, Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = l10n(context);
    final state = ref.watch(mealFlowProvider);
    final profile = ref.watch(profileProvider);
    final role = state.role;
    // After log out or deletion the shell fades out for a moment with no
    // role; render nothing rather than stale or missing data.
    if (role == null) return const SizedBox.shrink();
    final repository = ref.watch(restaurantRepositoryProvider);
    final sponsored = state.history.where(
      (e) => e.purpose == CodePurpose.sponsorship,
    );
    final redeemed = state.history.where(
      (e) => e.purpose == CodePurpose.redemption,
    );
    final stats = switch (role) {
      AppRole.sponsor => [
        (
          number(context, sponsored.fold<int>(0, (a, e) => a + e.quantity)),
          s.statInvited,
        ),
        (
          // Branches are paid in different currencies, so total each apart.
          moneyTotals(context, [
            for (final e in sponsored)
              (
                e.quantity * repository.find(e.restaurantId).price,
                repository.find(e.restaurantId).currency,
              ),
          ]),
          s.totalLabel,
        ),
      ],
      AppRole.guest => [
        (number(context, redeemed.length), s.statReceived),
        (number(context, state.allowance), s.mealsLeftLabel),
      ],
      AppRole.restaurant => [
        (
          number(
            context,
            redeemed
                .where((e) => profile.restaurantId != null && e.restaurantId == profile.restaurantId)
                .fold<int>(0, (a, e) => a + e.quantity),
          ),
          s.statServed,
        ),
        (number(context, profile.restaurantId != null ? (state.inventory[profile.restaurantId] ?? 0) : 0), s.restaurantBalance),
      ],
    };
    final contact = [
      profile.phone,
      profile.email,
    ].where((v) => v.isNotEmpty).join(' · ');

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 36),
      children: [
        Semantics(
          button: true,
          child: Pressable(
            onTap: () => _push(context, const PersonalInfoPage()),
            scale: .985,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: RolePalette.of(role).soft,
                borderRadius: BorderRadius.circular(AppRadii.large + 6),
              ),
              child: Row(
                children: [
                  RoleBadgeAvatar(
                    role: role,
                    size: 84,
                    background: AppColors.paper,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.name.isEmpty ? s.addYourName : profile.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: profile.name.isEmpty ? 20 : 24,
                            height: 1.2,
                            fontWeight: FontWeight.w800,
                            color: profile.name.isEmpty
                                ? AppColors.muted
                                : AppColors.ink,
                          ),
                        ),
                        if (contact.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            contact,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textDirection: TextDirection.ltr,
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontSize: 13.5,
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: RolePalette.of(role).accent,
                            borderRadius: BorderRadius.circular(
                              AppRadii.small + 4,
                            ),
                          ),
                          child: Text(
                            roleName(context, role),
                            style: const TextStyle(
                              color: AppColors.paper,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.faint),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        StatBand(stats: stats),
        SettingsTitle(s.accountSection),
        SettingsGroup(
          children: [
            SettingsRow(
              icon: Icons.person_outline,
              title: s.personalInfo,
              onTap: () => _push(context, const PersonalInfoPage()),
            ),
            SettingsRow(
              icon: Icons.notifications_none,
              title: s.notificationsLabel,
              onTap: () => _push(context, const NotificationsPage()),
            ),
            SettingsRow(
              icon: Icons.shield_outlined,
              title: s.privacyLabel,
              onTap: () => _push(context, const PrivacyPage()),
            ),
            SettingsRow(
              icon: Icons.language,
              title: s.languageLabel,
              trailing: _LanguageSwitch(
                value: language(context),
                onChanged: (value) =>
                    ref.read(languageVmProvider).changeLanguage(value),
              ),
            ),
            if (role == AppRole.guest)
              SettingsRow(
                icon: Icons.receipt_long_outlined,
                title: s.historyLabel,
                onTap: () => _push(
                  context,
                  Scaffold(
                    appBar: AppBar(title: Text(s.historyLabel)),
                    body: const HistoryPage(),
                  ),
                ),
              ),
          ],
        ),
        SettingsTitle(s.supportLabel),
        SettingsGroup(
          children: [
            SettingsRow(
              icon: Icons.help_outline,
              title: s.helpFaq,
              onTap: () => _push(context, const HelpPage()),
            ),
            SettingsRow(
              icon: Icons.description_outlined,
              title: s.termsOfUse,
              onTap: () => _push(
                context,
                LegalPage(title: s.termsOfUse, body: s.termsBody),
              ),
            ),
            SettingsRow(
              icon: Icons.privacy_tip_outlined,
              title: s.privacyPolicy,
              onTap: () => _push(
                context,
                LegalPage(title: s.privacyPolicy, body: s.privacyBody),
              ),
            ),
            SettingsRow(
              icon: Icons.info_outline,
              title: s.aboutApp,
              trailing: Text(
                appVersion,
                style: const TextStyle(color: AppColors.muted),
              ),
              onTap: () => _push(context, const AboutPage()),
            ),
          ],
        ),
        SettingsTitle(s.changeRole),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, option) in AppRole.values.indexed) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: _RoleTile(
                  role: option,
                  current: option == role,
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    ref.read(appBackendProvider).switchRole(option).catchError((
                      Object error,
                    ) {
                      if (context.mounted) showAppError(context, error);
                    });
                  },
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 28),
        OutlinedButton.icon(
          icon: const Icon(Icons.logout),
          label: Text(s.logOut),
          onPressed: () async {
            final confirmed = await confirmAction(
              context,
              title: s.logOutTitle,
              body: s.logOutBody,
              confirm: s.logOut,
            );
            if (confirmed) await ref.read(appBackendProvider).signOut();
          },
        ),
        const SizedBox(height: 8),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: AppColors.danger),
          onPressed: () => showDeleteAccountSheet(context, ref),
          child: Text(s.deleteAccount),
        ),
      ],
    );
  }
}

/// Two-segment Arabic / English switch.
class _LanguageSwitch extends StatelessWidget {
  const _LanguageSwitch({required this.value, required this.onChanged});
  final String value;
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.of(context, AppMotion.quick);
    Widget segment(String code, String label) {
      final on = value == code;
      return Semantics(
        button: true,
        selected: on,
        child: GestureDetector(
          onTap: () {
            if (!on) {
              HapticFeedback.selectionClick();
              onChanged(code);
            }
          },
          child: AnimatedContainer(
            duration: duration,
            constraints: const BoxConstraints(minHeight: 36, minWidth: 60),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: on ? AppColors.ink : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadii.medium - 4),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: on ? AppColors.paper : AppColors.ink,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(AppRadii.medium),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [segment('ar', 'العربية'), segment('en', 'English')],
      ),
    );
  }
}

class _RoleTile extends StatelessWidget {
  const _RoleTile({
    required this.role,
    required this.current,
    required this.onTap,
  });
  final AppRole role;
  final bool current;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: current,
    child: Pressable(
      onTap: current ? null : onTap,
      child: AnimatedContainer(
        duration: AppMotion.of(context, AppMotion.quick),
        padding: const EdgeInsets.fromLTRB(8, 14, 8, 12),
        decoration: BoxDecoration(
          color: current ? AppColors.paper : AppColors.mist,
          borderRadius: BorderRadius.circular(AppRadii.large),
          border: Border.all(
            color: current ? AppColors.ink : AppColors.mist,
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                RoleAvatar(role: role, size: 60, background: AppColors.paper),
                if (current)
                  PositionedDirectional(
                    bottom: -2,
                    end: -2,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: RolePalette.of(role).accent,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.paper, width: 2),
                      ),
                      child: const Icon(
                        Icons.check,
                        size: 13,
                        color: AppColors.paper,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              roleName(context, role),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: current ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
