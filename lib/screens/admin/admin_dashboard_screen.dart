import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../services/auth_service.dart';
import 'admin_collection_screen.dart';

/// Admin Dashboard visible ONLY after authenticated `admins` verification.
class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key, required this.firebaseReady});

  final bool firebaseReady;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final auth = AuthService(firebaseReady: firebaseReady);

    final items = <_AdminMenuTile>[
      _AdminMenuTile(
        title: l10n.manageNotices,
        icon: Icons.campaign_rounded,
        color: AppColors.secondaryMaroon,
        section: AdminSectionType.notices,
      ),
      _AdminMenuTile(
        title: l10n.manageEvents,
        icon: Icons.event_available_rounded,
        color: AppColors.accentGreen,
        section: AdminSectionType.events,
      ),
      _AdminMenuTile(
        title: l10n.manageDonations,
        icon: Icons.volunteer_activism_rounded,
        color: const Color(0xFFC62828),
        section: AdminSectionType.donations,
      ),
      _AdminMenuTile(
        title: l10n.manageFinance,
        icon: Icons.bar_chart_rounded,
        color: const Color(0xFF1565C0),
        section: AdminSectionType.finance,
      ),
      _AdminMenuTile(
        title: l10n.manageTeam,
        icon: Icons.groups_rounded,
        color: AppColors.primaryDark,
        section: AdminSectionType.team,
      ),
      _AdminMenuTile(
        title: l10n.manageGallery,
        icon: Icons.photo_library_rounded,
        color: const Color(0xFF8E24AA),
        section: AdminSectionType.gallery,
      ),
      _AdminMenuTile(
        title: l10n.manageVadi,
        icon: Icons.villa_rounded,
        color: AppColors.primaryDark,
        section: AdminSectionType.vadi,
      ),
      _AdminMenuTile(
        title: l10n.manageAbout,
        icon: Icons.history_edu_rounded,
        color: AppColors.secondaryMaroon,
        section: AdminSectionType.about,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.adminDashboard),
        actions: [
          TextButton.icon(
            onPressed: () async {
              await auth.signOut();
              if (context.mounted) Navigator.of(context).pop();
            },
            icon: const Icon(Icons.logout_rounded, color: Colors.white),
            label: Text(
              l10n.logout,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final item = items[index];
          return Card(
            margin: EdgeInsets.zero,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 10,
              ),
              leading: CircleAvatar(
                backgroundColor: item.color.withValues(alpha: 0.12),
                child: Icon(item.icon, color: item.color),
              ),
              title: Text(
                item.title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => AdminCollectionScreen(
                    firebaseReady: firebaseReady,
                    section: item.section,
                    title: item.title,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AdminMenuTile {
  const _AdminMenuTile({
    required this.title,
    required this.icon,
    required this.color,
    required this.section,
  });

  final String title;
  final IconData icon;
  final Color color;
  final AdminSectionType section;
}
