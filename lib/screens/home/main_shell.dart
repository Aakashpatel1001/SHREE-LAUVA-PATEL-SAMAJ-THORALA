import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../models/notice_model.dart';
import '../../providers/app_preferences_provider.dart';
import '../../services/firestore_service.dart';
import '../../widgets/premium_bottom_nav.dart';
import '../about/about_samaj_screen.dart';
import '../contact/contact_screen.dart';
import '../donations/donations_screen.dart';
import '../events/events_screen.dart';
import '../finance/finance_screen.dart';
import '../gallery/gallery_screen.dart';
import '../notices/notices_screen.dart';
import '../profile/profile_screen.dart';
import '../team/team_screen.dart';
import '../vadi/vadi_screen.dart';
import 'home_screen.dart';

/// Main application shell with circular header buttons, live Notification badge,
/// Drawer, and 5-tab curved wave footer (with Home in the center).
class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.firebaseReady});

  final bool firebaseReady;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  // Center index (2) is Home so the app opens on Home by default.
  int _selectedIndex = 2;
  late Stream<List<NoticeModel>> _noticesStream;
  late List<Widget> _pages;

  void _initPages() {
    _pages = <Widget>[
      EventsScreen(
        firebaseReady: widget.firebaseReady,
        showAppBar: false,
      ),
      VadiScreen(
        firebaseReady: widget.firebaseReady,
        showAppBar: false,
      ),
      HomeScreen(
        firebaseReady: widget.firebaseReady,
        onSelectTab: (index) => setState(() => _selectedIndex = index),
      ),
      DonationsScreen(
        firebaseReady: widget.firebaseReady,
        showAppBar: false,
      ),
      ProfileScreen(
        firebaseReady: widget.firebaseReady,
        showAppBar: false,
      ),
    ];
  }

  @override
  void initState() {
    super.initState();
    _noticesStream =
        FirestoreService(firebaseReady: widget.firebaseReady).watchNotices();
    _initPages();
  }

  @override
  void didUpdateWidget(covariant MainShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.firebaseReady != widget.firebaseReady) {
      _noticesStream =
          FirestoreService(firebaseReady: widget.firebaseReady).watchNotices();
      _initPages();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final titles = <String>[
      l10n.events,
      l10n.booking,
      l10n.appShortTitle,
      l10n.donations,
      l10n.profile,
    ];

    final navItems = <PremiumNavItem>[
      PremiumNavItem(
        label: l10n.events,
        icon: Icons.event_outlined,
        activeIcon: Icons.event_rounded,
      ),
      PremiumNavItem(
        label: l10n.booking,
        icon: Icons.villa_outlined,
        activeIcon: Icons.villa_rounded,
      ),
      PremiumNavItem(
        label: l10n.homeTitle,
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
      ),
      PremiumNavItem(
        label: l10n.donations,
        icon: Icons.volunteer_activism_outlined,
        activeIcon: Icons.volunteer_activism_rounded,
      ),
      PremiumNavItem(
        label: l10n.profile,
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
      ),
    ];

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(74 + MediaQuery.paddingOf(context).top),
        child: RepaintBoundary(
          child: _buildPremiumHeader(
            context,
            l10n: l10n,
            activeTitle: titles[_selectedIndex],
            isHome: _selectedIndex == 2,
          ),
        ),
      ),
      drawer: _buildDrawer(context, l10n),
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: RepaintBoundary(
        child: PremiumBottomNavBar(
          selectedIndex: _selectedIndex,
          items: navItems,
          onTap: (index) => setState(() => _selectedIndex = index),
        ),
      ),
    );
  }

  Widget _buildPremiumHeader(
    BuildContext context, {
    required AppLocalizations l10n,
    required String activeTitle,
    required bool isHome,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF5D1313),
            AppColors.secondaryMaroon,
            Color(0xFFA02E24),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
        border: Border(
          bottom: BorderSide(
            color: AppColors.primarySaffron.withValues(alpha: 0.45),
            width: 1.5,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.secondaryMaroon.withValues(alpha: 0.16),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
          child: Row(
            children: [
              // Left Glass Menu Button
              Builder(
                builder: (scaffoldContext) => Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => Scaffold.of(scaffoldContext).openDrawer(),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.24),
                        ),
                      ),
                      child: const Icon(
                        Icons.menu_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Center Animated Title + Subtitle
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.12),
                        end: Offset.zero,
                      ).animate(anim),
                      child: child,
                    ),
                  ),
                  child: Column(
                    key: ValueKey<String>('$isHome-$activeTitle'),
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        activeTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontSize: 18.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.2,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 5,
                            height: 5,
                            decoration: const BoxDecoration(
                              color: AppColors.primarySaffron,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              isHome ? l10n.appTagline : l10n.appShortTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFFFFE5C2),
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            width: 5,
                            height: 5,
                            decoration: const BoxDecoration(
                              color: AppColors.primarySaffron,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Right Glass Notification Bell with live unread Saffron badge
              StreamBuilder<List<NoticeModel>>(
                stream: _noticesStream,
                builder: (context, snapshot) {
                  final notices = snapshot.data ?? const <NoticeModel>[];
                  final appPrefs = context.watch<AppPreferencesProvider>();
                  final count =
                      appPrefs.unreadCount(notices.map((n) => n.id));
                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => NoticesScreen(
                            firebaseReady: widget.firebaseReady,
                          ),
                        ),
                      ),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.24),
                          ),
                        ),
                        child: Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.center,
                          children: [
                            const Icon(
                              Icons.notifications_none_rounded,
                              color: Colors.white,
                              size: 22,
                            ),
                            if (count > 0)
                              Positioned(
                                top: 6,
                                right: 6,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4.5,
                                    vertical: 1,
                                  ),
                                  constraints: const BoxConstraints(
                                    minWidth: 16,
                                    minHeight: 16,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primarySaffron,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: AppColors.secondaryMaroon,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      count > 9 ? '9+' : '$count',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w800,
                                        height: 1.1,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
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
                    tabIndex: 2,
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
                    tabIndex: 0,
                  ),
                  _drawerItem(
                    context,
                    title: l10n.gallery,
                    icon: Icons.photo_library_outlined,
                    page: GalleryScreen(firebaseReady: widget.firebaseReady),
                  ),
                  _drawerItem(
                    context,
                    title: l10n.booking,
                    icon: Icons.villa_outlined,
                    tabIndex: 1,
                  ),
                  _drawerItem(
                    context,
                    title: l10n.donations,
                    icon: Icons.volunteer_activism_outlined,
                    tabIndex: 3,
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
                    title: l10n.profile,
                    icon: Icons.person_outline_rounded,
                    tabIndex: 4,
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
