import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/bilingual_helper.dart';
import '../../l10n/app_localizations.dart';
import '../../models/event_model.dart';
import '../../providers/locale_provider.dart';
import '../../services/firestore_service.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/language_switch_button.dart';
import '../../widgets/samaj_network_image.dart';
import '../../widgets/shimmer_loading.dart';

/// Screen 5: Events — Upcoming & Past Events tabs with Event Detail view.
class EventsScreen extends StatelessWidget {
  const EventsScreen({
    super.key,
    required this.firebaseReady,
    this.showAppBar = true,
  });

  final bool firebaseReady;
  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isEnglish = context.watch<LocaleProvider>().isEnglish;
    final service = FirestoreService(firebaseReady: firebaseReady);

    final content = DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Material(
            color: AppColors.cardSurface,
            child: TabBar(
              labelColor: AppColors.secondaryMaroon,
              unselectedLabelColor: AppColors.textMuted,
              indicatorColor: AppColors.primarySaffron,
              indicatorWeight: 3,
              labelStyle: Theme.of(context).textTheme.titleMedium,
              tabs: [
                Tab(text: l10n.upcomingEvents),
                Tab(text: l10n.pastEvents),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<EventModel>>(
              stream: service.watchEvents(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const ShimmerLoadingList(itemCount: 4, height: 128);
                }
                if (snapshot.hasError) {
                  return EmptyStateWidget(
                    icon: Icons.error_outline,
                    message: snapshot.error.toString(),
                  );
                }

                final all = snapshot.data ?? const <EventModel>[];
                final upcoming = all.where((e) => e.isUpcoming).toList()
                  ..sort((a, b) => a.date.compareTo(b.date));
                final past = all.where((e) => !e.isUpcoming).toList()
                  ..sort((a, b) => b.date.compareTo(a.date));

                return TabBarView(
                  children: [
                    _EventsList(
                      events: upcoming,
                      isEnglish: isEnglish,
                      emptyMessage: l10n.noUpcomingEvents,
                    ),
                    _EventsList(
                      events: past,
                      isEnglish: isEnglish,
                      emptyMessage: l10n.noPastEvents,
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );

    if (!showAppBar) return content;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.events),
        actions: const [LanguageSwitchButton()],
      ),
      body: content,
    );
  }
}

class _EventsList extends StatelessWidget {
  const _EventsList({
    required this.events,
    required this.isEnglish,
    required this.emptyMessage,
  });

  final List<EventModel> events;
  final bool isEnglish;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.event_busy_rounded,
        message: emptyMessage,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: events.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final event = events[index];
        return InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => EventDetailScreen(event: event),
            ),
          ),
          child: Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (event.photoUrls.isNotEmpty) ...[
                    SamajNetworkImage(
                      imageUrl: event.photoUrls.first,
                      height: 160,
                      borderRadius: 12,
                    ),
                    const SizedBox(height: 12),
                  ],
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: event.isUpcoming
                              ? AppColors.accentGreen.withValues(alpha: 0.14)
                              : AppColors.softTint,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          BilingualHelper.formatDate(
                            event.date,
                            isEnglish: isEnglish,
                          ),
                          style: TextStyle(
                            color: event.isUpcoming
                                ? AppColors.accentGreen
                                : AppColors.secondaryMaroon,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16,
                        color: AppColors.textMuted,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    event.title(isEnglish),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.secondaryMaroon,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 18,
                        color: AppColors.primaryDark,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          event.place(isEnglish),
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: AppColors.textMuted),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    event.description(isEnglish),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Full details screen for a single event (date, place, description, photos).
class EventDetailScreen extends StatelessWidget {
  const EventDetailScreen({super.key, required this.event});

  final EventModel event;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isEnglish = context.watch<LocaleProvider>().isEnglish;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.eventDetails),
        actions: const [LanguageSwitchButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title(isEnglish),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: AppColors.secondaryMaroon,
                        ),
                  ),
                  const SizedBox(height: 12),
                  _InfoRow(
                    icon: Icons.calendar_today_rounded,
                    label: l10n.dateLabel,
                    value: BilingualHelper.formatDate(
                      event.date,
                      isEnglish: isEnglish,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _InfoRow(
                    icon: Icons.location_on_rounded,
                    label: l10n.place,
                    value: event.place(isEnglish),
                  ),
                  const Divider(height: 26),
                  Text(
                    event.description(isEnglish),
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
          ),
          if (event.photoUrls.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              l10n.photos,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.secondaryMaroon,
                  ),
            ),
            const SizedBox(height: 10),
            ...event.photoUrls.map(
              (url) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SamajNetworkImage(
                  imageUrl: url,
                  height: 220,
                  borderRadius: 16,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.primaryDark),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            '$label: $value',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      ],
    );
  }
}
