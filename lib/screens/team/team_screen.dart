import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/launch_helper.dart';
import '../../l10n/app_localizations.dart';
import '../../models/team_member_model.dart';
import '../../providers/locale_provider.dart';
import '../../services/firestore_service.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/language_switch_button.dart';
import '../../widgets/samaj_network_image.dart';
import '../../widgets/shimmer_loading.dart';

/// Screen 4: Committee / Team — Current Committee cards + Past Committees by year.
class TeamScreen extends StatelessWidget {
  const TeamScreen({super.key, required this.firebaseReady});

  final bool firebaseReady;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isEnglish = context.watch<LocaleProvider>().isEnglish;
    final service = FirestoreService(firebaseReady: firebaseReady);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.committeeTeam),
        actions: const [LanguageSwitchButton()],
      ),
      body: StreamBuilder<List<TeamMemberModel>>(
        stream: service.watchTeam(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const ShimmerLoadingList(itemCount: 5, height: 112);
          }
          if (snapshot.hasError) {
            return EmptyStateWidget(
              icon: Icons.error_outline,
              message: snapshot.error.toString(),
            );
          }

          final members = snapshot.data ?? const <TeamMemberModel>[];
          if (members.isEmpty) {
            return const EmptyStateWidget(icon: Icons.groups_outlined);
          }

          final currentTeam = members.where((m) => m.isCurrent).toList()
            ..sort((a, b) => a.order.compareTo(b.order));

          final pastTeam = members.where((m) => !m.isCurrent).toList();
          final pastByYear = <String, List<TeamMemberModel>>{};
          for (final m in pastTeam) {
            final key = m.termYear.trim().isEmpty ? '-' : m.termYear.trim();
            pastByYear.putIfAbsent(key, () => <TeamMemberModel>[]).add(m);
          }
          final sortedYears = pastByYear.keys.toList()
            ..sort((a, b) => b.compareTo(a));

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Current Committee Section
              if (currentTeam.isNotEmpty) ...[
                _SectionHeader(
                  icon: Icons.verified_user_rounded,
                  title: l10n.currentCommittee,
                ),
                const SizedBox(height: 8),
                ...currentTeam.map(
                  (member) => _TeamMemberCard(
                    member: member,
                    isEnglish: isEnglish,
                  ),
                ),
              ],

              // Past Committees grouped by termYear
              if (sortedYears.isNotEmpty) ...[
                const SizedBox(height: 20),
                _SectionHeader(
                  icon: Icons.history_rounded,
                  title: l10n.pastCommittees,
                ),
                const SizedBox(height: 8),
                ...sortedYears.map((year) {
                  final list = pastByYear[year]!
                    ..sort((a, b) => a.order.compareTo(b.order));
                  return Card(
                    child: ExpansionTile(
                      initiallyExpanded: year == sortedYears.first,
                      shape: const Border(),
                      leading: CircleAvatar(
                        backgroundColor: AppColors.softTint,
                        child: const Icon(
                          Icons.calendar_month_rounded,
                          color: AppColors.secondaryMaroon,
                        ),
                      ),
                      title: Text(
                        '${l10n.termYear}: $year',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: AppColors.secondaryMaroon,
                            ),
                      ),
                      childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      children: list
                          .map(
                            (member) => _TeamMemberCard(
                              member: member,
                              isEnglish: isEnglish,
                              compact: true,
                            ),
                          )
                          .toList(),
                    ),
                  );
                }),
              ],
              const SizedBox(height: 16),
            ],
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.secondaryMaroon, size: 24),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.secondaryMaroon,
                ),
          ),
        ),
      ],
    );
  }
}

class _TeamMemberCard extends StatelessWidget {
  const _TeamMemberCard({
    required this.member,
    required this.isEnglish,
    this.compact = false,
  });

  final TeamMemberModel member;
  final bool isEnglish;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasPhone = member.phone.trim().isNotEmpty;

    return Card(
      color: compact ? AppColors.creamBackground : AppColors.cardSurface,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SamajNetworkImage(
                  imageUrl: member.photoUrl,
                  height: 68,
                  width: 68,
                  borderRadius: 34,
                  fallbackIcon: Icons.person_rounded,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        member.name(isEnglish),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.softTint,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          member.role(isEnglish),
                          style: const TextStyle(
                            color: AppColors.secondaryMaroon,
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 16,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${l10n.village}: ${member.village(isEnglish)}',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: AppColors.textMuted),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (hasPhone) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          LaunchHelper.callPhone(context, member.phone),
                      icon: const Icon(Icons.call_rounded, size: 18),
                      label: Text(l10n.call),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.accentGreen,
                      ),
                      onPressed: () =>
                          LaunchHelper.openWhatsApp(context, member.phone),
                      icon: const Icon(Icons.chat_rounded, size: 18),
                      label: Text(l10n.whatsapp),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
