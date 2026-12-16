import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/bilingual_helper.dart';
import '../../l10n/app_localizations.dart';
import '../../models/notice_model.dart';
import '../../providers/app_preferences_provider.dart';
import '../../providers/locale_provider.dart';
import '../../services/firestore_service.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/shimmer_loading.dart';

/// Notifications & Notices screen with New, Earlier, and Mark all read controls.
class NoticesScreen extends StatefulWidget {
  const NoticesScreen({super.key, required this.firebaseReady});

  final bool firebaseReady;

  @override
  State<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends State<NoticesScreen> {
  late Stream<List<NoticeModel>> _noticesStream;
  bool _showNewTab = true;

  @override
  void initState() {
    super.initState();
    _noticesStream =
        FirestoreService(firebaseReady: widget.firebaseReady).watchNotices();
  }

  @override
  void didUpdateWidget(covariant NoticesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.firebaseReady != widget.firebaseReady) {
      _noticesStream =
          FirestoreService(firebaseReady: widget.firebaseReady).watchNotices();
    }
  }

  void _openNoticeDetail(
    BuildContext context,
    NoticeModel notice,
    bool isEnglish,
    AppPreferencesProvider appPrefs,
  ) {
    appPrefs.markNoticeRead(notice.id);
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
    final appPrefs = context.watch<AppPreferencesProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notices),
      ),
      body: StreamBuilder<List<NoticeModel>>(
        stream: _noticesStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const ShimmerLoadingList(itemCount: 4, height: 118);
          }
          if (snapshot.hasError) {
            return EmptyStateWidget(
              icon: Icons.error_outline,
              message: snapshot.error.toString(),
            );
          }

          final notices = (snapshot.data ?? const <NoticeModel>[]).toList()
            ..sort((a, b) => b.date.compareTo(a.date));

          if (notices.isEmpty) {
            return const EmptyStateWidget(icon: Icons.campaign_outlined);
          }

          final newNotices = notices
              .where((n) => !appPrefs.isNoticeRead(n.id))
              .toList(growable: false);
          final earlierNotices = notices
              .where((n) => appPrefs.isNoticeRead(n.id))
              .toList(growable: false);
          final visibleNotices = _showNewTab ? newNotices : earlierNotices;

          return Column(
            children: [
              // Top 3-button notification filter & mark-all-read bar
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    bottom: BorderSide(color: AppColors.borderWarm),
                  ),
                ),
                child: Row(
                  children: [
                    // 1. New (unread) filter button
                    Expanded(
                      child: _FilterPillButton(
                        label: l10n.notificationsNew,
                        count: newNotices.length,
                        selected: _showNewTab,
                        onTap: () => setState(() => _showNewTab = true),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // 2. Earlier (read) filter button
                    Expanded(
                      child: _FilterPillButton(
                        label: l10n.notificationsEarlier,
                        count: earlierNotices.length,
                        selected: !_showNewTab,
                        onTap: () => setState(() => _showNewTab = false),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // 3. Mark all read action button
                    Expanded(
                      child: _MarkAllReadButton(
                        label: l10n.markAllRead,
                        enabled: newNotices.isNotEmpty,
                        onTap: () async {
                          await appPrefs.markAllNoticesRead(
                            notices.map((n) => n.id),
                          );
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(l10n.allMarkedReadSnack)),
                            );
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // Notification list
              Expanded(
                child: visibleNotices.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircleAvatar(
                                radius: 34,
                                backgroundColor: AppColors.softTint,
                                child: Icon(
                                  _showNewTab
                                      ? Icons.mark_email_read_outlined
                                      : Icons.history_rounded,
                                  size: 34,
                                  color: AppColors.secondaryMaroon,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                _showNewTab
                                    ? l10n.allCaughtUpTitle
                                    : l10n.noEarlierNotifications,
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      color: AppColors.secondaryMaroon,
                                    ),
                              ),
                              if (_showNewTab && earlierNotices.isNotEmpty) ...[
                                const SizedBox(height: 14),
                                OutlinedButton.icon(
                                  onPressed: () =>
                                      setState(() => _showNewTab = false),
                                  icon: const Icon(Icons.history_rounded),
                                  label: Text(l10n.viewEarlierNotifications),
                                ),
                              ],
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: visibleNotices.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final notice = visibleNotices[index];
                          final isUnread = !appPrefs.isNoticeRead(notice.id);
                          return InkWell(
                            onTap: () => _openNoticeDetail(
                              context,
                              notice,
                              isEnglish,
                              appPrefs,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: isUnread
                                    ? const Color(0xFFFFFDF8)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isUnread
                                      ? AppColors.primarySaffron
                                          .withValues(alpha: 0.65)
                                      : AppColors.borderWarm,
                                  width: isUnread ? 1.3 : 1.0,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      if (isUnread) ...[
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
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.softTint,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.calendar_today_rounded,
                                              size: 13,
                                              color: AppColors.secondaryMaroon,
                                            ),
                                            const SizedBox(width: 5),
                                            Text(
                                              BilingualHelper.formatDate(
                                                notice.date,
                                                isEnglish: isEnglish,
                                              ),
                                              style: const TextStyle(
                                                color:
                                                    AppColors.secondaryMaroon,
                                                fontWeight: FontWeight.w700,
                                                fontSize: 12.5,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Spacer(),
                                      if (isUnread)
                                        IconButton(
                                          tooltip: l10n.markAllRead,
                                          visualDensity: VisualDensity.compact,
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(
                                            minWidth: 32,
                                            minHeight: 32,
                                          ),
                                          icon: const Icon(
                                            Icons.check_circle_outline_rounded,
                                            size: 20,
                                            color: AppColors.accentGreen,
                                          ),
                                          onPressed: () =>
                                              appPrefs.markNoticeRead(notice.id),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    notice.title(isEnglish),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          color: AppColors.secondaryMaroon,
                                        ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    notice.body(isEnglish),
                                    style:
                                        Theme.of(context).textTheme.bodyLarge,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FilterPillButton extends StatelessWidget {
  const _FilterPillButton({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.secondaryMaroon : AppColors.creamBackground,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 42,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color:
                  selected ? AppColors.secondaryMaroon : AppColors.borderWarm,
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: selected ? Colors.white : AppColors.secondaryMaroon,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 1.5,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? Colors.white.withValues(alpha: 0.22)
                        : AppColors.softTint,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$count',
                    style: TextStyle(
                      color:
                          selected ? Colors.white : AppColors.secondaryMaroon,
                      fontWeight: FontWeight.w800,
                      fontSize: 11.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MarkAllReadButton extends StatelessWidget {
  const _MarkAllReadButton({
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: enabled ? AppColors.softTint : AppColors.creamBackground,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 42,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: enabled
                  ? AppColors.primarySaffron
                  : AppColors.borderWarm.withValues(alpha: 0.6),
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.done_all_rounded,
                  size: 16,
                  color: enabled ? AppColors.primaryDark : AppColors.textMuted,
                ),
                const SizedBox(width: 5),
                Text(
                  label,
                  style: TextStyle(
                    color: enabled
                        ? AppColors.secondaryMaroon
                        : AppColors.textMuted,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
