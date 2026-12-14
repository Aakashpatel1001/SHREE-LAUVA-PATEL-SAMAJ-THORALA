import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/launch_helper.dart';
import '../../l10n/app_localizations.dart';
import '../../models/samaj_info_model.dart';
import '../../providers/locale_provider.dart';
import '../../services/firestore_service.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/language_switch_button.dart';
import '../../widgets/shimmer_loading.dart';

/// Screen 11A: Contact Us — Office/Vadi address, Call, WhatsApp & Email actions.
class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key, required this.firebaseReady});

  final bool firebaseReady;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isEnglish = context.watch<LocaleProvider>().isEnglish;
    final service = FirestoreService(firebaseReady: firebaseReady);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.contactUs),
        actions: const [LanguageSwitchButton()],
      ),
      body: StreamBuilder<SamajInfoModel>(
        stream: service.watchSamajInfo(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const ShimmerLoadingList(itemCount: 3, height: 110);
          }

          final info = snapshot.data;
          if (info == null) {
            return const EmptyStateWidget(icon: Icons.call_outlined);
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Samaj Title Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.secondaryMaroon, AppColors.primarySaffron],
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.appTitle,
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.appTagline,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.creamBackground,
                          ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Address Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            color: AppColors.secondaryMaroon,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.officeAddress,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(color: AppColors.secondaryMaroon),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        info.address(isEnglish),
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
              ),

              // Phone & WhatsApp Card
              if (info.phone.trim().isNotEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.phone,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(color: AppColors.secondaryMaroon),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          info.phone,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () =>
                                    LaunchHelper.callPhone(context, info.phone),
                                icon: const Icon(Icons.call_rounded),
                                label: Text(l10n.call),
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
                                  info.whatsapp.isNotEmpty
                                      ? info.whatsapp
                                      : info.phone,
                                ),
                                icon: const Icon(Icons.chat_rounded),
                                label: Text(l10n.whatsapp),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

              // Email Card
              if (info.email.trim().isNotEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.emailLabel,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(color: AppColors.secondaryMaroon),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          info.email,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                LaunchHelper.sendEmail(context, info.email),
                            icon: const Icon(Icons.email_outlined),
                            label: Text(l10n.sendEmail),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
