import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/locale_provider.dart';
import '../admin/admin_login_screen.dart';
import '../contact/contact_screen.dart';

/// Screen 11B: Settings — Language toggle, Contact Us, About App, Version & Admin entry.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.firebaseReady,
    this.showAppBar = true,
  });

  final bool firebaseReady;
  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeProvider = context.watch<LocaleProvider>();

    final body = ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // 1. Language Switch Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.translate_rounded,
                      color: AppColors.secondaryMaroon,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      l10n.languageSection,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: AppColors.secondaryMaroon,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                RadioGroup<String>(
                  groupValue: localeProvider.locale.languageCode,
                  onChanged: (value) {
                    if (value != null) localeProvider.setLanguage(value);
                  },
                  child: Column(
                    children: [
                      RadioListTile<String>(
                        value: 'gu',
                        activeColor: AppColors.secondaryMaroon,
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.gujarati),
                      ),
                      RadioListTile<String>(
                        value: 'en',
                        activeColor: AppColors.secondaryMaroon,
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.english),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // 2. Contact Us Shortcut
        Card(
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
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
                builder: (_) => ContactScreen(firebaseReady: firebaseReady),
              ),
            ),
          ),
        ),

        // 3. About App & Version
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
                    Text(
                      l10n.appInfoSection,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: AppColors.secondaryMaroon,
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

        // 4. Committee Admin Entry (wired fully in Step 6)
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
      ],
    );

    if (!showAppBar) return body;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: body,
    );
  }
}
