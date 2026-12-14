import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../notices/notices_screen.dart';

/// Home tab showing the banner slider and latest notices.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.firebaseReady,
  });

  final bool firebaseReady;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _bannerController = PageController();
  int _bannerIndex = 0;
  int _noticeIndex = 0;
  Timer? _autoPlayTimer;

  @override
  void initState() {
    super.initState();
    // Auto-rotate banners and latest notice ticker every 4 seconds.
    _autoPlayTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) return;
      final nextBanner = (_bannerIndex + 1) % 3;
      if (_bannerController.hasClients) {
        _bannerController.animateToPage(
          nextBanner,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeInOut,
        );
      }
      setState(() {
        _bannerIndex = nextBanner;
        _noticeIndex = (_noticeIndex + 1) % 3;
      });
    });
  }

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    _bannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final banners = <_BannerSlide>[
      _BannerSlide(
        title: l10n.bannerWelcomeTitle,
        subtitle: l10n.bannerWelcomeSub,
        icon: Icons.temple_hindu_rounded,
        colors: const [AppColors.secondaryMaroon, Color(0xFFB33927)],
      ),
      _BannerSlide(
        title: l10n.bannerVadiTitle,
        subtitle: l10n.bannerVadiSub,
        icon: Icons.villa_rounded,
        colors: const [Color(0xFF9E4710), AppColors.primarySaffron],
      ),
      _BannerSlide(
        title: l10n.bannerFinanceTitle,
        subtitle: l10n.bannerFinanceSub,
        icon: Icons.account_balance_wallet_rounded,
        colors: const [AppColors.accentGreen, Color(0xFF43A047)],
      ),
    ];

    final sampleNotices = <String>[
      l10n.sampleNoticeOne,
      l10n.sampleNoticeTwo,
      l10n.sampleNoticeThree,
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        if (!widget.firebaseReady)
          Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.softTint,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.primarySaffron),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline,
                    color: AppColors.secondaryMaroon),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.previewModeBanner,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),

        // 1. Banner Slider
        SizedBox(
          height:
              180 * MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.5),
          child: PageView.builder(
            controller: _bannerController,
            itemCount: banners.length,
            onPageChanged: (index) => setState(() => _bannerIndex = index),
            itemBuilder: (context, index) {
              final slide = banners[index];
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: slide.colors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: slide.colors.first.withValues(alpha: 0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              slide.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(color: Colors.white),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Flexible(
                            child: Text(
                              slide.subtitle,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.92),
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (index == 0)
                      Container(
                        width: 72,
                        height: 72,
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
                      )
                    else
                      CircleAvatar(
                        radius: 32,
                        backgroundColor: Colors.white.withValues(alpha: 0.2),
                        child: Icon(slide.icon, size: 34, color: Colors.white),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(banners.length, (i) {
            final active = i == _bannerIndex;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: active ? 22 : 8,
              height: 8,
              decoration: BoxDecoration(
                color:
                    active ? AppColors.secondaryMaroon : AppColors.borderWarm,
                borderRadius: BorderRadius.circular(8),
              ),
            );
          }),
        ),

        const SizedBox(height: 16),

        // 2. Latest Notices Ticker
        InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  NoticesScreen(firebaseReady: widget.firebaseReady),
            ),
          ),
          borderRadius: BorderRadius.circular(16),
          child: Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.softTint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.campaign_rounded,
                      color: AppColors.secondaryMaroon,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              l10n.latestNotices,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(color: AppColors.secondaryMaroon),
                            ),
                            const Spacer(),
                            Text(
                              l10n.viewAll,
                              style: const TextStyle(
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 350),
                          child: Text(
                            sampleNotices[_noticeIndex],
                            key: ValueKey<int>(_noticeIndex),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BannerSlide {
  const _BannerSlide({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colors,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> colors;
}
