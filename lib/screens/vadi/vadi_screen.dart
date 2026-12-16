import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/launch_helper.dart';
import '../../l10n/app_localizations.dart';
import '../../models/vadi_model.dart';
import '../../providers/locale_provider.dart';
import '../../services/firestore_service.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/samaj_network_image.dart';
import '../../widgets/shimmer_loading.dart';

/// Screen 7: Vadi Details — photos, address, Maps button, booking rules, charges & contact.
class VadiScreen extends StatelessWidget {
  const VadiScreen({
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

    final body = StreamBuilder<VadiModel>(
        stream: service.watchVadi(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const ShimmerLoadingList(itemCount: 4, height: 130);
          }
          if (snapshot.hasError) {
            return EmptyStateWidget(
              icon: Icons.error_outline,
              message: snapshot.error.toString(),
            );
          }

          final vadi = snapshot.data;
          if (vadi == null) {
            return const EmptyStateWidget(icon: Icons.villa_outlined);
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Photos slider or clean Vadi banner card
              if (vadi.photoUrls.isNotEmpty)
                SizedBox(
                  height: 210,
                  child: PageView.builder(
                    itemCount: vadi.photoUrls.length,
                    itemBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: SamajNetworkImage(
                        imageUrl: vadi.photoUrls[index],
                        height: 210,
                        borderRadius: 18,
                      ),
                    ),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.secondaryMaroon, AppColors.primarySaffron],
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 28,
                        backgroundColor: Colors.white24,
                        child: Icon(Icons.villa_rounded, size: 32, color: Colors.white),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          l10n.vadiDetails,
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 14),

              // Description
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    vadi.description(isEnglish),
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ),

              // Address + Google Maps Button
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Header(
                        icon: Icons.location_on_rounded,
                        color: AppColors.secondaryMaroon,
                        title: l10n.address,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        vadi.address(isEnglish),
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      if (vadi.mapLink.trim().isNotEmpty) ...[
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                LaunchHelper.openUrl(context, vadi.mapLink),
                            icon: const Icon(Icons.map_rounded),
                            label: Text(l10n.openMaps),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // Booking Rules
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Header(
                        icon: Icons.rule_rounded,
                        color: AppColors.primaryDark,
                        title: l10n.bookingRules,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        vadi.rules(isEnglish),
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
              ),

              // Charges
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Header(
                        icon: Icons.currency_rupee_rounded,
                        color: AppColors.accentGreen,
                        title: l10n.charges,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        vadi.charges(isEnglish),
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
              ),

              // Contact Person + Call / WhatsApp
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Header(
                        icon: Icons.support_agent_rounded,
                        color: AppColors.secondaryMaroon,
                        title: l10n.contactPerson,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        vadi.contactName(isEnglish),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      if (vadi.contactPhone.trim().isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          vadi.contactPhone,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppColors.textMuted,
                              ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => LaunchHelper.callPhone(
                                  context,
                                  vadi.contactPhone,
                                ),
                                icon: const Icon(Icons.call_rounded),
                                label: Text(l10n.callToBook),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.accentGreen,
                                ),
                                onPressed: () => LaunchHelper.openWhatsApp(
                                  context,
                                  vadi.contactPhone,
                                ),
                                icon: const Icon(Icons.chat_rounded),
                                label: Text(l10n.whatsapp),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          );
        },
      );

    if (!showAppBar) return body;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.vadiDetails),
      ),
      body: body,
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.icon,
    required this.color,
    required this.title,
  });

  final IconData icon;
  final Color color;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color),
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
