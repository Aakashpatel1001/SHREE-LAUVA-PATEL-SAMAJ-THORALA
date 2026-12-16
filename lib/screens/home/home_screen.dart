import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/bilingual_helper.dart';
import '../../l10n/app_localizations.dart';
import '../../models/event_model.dart';
import '../../models/notice_model.dart';
import '../../providers/locale_provider.dart';
import '../../services/firestore_service.dart';
import '../about/about_samaj_screen.dart';
import '../contact/contact_screen.dart';
import '../events/events_screen.dart';
import '../notices/notices_screen.dart';

/// Clean, smooth Home screen featuring:
/// 1. Sleek Samaj Bhavan Photo & Editorial Card (lightweight, clean)
/// 2. Latest News & Announcements Feed (live from Firestore)
/// 3. Upcoming Events Spotlight
/// 4. Quick Committee Help & Contact Card
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.firebaseReady,
    required this.onSelectTab,
  });

  final bool firebaseReady;
  final ValueChanged<int> onSelectTab;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceController;
  late Stream<List<NoticeModel>> _noticesStream;
  late Stream<List<EventModel>> _eventsStream;

  @override
  void initState() {
    super.initState();
    final service = FirestoreService(firebaseReady: widget.firebaseReady);
    _noticesStream = service.watchNotices();
    _eventsStream = service.watchEvents();

    // Single lightweight entrance animation (no infinite blur loop so scrolling stays 60fps).
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..forward();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.firebaseReady != widget.firebaseReady) {
      final service = FirestoreService(firebaseReady: widget.firebaseReady);
      _noticesStream = service.watchNotices();
      _eventsStream = service.watchEvents();
    }
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  void _openNewsModal(BuildContext context, NoticeModel notice, bool isEnglish) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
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
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.softTint,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                BilingualHelper.formatDate(notice.date, isEnglish: isEnglish),
                style: const TextStyle(
                  color: AppColors.secondaryMaroon,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              notice.title(isEnglish),
              style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                    color: AppColors.secondaryMaroon,
                  ),
            ),
            const SizedBox(height: 10),
            Text(
              notice.body(isEnglish),
              style: Theme.of(ctx).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isEnglish = context.watch<LocaleProvider>().isEnglish;
    final textScale =
        MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.5);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
        if (!widget.firebaseReady)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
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

        // 1. Sleek Samaj Main Image Banner Card
        _StaggeredEntrance(
          controller: _entranceController,
          start: 0.0,
          end: 0.45,
          child: _buildSamajIdentityCard(context, l10n),
        ),

        const SizedBox(height: 20),

        // 2. Latest News & Announcements Feed
        _StaggeredEntrance(
          controller: _entranceController,
          start: 0.15,
          end: 0.65,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionHeading(
                title: l10n.latestNews,
                actionLabel: l10n.viewAll,
                onAction: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        NoticesScreen(firebaseReady: widget.firebaseReady),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              StreamBuilder<List<NoticeModel>>(
                stream: _noticesStream,
                builder: (context, snapshot) {
                  final list = (snapshot.data ?? const <NoticeModel>[]).toList()
                    ..sort((a, b) => b.date.compareTo(a.date));
                  final topNews = list.take(3).toList();

                  if (topNews.isEmpty) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(l10n.noDataYet),
                      ),
                    );
                  }

                  return Column(
                    children: List.generate(topNews.length, (idx) {
                      final notice = topNews[idx];
                      final isLatest = idx == 0;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: InkWell(
                          onTap: () =>
                              _openNewsModal(context, notice, isEnglish),
                          borderRadius: BorderRadius.circular(16),
                          child: Card(
                            margin: EdgeInsets.zero,
                            color: isLatest
                                ? const Color(0xFFFFFDF9)
                                : Colors.white,
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      if (isLatest) ...[
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.primarySaffron,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Text(
                                            l10n.newBadge,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                      ],
                                      Text(
                                        BilingualHelper.formatDate(
                                          notice.date,
                                          isEnglish: isEnglish,
                                        ),
                                        style: const TextStyle(
                                          color: AppColors.textMuted,
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const Spacer(),
                                      const Icon(
                                        Icons.arrow_forward_ios_rounded,
                                        size: 14,
                                        color: AppColors.textMuted,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    notice.title(isEnglish),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                            color: AppColors.secondaryMaroon),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    notice.body(isEnglish),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  );
                },
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // 3. Upcoming Events Spotlight
        _StaggeredEntrance(
          controller: _entranceController,
          start: 0.35,
          end: 0.85,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionHeading(
                title: l10n.upcomingEvents,
                actionLabel: l10n.viewAll,
                onAction: () => widget.onSelectTab(0),
              ),
              const SizedBox(height: 8),
              StreamBuilder<List<EventModel>>(
                stream: _eventsStream,
                builder: (context, snapshot) {
                  final upcoming = (snapshot.data ?? const <EventModel>[])
                      .where((e) => e.isUpcoming)
                      .toList()
                    ..sort((a, b) => a.date.compareTo(b.date));

                  if (upcoming.isEmpty) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(l10n.noUpcomingEvents),
                      ),
                    );
                  }

                  return SizedBox(
                    height: 152 * textScale,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: upcoming.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final event = upcoming[index];
                        return SizedBox(
                          width: 268,
                          child: InkWell(
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => EventDetailScreen(event: event),
                              ),
                            ),
                            borderRadius: BorderRadius.circular(16),
                            child: Card(
                              margin: EdgeInsets.zero,
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.accentGreen
                                            .withValues(alpha: 0.14),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Text(
                                        BilingualHelper.formatDate(
                                          event.date,
                                          isEnglish: isEnglish,
                                        ),
                                        style: const TextStyle(
                                          color: AppColors.accentGreen,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Flexible(
                                      child: Text(
                                        event.title(isEnglish),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(fontSize: 16),
                                      ),
                                    ),
                                    const Spacer(),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.location_on_outlined,
                                          size: 16,
                                          color: AppColors.primaryDark,
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            event.place(isEnglish),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: AppColors.textMuted,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // 4. Quick Committee Help & Contact Card
        _StaggeredEntrance(
          controller: _entranceController,
          start: 0.5,
          end: 1.0,
          child: InkWell(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    ContactScreen(firebaseReady: widget.firebaseReady),
              ),
            ),
            borderRadius: BorderRadius.circular(18),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.softTint,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.borderWarm),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.secondaryMaroon,
                    child:
                        Icon(Icons.support_agent_rounded, color: Colors.white),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.needHelpTitle,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: AppColors.secondaryMaroon,
                                  ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.needHelpSubtitle,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontSize: 13.5,
                                    color: AppColors.textMuted,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                    color: AppColors.secondaryMaroon,
                  ),
                ],
              ),
            ),
          ),
        ),
        ],
      ),
    );
  }

  Widget _buildSamajIdentityCard(BuildContext context, AppLocalizations l10n) {
    return RepaintBoundary(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.borderWarm, width: 1.2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top full-width architectural Samaj Bhavan photo (clean, cached resize)
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(21)),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.asset(
                  'assets/images/samaj_bhavan.webp',
                  fit: BoxFit.cover,
                  cacheWidth: 960,
                ),
              ),
            ),

          // Editorial Bhavan details below the photo
          InkWell(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    AboutSamajScreen(firebaseReady: widget.firebaseReady),
              ),
            ),
            borderRadius:
                const BorderRadius.vertical(bottom: Radius.circular(21)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 13, 14, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.homeBhavanTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: AppColors.secondaryMaroon,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16.5,
                                  ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          l10n.homeBhavanSubtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      color: AppColors.softTint,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: AppColors.secondaryMaroon,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 22,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primarySaffron, AppColors.secondaryMaroon],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.secondaryMaroon,
                ),
          ),
        ),
        TextButton(
          onPressed: onAction,
          child: Text(
            actionLabel,
            style: const TextStyle(
              color: AppColors.primaryDark,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _StaggeredEntrance extends StatelessWidget {
  const _StaggeredEntrance({
    required this.controller,
    required this.start,
    required this.end,
    required this.child,
  });

  final AnimationController controller;
  final double start;
  final double end;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final curve = CurvedAnimation(
      parent: controller,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );

    return FadeTransition(
      opacity: curve,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.06),
          end: Offset.zero,
        ).animate(curve),
        child: child,
      ),
    );
  }
}
