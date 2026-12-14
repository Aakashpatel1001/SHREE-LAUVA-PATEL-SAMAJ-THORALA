import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/language_switch_button.dart';
import '../about/about_samaj_screen.dart';
import '../contact/contact_screen.dart';
import '../donations/donations_screen.dart';
import '../events/events_screen.dart';
import '../finance/finance_screen.dart';
import '../gallery/gallery_screen.dart';
import '../notices/notices_screen.dart';
import '../settings/settings_screen.dart';
import '../team/team_screen.dart';
import '../vadi/vadi_screen.dart';
import 'home_screen.dart';

/// Main application shell with Top AppBar (language switch) & Bottom Navigation.
class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.firebaseReady});

  final bool firebaseReady;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final titles = <String>[
      l10n.appShortTitle,
      l10n.events,
      l10n.donations,
      l10n.settings,
    ];

    final pages = <Widget>[
      HomeScreen(
        firebaseReady: widget.firebaseReady,
      ),
      EventsScreen(
        firebaseReady: widget.firebaseReady,
        showAppBar: false,
      ),
      DonationsScreen(
        firebaseReady: widget.firebaseReady,
        showAppBar: false,
      ),
      SettingsScreen(
        firebaseReady: widget.firebaseReady,
        showAppBar: false,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Text(
          titles[_selectedIndex],
          overflow: TextOverflow.ellipsis,
        ),
        actions: const [
          LanguageSwitchButton(),
        ],
      ),
      drawer: _buildDrawer(context, l10n),
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded,
                color: AppColors.secondaryMaroon),
            label: l10n.homeTitle,
          ),
          NavigationDestination(
            icon: const Icon(Icons.event_outlined),
            selectedIcon: const Icon(Icons.event_rounded,
                color: AppColors.secondaryMaroon),
            label: l10n.events,
          ),
          NavigationDestination(
            icon: const Icon(Icons.volunteer_activism_outlined),
            selectedIcon: const Icon(Icons.volunteer_activism_rounded,
                color: AppColors.secondaryMaroon),
            label: l10n.donations,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings_rounded,
                color: AppColors.secondaryMaroon),
            label: l10n.settings,
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, AppLocalizations l10n) {
    final drawerWidth =
        math.min(265.0, MediaQuery.sizeOf(context).width * 0.72);

    return Drawer(
      width: drawerWidth,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.secondaryMaroon, Color(0xFF9E2B25)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: AppColors.creamBackground,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/samaj_logo.jpg',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.appTitle,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          l10n.appTagline,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.88),
                                  ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 10),
                children: [
                  _drawerItem(
                    context,
                    title: l10n.homeTitle,
                    icon: Icons.home_outlined,
                    tabIndex: 0,
                  ),
                  _drawerItem(
                    context,
                    title: l10n.aboutSamaj,
                    icon: Icons.history_edu_outlined,
                    page: AboutSamajScreen(firebaseReady: widget.firebaseReady),
                  ),
                  _drawerItem(
                    context,
                    title: l10n.committeeTeam,
                    icon: Icons.groups_outlined,
                    page: TeamScreen(firebaseReady: widget.firebaseReady),
                  ),
                  _drawerItem(
                    context,
                    title: l10n.events,
                    icon: Icons.event_outlined,
                    tabIndex: 1,
                  ),
                  _drawerItem(
                    context,
                    title: l10n.gallery,
                    icon: Icons.photo_library_outlined,
                    page: GalleryScreen(firebaseReady: widget.firebaseReady),
                  ),
                  _drawerItem(
                    context,
                    title: l10n.vadiDetails,
                    icon: Icons.villa_outlined,
                    page: VadiScreen(firebaseReady: widget.firebaseReady),
                  ),
                  _drawerItem(
                    context,
                    title: l10n.donations,
                    icon: Icons.volunteer_activism_outlined,
                    tabIndex: 2,
                  ),
                  _drawerItem(
                    context,
                    title: l10n.incomeExpense,
                    icon: Icons.bar_chart_rounded,
                    page: FinanceScreen(firebaseReady: widget.firebaseReady),
                  ),
                  _drawerItem(
                    context,
                    title: l10n.notices,
                    icon: Icons.campaign_outlined,
                    page: NoticesScreen(firebaseReady: widget.firebaseReady),
                  ),
                  _drawerItem(
                    context,
                    title: l10n.contactUs,
                    icon: Icons.call_outlined,
                    page: ContactScreen(firebaseReady: widget.firebaseReady),
                  ),
                  const Divider(height: 12, indent: 20, endIndent: 20),
                  _drawerItem(
                    context,
                    title: l10n.settings,
                    icon: Icons.settings_outlined,
                    tabIndex: 3,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem(
    BuildContext context, {
    required String title,
    required IconData icon,
    int? tabIndex,
    Widget? page,
  }) {
    final selected = tabIndex == _selectedIndex;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: ListTile(
        selected: selected,
        selectedColor: AppColors.secondaryMaroon,
        selectedTileColor: AppColors.softTint,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        leading: Icon(icon),
        title: Text(title),
        onTap: () {
          Navigator.of(context).pop();
          if (tabIndex != null) {
            setState(() => _selectedIndex = tabIndex);
          } else if (page != null) {
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => page),
            );
          }
        },
      ),
    );
  }
}
