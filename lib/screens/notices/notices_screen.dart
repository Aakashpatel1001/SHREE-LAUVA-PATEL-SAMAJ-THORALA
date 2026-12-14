import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/bilingual_helper.dart';
import '../../l10n/app_localizations.dart';
import '../../models/notice_model.dart';
import '../../providers/locale_provider.dart';
import '../../services/firestore_service.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/language_switch_button.dart';
import '../../widgets/shimmer_loading.dart';

/// Screen 10: Notices — List of community announcements, newest first.
class NoticesScreen extends StatelessWidget {
  const NoticesScreen({super.key, required this.firebaseReady});

  final bool firebaseReady;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isEnglish = context.watch<LocaleProvider>().isEnglish;
    final service = FirestoreService(firebaseReady: firebaseReady);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notices),
        actions: const [LanguageSwitchButton()],
      ),
      body: StreamBuilder<List<NoticeModel>>(
        stream: service.watchNotices(),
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

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: notices.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final notice = notices[index];
              return Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.softTint,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.calendar_today_rounded,
                                  size: 14,
                                  color: AppColors.secondaryMaroon,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  BilingualHelper.formatDate(
                                    notice.date,
                                    isEnglish: isEnglish,
                                  ),
                                  style: const TextStyle(
                                    color: AppColors.secondaryMaroon,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        notice.title(isEnglish),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: AppColors.secondaryMaroon,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        notice.body(isEnglish),
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
