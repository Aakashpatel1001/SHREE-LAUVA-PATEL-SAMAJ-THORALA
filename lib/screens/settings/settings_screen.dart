import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/app_preferences_provider.dart';
import '../admin/admin_login_screen.dart';
import '../contact/contact_screen.dart';
import '../profile/privacy_policy_screen.dart';

/// Settings screen: Language, Notification toggles, Font size controls,
/// Contact, Privacy Policy, App Version & Admin entry.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.firebaseReady,
    this.showAppBar = true,
  });

  final bool firebaseReady;
  final bool showAppBar;

  String _scaleLabel(AppLocalizations l10n, double scale) {
    if (scale <= 0.92) return l10n.fontScaleSmall;
    if (scale <= 1.05) return l10n.fontScaleNormal;
    if (scale <= 1.2) return l10n.fontScaleLarge;
    return l10n.fontScaleExtraLarge;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final appPrefs = context.watch<AppPreferencesProvider>();
    final scales = AppPreferencesProvider.supportedScales;
    final currentIdx = scales.indexOf(appPrefs.fontScale);

    final body = ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // 1. Notification On/Off Options
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.notifications_active_outlined,
                        color: AppColors.secondaryMaroon,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.notificationsSection,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    color: AppColors.secondaryMaroon,
                                  ),
                        ),
                      ),
                    ],
                  ),
                ),
                SwitchListTile(
                  activeThumbColor: AppColors.primarySaffron,
                  title: Text(
                    l10n.allNotifications,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(l10n.allNotificationsSub),
                  value: appPrefs.allNotifications,
                  onChanged: appPrefs.setAllNotifications,
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                SwitchListTile(
                  activeThumbColor: AppColors.primarySaffron,
                  title: Text(l10n.eventNotifications),
                  value: appPrefs.eventNotifications,
                  onChanged: appPrefs.allNotifications
                      ? appPrefs.setEventNotifications
                      : null,
                ),
                SwitchListTile(
                  activeThumbColor: AppColors.primarySaffron,
                  title: Text(l10n.noticeNotifications),
                  value: appPrefs.noticeNotifications,
                  onChanged: appPrefs.allNotifications
                      ? appPrefs.setNoticeNotifications
                      : null,
                ),
                SwitchListTile(
                  activeThumbColor: AppColors.primarySaffron,
                  title: Text(l10n.bookingNotifications),
                  value: appPrefs.bookingNotifications,
                  onChanged: appPrefs.allNotifications
                      ? appPrefs.setBookingNotifications
                      : null,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 6),

        // 3. Font Size Increase / Decrease Controls
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.text_fields_rounded,
                      color: AppColors.secondaryMaroon,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.fontSizeSection,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: AppColors.secondaryMaroon,
                            ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.softTint,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _scaleLabel(l10n, appPrefs.fontScale),
                        style: const TextStyle(
                          color: AppColors.secondaryMaroon,
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed:
                            currentIdx > 0 ? appPrefs.decreaseFontScale : null,
                        icon: const Icon(Icons.remove_rounded),
                        label: const Text('A-'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: currentIdx < scales.length - 1
                            ? appPrefs.increaseFontScale
                            : null,
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('A+'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: scales.map((scale) {
                    final selected = scale == appPrefs.fontScale;
                    return ChoiceChip(
                      label: Text(_scaleLabel(l10n, scale)),
                      selected: selected,
                      selectedColor: AppColors.softTint,
                      onSelected: (_) => appPrefs.setFontScale(scale),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.creamBackground,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderWarm),
                  ),
                  child: Text(
                    l10n.fontPreviewText,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 6),

        // 4. Contact Us & Privacy Policy Shortcuts
        Card(
          child: Column(
            children: [
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                leading: const CircleAvatar(
                  backgroundColor: AppColors.softTint,
                  child: Icon(Icons.call_rounded, color: AppColors.accentGreen),
                ),
                title: Text(
                  l10n.contactUs,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        ContactScreen(firebaseReady: firebaseReady),
                  ),
                ),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                leading: const CircleAvatar(
                  backgroundColor: AppColors.softTint,
                  child: Icon(
                    Icons.privacy_tip_outlined,
                    color: AppColors.secondaryMaroon,
                  ),
                ),
                title: Text(
                  l10n.privacyPolicy,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const PrivacyPolicyScreen(),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 6),

        // 5. Committee Admin Entry
        Card(
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            leading: const CircleAvatar(
              backgroundColor: AppColors.softTint,
              child: Icon(
                Icons.admin_panel_settings_rounded,
                color: AppColors.secondaryMaroon,
              ),
            ),
            title: Text(
              l10n.adminAccess,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            subtitle: Text(l10n.adminLogin),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    AdminLoginScreen(firebaseReady: firebaseReady),
              ),
            ),
          ),
        ),

        const SizedBox(height: 6),

        // 6. About App & Version
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.secondaryMaroon,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.appInfoSection,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: AppColors.secondaryMaroon,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '${l10n.aboutApp}: ${l10n.appTitle}',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  '${l10n.appVersion}: 1.0.0',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textMuted,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.offlineCacheNote,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textMuted,
                      ),
                ),
              ],
            ),
          ),
        ),
      ],
    );

    if (!showAppBar) return body;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: body,
    );
  }
}
