import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/bilingual_helper.dart';
import '../../l10n/app_localizations.dart';
import '../../models/donation_model.dart';
import '../../providers/locale_provider.dart';
import '../../services/firestore_service.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/language_switch_button.dart';
import '../../widgets/shimmer_loading.dart';

/// Screen 8: Donations — Total amount banner, search bar, year filter & donor list.
class DonationsScreen extends StatefulWidget {
  const DonationsScreen({
    super.key,
    required this.firebaseReady,
    this.showAppBar = true,
  });

  final bool firebaseReady;
  final bool showAppBar;

  @override
  State<DonationsScreen> createState() => _DonationsScreenState();
}

class _DonationsScreenState extends State<DonationsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  int? _selectedYear; // null means All Years

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isEnglish = context.watch<LocaleProvider>().isEnglish;
    final service = FirestoreService(firebaseReady: widget.firebaseReady);

    final body = StreamBuilder<List<DonationModel>>(
      stream: service.watchDonations(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const ShimmerLoadingList(itemCount: 5, height: 92);
        }
        if (snapshot.hasError) {
          return EmptyStateWidget(
            icon: Icons.error_outline,
            message: snapshot.error.toString(),
          );
        }

        final allDonations = snapshot.data ?? const <DonationModel>[];
        if (allDonations.isEmpty) {
          return const EmptyStateWidget(icon: Icons.volunteer_activism_outlined);
        }

        final years = allDonations.map((d) => d.date.year).toSet().toList()
          ..sort((a, b) => b.compareTo(a));

        final filtered = allDonations.where((d) {
          if (_selectedYear != null && d.date.year != _selectedYear) {
            return false;
          }
          if (_searchQuery.trim().isNotEmpty) {
            final q = _searchQuery.trim().toLowerCase();
            final haystack =
                '${d.donorNameGu} ${d.donorNameEn} ${d.purposeGu} ${d.purposeEn}'
                    .toLowerCase();
            if (!haystack.contains(q)) return false;
          }
          return true;
        }).toList()
          ..sort((a, b) => b.date.compareTo(a.date));

        final totalAmount = filtered.fold<double>(
          0,
          (sum, item) => sum + item.amount,
        );

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Total Amount Summary Card at Top
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.secondaryMaroon, Color(0xFFB33927)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 26,
                    backgroundColor: Colors.white24,
                    child: Icon(
                      Icons.volunteer_activism_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.totalDonations,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppColors.creamBackground,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          BilingualHelper.formatRupees(totalAmount),
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${filtered.length} ${l10n.donorsCount}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Search Input
            TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: l10n.searchDonorsHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
              ),
            ),

            const SizedBox(height: 12),

            // Year Filter Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    label: Text(l10n.allYears),
                    selected: _selectedYear == null,
                    selectedColor: AppColors.softTint,
                    onSelected: (_) => setState(() => _selectedYear = null),
                  ),
                  const SizedBox(width: 8),
                  ...years.map(
                    (year) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(year.toString()),
                        selected: _selectedYear == year,
                        selectedColor: AppColors.softTint,
                        onSelected: (_) => setState(() => _selectedYear = year),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Donor Cards
            if (filtered.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 24),
                child: EmptyStateWidget(icon: Icons.search_off_rounded),
              )
            else
              ...filtered.map(
                (donor) => Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          backgroundColor: AppColors.softTint,
                          child: const Icon(
                            Icons.person_rounded,
                            color: AppColors.secondaryMaroon,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                donor.donorName(isEnglish),
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                donor.purpose(isEnglish),
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                BilingualHelper.formatDate(
                                  donor.date,
                                  isEnglish: isEnglish,
                                ),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: AppColors.textMuted,
                                      fontSize: 13.5,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.accentGreen.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            BilingualHelper.formatRupees(donor.amount),
                            style: const TextStyle(
                              color: AppColors.accentGreen,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
          ],
        );
      },
    );

    if (!widget.showAppBar) return body;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.donations),
        actions: const [LanguageSwitchButton()],
      ),
      body: body,
    );
  }
}
