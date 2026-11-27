// AI-assisted change: Notification choices saved on the device through the profile view model.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/app_widgets.dart';
import '../providers/profile_providers.dart';
import 'settings_widgets.dart';

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = l10n(context);
    final profile = ref.watch(profileProvider);
    final vm = ref.read(profileProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(s.notificationsLabel)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          SettingsGroup(
            children: [
              SettingsSwitchRow(
                icon: Icons.timer_outlined,
                title: s.notifyCodes,
                subtitle: s.notifyCodesHint,
                value: profile.notifyCodes,
                onChanged: vm.setNotifyCodes,
              ),
              SettingsSwitchRow(
                icon: Icons.check_circle_outline,
                title: s.notifyActivity,
                subtitle: s.notifyActivityHint,
                value: profile.notifyActivity,
                onChanged: vm.setNotifyActivity,
              ),
              SettingsSwitchRow(
                icon: Icons.storefront_outlined,
                title: s.notifyNearby,
                subtitle: s.notifyNearbyHint,
                value: profile.notifyNearby,
                onChanged: vm.setNotifyNearby,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
