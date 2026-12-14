import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../models/samaj_info_model.dart';
import '../../providers/locale_provider.dart';
import '../../services/firestore_service.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/language_switch_button.dart';
import '../../widgets/shimmer_loading.dart';

/// Screen 3: About Samaj — History Timeline, Mission, and Rules/Bylaws.
class AboutSamajScreen extends StatelessWidget {
  const AboutSamajScreen({super.key, required this.firebaseReady});

  final bool firebaseReady;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isEnglish = context.watch<LocaleProvider>().isEnglish;
    final service = FirestoreService(firebaseReady: firebaseReady);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.aboutSamaj),
        actions: const [LanguageSwitchButton()],
      ),
      body: StreamBuilder<SamajInfoModel>(
        stream: service.watchSamajInfo(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const ShimmerLoadingList(itemCount: 4, height: 120);
          }

          if (snapshot.hasError) {
            return EmptyStateWidget(
              icon: Icons.error_outline,
              message: snapshot.error.toString(),
            );
          }

          final info = snapshot.data;
          if (info == null) {
            return const EmptyStateWidget();
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // 1. History summary card
              _SectionCard(
                icon: Icons.history_edu_rounded,
                iconColor: AppColors.secondaryMaroon,
                title: l10n.history,
                body: info.history(isEnglish),
              ),

              // 2. History Timeline (start to today)
              if (info.timeline.isNotEmpty) ...[
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.timeline_rounded,
                              color: AppColors.primaryDark,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                l10n.historyTimeline,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(color: AppColors.secondaryMaroon),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        ...List.generate(info.timeline.length, (index) {
                          final item = info.timeline[index];
                          final isLast = index == info.timeline.length - 1;
                          return _TimelineRow(
                            milestone: item,
                            isEnglish: isEnglish,
                            isLast: isLast,
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 8),

              // 3. Mission card
              _SectionCard(
                icon: Icons.flag_rounded,
                iconColor: AppColors.accentGreen,
                title: l10n.mission,
                body: info.mission(isEnglish),
              ),

              const SizedBox(height: 8),

              // 4. Rules & Bylaws card
              _SectionCard(
                icon: Icons.gavel_rounded,
                iconColor: AppColors.primaryDark,
                title: l10n.rulesBylaws,
                body: info.rules(isEnglish),
              ),
              const SizedBox(height: 16),
            ],
          );
        },
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: iconColor.withValues(alpha: 0.12),
                  child: Icon(icon, color: iconColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.secondaryMaroon,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              body,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.milestone,
    required this.isEnglish,
    required this.isLast,
  });

  final HistoryMilestone milestone;
  final bool isEnglish;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 32,
            child: Column(
              children: [
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: AppColors.primarySaffron,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.secondaryMaroon,
                      width: 2.5,
                    ),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2.5,
                      color: AppColors.borderWarm,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 4 : 18),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.creamBackground,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderWarm),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.secondaryMaroon,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        milestone.year,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      milestone.title(isEnglish),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      milestone.detail(isEnglish),
                      style: Theme.of(context).textTheme.bodyMedium,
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
}
