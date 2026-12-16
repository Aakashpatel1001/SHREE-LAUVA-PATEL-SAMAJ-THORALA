import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/launch_helper.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/app_preferences_provider.dart';
import '../../providers/locale_provider.dart';
import '../../widgets/samaj_network_image.dart';
import '../about/about_samaj_screen.dart';
import '../admin/admin_login_screen.dart';
import '../contact/contact_screen.dart';
import '../finance/finance_screen.dart';
import '../gallery/gallery_screen.dart';
import '../notices/notices_screen.dart';
import '../settings/settings_screen.dart';
import '../team/team_screen.dart';
import 'family_members_screen.dart';
import 'my_bookings_screen.dart';
import 'privacy_policy_screen.dart';

/// Profile & Settings hub:
/// 1. User Full Profile Card (Photo, Full Name, Mobile, Village, Blood Group, Email)
/// 2. My Bookings & Family Members
/// 3. Samaj Sections (About, Committee, Gallery, Income & Expense, Notices, Contact)
/// 4. Preferences (Language Switch & Settings for Notifications / Font Size)
/// 5. Share App, Rate App, Privacy Policy, Committee Admin & App Version
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.firebaseReady,
    this.showAppBar = true,
  });

  final bool firebaseReady;
  final bool showAppBar;

  static const List<String> _bloodGroups = <String>[
    '',
    'A+',
    'A-',
    'B+',
    'B-',
    'O+',
    'O-',
    'AB+',
    'AB-',
  ];

  Future<void> _showEditProfileSheet(
    BuildContext context,
    AppLocalizations l10n,
    UserProfileData current,
  ) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: current.fullName);
    final mobileCtrl = TextEditingController(text: current.mobile);
    final villageCtrl = TextEditingController(text: current.village);
    final emailCtrl = TextEditingController(text: current.email);
    final photoCtrl = TextEditingController(text: current.photoUrl);
    var bloodGroup = current.bloodGroup;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            MediaQuery.viewInsetsOf(ctx).bottom + 24,
          ),
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.borderWarm,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    l10n.editProfile,
                    style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                          color: AppColors.secondaryMaroon,
                        ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: photoCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.photoUrlOptional,
                      prefixIcon: const Icon(Icons.image_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.fullName,
                      prefixIcon: const Icon(Icons.person_outline_rounded),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? l10n.requiredField
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: mobileCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: l10n.mobileNumber,
                      prefixIcon: const Icon(Icons.phone_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? l10n.requiredField
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: villageCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.villageName,
                      prefixIcon: const Icon(Icons.location_city_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? l10n.requiredField
                        : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue:
                        _bloodGroups.contains(bloodGroup) ? bloodGroup : '',
                    decoration: InputDecoration(
                      labelText: l10n.bloodGroupOptional,
                      prefixIcon: const Icon(Icons.bloodtype_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    items: _bloodGroups
                        .map(
                          (bg) => DropdownMenuItem<String>(
                            value: bg,
                            child: Text(bg.isEmpty ? '—' : bg),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setModalState(() => bloodGroup = value ?? '');
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: l10n.emailOptional,
                      prefixIcon: const Icon(Icons.email_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    onPressed: () {
                      if (!formKey.currentState!.validate()) return;
                      ctx.read<AppPreferencesProvider>().updateProfile(
                            UserProfileData(
                              fullName: nameCtrl.text.trim(),
                              mobile: mobileCtrl.text.trim(),
                              village: villageCtrl.text.trim(),
                              bloodGroup: bloodGroup,
                              email: emailCtrl.text.trim(),
                              photoUrl: photoCtrl.text.trim(),
                            ),
                          );
                      Navigator.of(ctx).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.profileUpdated)),
                      );
                    },
                    icon: const Icon(Icons.check_circle_outline_rounded),
                    label: Text(l10n.save),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showShareDialog(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.share_rounded, color: AppColors.secondaryMaroon),
            const SizedBox(width: 10),
            Expanded(child: Text(l10n.shareApp)),
          ],
        ),
        content: Text(l10n.shareAppMessage),
        actions: [
          TextButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: l10n.shareAppMessage));
              if (ctx.mounted) {
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.copiedToClipboard)),
                );
              }
            },
            icon: const Icon(Icons.copy_rounded),
            label: Text(l10n.save),
          ),
          ElevatedButton.icon(
            onPressed: () {
              final encoded = Uri.encodeComponent(l10n.shareAppMessage);
              Navigator.of(ctx).pop();
              LaunchHelper.openUrl(context, 'https://wa.me/?text=$encoded');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accentGreen,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.chat_rounded),
            label: Text(l10n.whatsapp),
          ),
        ],
      ),
    );
  }

  Future<void> _showRateDialog(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    var selectedStars = 5;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(l10n.rateApp),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.rateAppQuestion,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  final star = index + 1;
                  return IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 38),
                    icon: Icon(
                      star <= selectedStars
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: AppColors.primarySaffron,
                      size: 34,
                    ),
                    onPressed: () => setDialogState(() => selectedStars = star),
                  );
                }),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.thankYouRating)),
                );
              },
              child: Text(l10n.submit),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeProvider = context.watch<LocaleProvider>();
    final appPrefs = context.watch<AppPreferencesProvider>();
    final user = appPrefs.profile;

    final body = ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // 1. User Full Profile Header Card
        _buildUserProfileCard(context, l10n, user),

        const SizedBox(height: 12),

        // 2. My Account: My Booking & Family Members
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Text(
                    l10n.myAccountSection,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.secondaryMaroon,
                        ),
                  ),
                ),
                _badgeOptionTile(
                  context,
                  icon: Icons.event_note_rounded,
                  color: AppColors.primaryDark,
                  title: l10n.myBookings,
                  subtitle: l10n.myBookingsSubtitle,
                  count: appPrefs.bookings.length,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const MyBookingsScreen(),
                    ),
                  ),
                ),
                _badgeOptionTile(
                  context,
                  icon: Icons.family_restroom_rounded,
                  color: AppColors.secondaryMaroon,
                  title: l10n.familyMembers,
                  subtitle: l10n.familyMembersSubtitle,
                  count: appPrefs.familyMembers.length,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const FamilyMembersScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 6),

        // 3. Language & App Settings (Notifications, Font Size)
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
                    Expanded(
                      child: Text(
                        l10n.changeLanguage,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: AppColors.secondaryMaroon,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _LanguageChoiceCard(
                        badgeText: 'ગુ',
                        label: l10n.gujarati,
                        selected: localeProvider.locale.languageCode == 'gu',
                        onTap: () => localeProvider.setLanguage('gu'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _LanguageChoiceCard(
                        badgeText: 'EN',
                        label: l10n.english,
                        selected: localeProvider.locale.languageCode == 'en',
                        onTap: () => localeProvider.setLanguage('en'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Divider(height: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.softTint,
                    child: Icon(
                      Icons.tune_rounded,
                      color: AppColors.secondaryMaroon,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    l10n.settings,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  subtitle: Text(
                    '${l10n.notificationsSection} • ${l10n.fontSizeSection}',
                  ),
                  trailing:
                      const Icon(Icons.arrow_forward_ios_rounded, size: 15),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => SettingsScreen(
                        firebaseReady: firebaseReady,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 6),

        // 4. All Other Samaj Sections
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Text(
                    l10n.communitySections,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.secondaryMaroon,
                        ),
                  ),
                ),
                _optionTile(
                  context,
                  icon: Icons.history_edu_rounded,
                  color: AppColors.secondaryMaroon,
                  title: l10n.aboutSamaj,
                  page: AboutSamajScreen(firebaseReady: firebaseReady),
                ),
                _optionTile(
                  context,
                  icon: Icons.groups_rounded,
                  color: AppColors.primaryDark,
                  title: l10n.committeeTeam,
                  page: TeamScreen(firebaseReady: firebaseReady),
                ),
                _optionTile(
                  context,
                  icon: Icons.photo_library_rounded,
                  color: const Color(0xFF8E24AA),
                  title: l10n.gallery,
                  page: GalleryScreen(firebaseReady: firebaseReady),
                ),
                _optionTile(
                  context,
                  icon: Icons.bar_chart_rounded,
                  color: const Color(0xFF1565C0),
                  title: l10n.incomeExpense,
                  page: FinanceScreen(firebaseReady: firebaseReady),
                ),
                _optionTile(
                  context,
                  icon: Icons.campaign_rounded,
                  color: AppColors.secondaryMaroon,
                  title: l10n.notices,
                  page: NoticesScreen(firebaseReady: firebaseReady),
                ),
                _optionTile(
                  context,
                  icon: Icons.call_rounded,
                  color: AppColors.accentGreen,
                  title: l10n.contactUs,
                  page: ContactScreen(firebaseReady: firebaseReady),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 6),

        // 5. Share App, Rate App, Privacy Policy & App Version
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Text(
                    l10n.appMoreSection,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.secondaryMaroon,
                        ),
                  ),
                ),
                _actionTile(
                  context,
                  icon: Icons.share_rounded,
                  color: const Color(0xFF1565C0),
                  title: l10n.shareApp,
                  subtitle: l10n.shareAppSub,
                  onTap: () => _showShareDialog(context, l10n),
                ),
                _actionTile(
                  context,
                  icon: Icons.star_rate_rounded,
                  color: AppColors.primaryDark,
                  title: l10n.rateApp,
                  subtitle: l10n.rateAppSub,
                  onTap: () => _showRateDialog(context, l10n),
                ),
                _actionTile(
                  context,
                  icon: Icons.privacy_tip_rounded,
                  color: AppColors.accentGreen,
                  title: l10n.privacyPolicy,
                  subtitle: l10n.privacyPolicySub,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const PrivacyPolicyScreen(),
                    ),
                  ),
                ),
                ListTile(
                  leading: const CircleAvatar(
                    radius: 19,
                    backgroundColor: AppColors.softTint,
                    child: Icon(
                      Icons.verified_outlined,
                      size: 20,
                      color: AppColors.secondaryMaroon,
                    ),
                  ),
                  title: Text(
                    l10n.appVersion,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  subtitle: Text(l10n.appTitle),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.softTint,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'v1.0.0',
                      style: TextStyle(
                        color: AppColors.secondaryMaroon,
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 6),

        // 6. Committee Admin Access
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
                builder: (_) => AdminLoginScreen(firebaseReady: firebaseReady),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );

    if (!showAppBar) return body;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profile)),
      body: body,
    );
  }

  Widget _buildUserProfileCard(
    BuildContext context,
    AppLocalizations l10n,
    UserProfileData user,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF5D1313),
            AppColors.secondaryMaroon,
            Color(0xFFA63424),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.primarySaffron.withValues(alpha: 0.45),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.secondaryMaroon.withValues(alpha: 0.14),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              // User Photo or Samaj/Person Avatar
              Container(
                width: 74,
                height: 74,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: AppColors.creamBackground,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.primarySaffron,
                    width: 2,
                  ),
                ),
                child: user.photoUrl.trim().isNotEmpty
                    ? ClipOval(
                        child: SamajNetworkImage(
                          imageUrl: user.photoUrl,
                          width: 70,
                          height: 70,
                          borderRadius: 35,
                          fallbackIcon: Icons.person_rounded,
                        ),
                      )
                    : const CircleAvatar(
                        backgroundColor: AppColors.softTint,
                        child: Icon(
                          Icons.person_rounded,
                          size: 38,
                          color: AppColors.secondaryMaroon,
                        ),
                      ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            user.fullName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ),
                        if (user.bloodGroup.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primarySaffron,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              user.bloodGroup,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 11.5,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    _profileInfoLine(
                      Icons.phone_rounded,
                      user.mobile,
                    ),
                    const SizedBox(height: 3),
                    _profileInfoLine(
                      Icons.location_on_rounded,
                      '${l10n.villageName}: ${user.village}',
                    ),
                    if (user.email.trim().isNotEmpty) ...[
                      const SizedBox(height: 3),
                      _profileInfoLine(
                        Icons.email_rounded,
                        user.email,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _showEditProfileSheet(context, l10n, user),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: BorderSide(
                  color: Colors.white.withValues(alpha: 0.45),
                ),
                backgroundColor: Colors.white.withValues(alpha: 0.12),
                minimumSize: const Size(0, 42),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: Text(l10n.editProfile),
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileInfoLine(IconData icon, String value) {
    return Row(
      children: [
        Icon(icon, size: 15, color: const Color(0xFFFFE5C2)),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFFFFEED9),
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _badgeOptionTile(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required int count,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: CircleAvatar(
        radius: 19,
        backgroundColor: color.withValues(alpha: 0.12),
        child: Icon(icon, size: 20, color: color),
      ),
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (count > 0)
            Container(
              margin: const EdgeInsets.only(right: 6),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.softTint,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: const TextStyle(
                  color: AppColors.secondaryMaroon,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ),
          const Icon(Icons.arrow_forward_ios_rounded, size: 15),
        ],
      ),
      onTap: onTap,
    );
  }

  Widget _actionTile(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: CircleAvatar(
        radius: 19,
        backgroundColor: color.withValues(alpha: 0.12),
        child: Icon(icon, size: 20, color: color),
      ),
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 15),
      onTap: onTap,
    );
  }

  Widget _optionTile(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required Widget page,
  }) {
    return ListTile(
      leading: CircleAvatar(
        radius: 19,
        backgroundColor: color.withValues(alpha: 0.12),
        child: Icon(icon, size: 20, color: color),
      ),
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 15),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => page),
      ),
    );
  }
}

class _LanguageChoiceCard extends StatelessWidget {
  const _LanguageChoiceCard({
    required this.badgeText,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String badgeText;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.softTint : AppColors.creamBackground,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color:
                  selected ? AppColors.secondaryMaroon : AppColors.borderWarm,
              width: selected ? 1.8 : 1.0,
            ),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 15,
                backgroundColor: selected
                    ? AppColors.secondaryMaroon
                    : Colors.white,
                child: Text(
                  badgeText,
                  style: TextStyle(
                    color: selected
                        ? Colors.white
                        : AppColors.secondaryMaroon,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected
                        ? AppColors.secondaryMaroon
                        : AppColors.textDark,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    fontSize: 14.5,
                  ),
                ),
              ),
              if (selected)
                const Icon(
                  Icons.check_circle_rounded,
                  size: 18,
                  color: AppColors.primaryDark,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
