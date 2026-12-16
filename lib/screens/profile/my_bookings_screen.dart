import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/bilingual_helper.dart';
import '../../core/utils/launch_helper.dart';
import '../../data/sample_samaj_data.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/app_preferences_provider.dart';
import '../../providers/locale_provider.dart';
import '../../widgets/empty_state_widget.dart';

/// Displays user's Vadi bookings and lets members log new booking inquiries.
class MyBookingsScreen extends StatelessWidget {
  const MyBookingsScreen({super.key});

  Future<void> _showAddBookingDialog(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    final formKey = GlobalKey<FormState>();
    final purposeController = TextEditingController();
    final hallController = TextEditingController(
      text: l10n.localeName == 'en' ? 'Main Samaj Hall' : 'સમાજ વાડી મુખ્ય હોલ',
    );
    final notesController = TextEditingController();
    var selectedDate = DateTime.now().add(const Duration(days: 14));

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final isEnglish = ctx.read<LocaleProvider>().isEnglish;
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              16,
              20,
              MediaQuery.viewInsetsOf(ctx).bottom + 24,
            ),
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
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
                    const SizedBox(height: 14),
                    Text(
                      l10n.addBooking,
                      style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                            color: AppColors.secondaryMaroon,
                          ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: purposeController,
                      decoration: InputDecoration(
                        labelText: l10n.bookingPurpose,
                        prefixIcon: const Icon(Icons.celebration_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? l10n.requiredField
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: hallController,
                      decoration: InputDecoration(
                        labelText: l10n.hallSectionLabel,
                        prefixIcon: const Icon(Icons.villa_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? l10n.requiredField
                          : null,
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: selectedDate,
                          firstDate: DateTime.now(),
                          lastDate:
                              DateTime.now().add(const Duration(days: 730)),
                        );
                        if (picked != null) {
                          setModalState(() => selectedDate = picked);
                        }
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: l10n.dateLabel,
                          prefixIcon: const Icon(Icons.calendar_month_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          BilingualHelper.formatDate(
                            selectedDate,
                            isEnglish: isEnglish,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: notesController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: l10n.noteLabel,
                        prefixIcon: const Icon(Icons.notes_rounded),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        if (!formKey.currentState!.validate()) return;
                        ctx.read<AppPreferencesProvider>().addBooking(
                              UserBookingItem(
                                id: 'b_${DateTime.now().millisecondsSinceEpoch}',
                                purpose: purposeController.text.trim(),
                                dateIso: selectedDate.toIso8601String(),
                                hallSection: hallController.text.trim(),
                                status: 'pending',
                                notes: notesController.text.trim(),
                              ),
                            );
                        Navigator.of(ctx).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.savedSuccess)),
                        );
                      },
                      icon: const Icon(Icons.check_circle_outline_rounded),
                      label: Text(l10n.save),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isEnglish = context.watch<LocaleProvider>().isEnglish;
    final prefs = context.watch<AppPreferencesProvider>();
    final bookings = prefs.bookings;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.myBookings)),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primarySaffron,
        foregroundColor: Colors.white,
        onPressed: () => _showAddBookingDialog(context, l10n),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.addBooking),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        children: [
          if (bookings.isEmpty)
            EmptyStateWidget(
              icon: Icons.event_busy_outlined,
              message: l10n.noBookingsYet,
            )
          else
            ...bookings.map((booking) {
              final isConfirmed = booking.status == 'confirmed';
              final statusColor = isConfirmed
                  ? AppColors.accentGreen
                  : AppColors.primaryDark;
              return Card(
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
                              color: statusColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              isConfirmed
                                  ? l10n.bookingStatusConfirmed
                                  : l10n.bookingStatusPending,
                              style: TextStyle(
                                color: statusColor,
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            BilingualHelper.formatDate(
                              booking.date,
                              isEnglish: isEnglish,
                            ),
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          IconButton(
                            tooltip: l10n.delete,
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 20,
                              color: AppColors.errorRed,
                            ),
                            onPressed: () => prefs.removeBooking(booking.id),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        booking.purpose,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: AppColors.secondaryMaroon,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.villa_outlined,
                            size: 16,
                            color: AppColors.primaryDark,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              booking.hallSection,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                      if (booking.notes.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          booking.notes,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppColors.textMuted,
                                    fontSize: 13.5,
                                  ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
          const SizedBox(height: 10),
          // Quick Vadi Contact Card for official confirmation
          Card(
            color: AppColors.softTint,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: AppColors.secondaryMaroon,
                    child: Icon(Icons.call_rounded, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.callToBook,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: AppColors.secondaryMaroon,
                                  ),
                        ),
                        Text(
                          SampleSamajData.vadiInfo.contactPhone,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppColors.textMuted,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.call,
                    icon: const Icon(Icons.phone_in_talk_rounded,
                        color: AppColors.accentGreen),
                    onPressed: () => LaunchHelper.callPhone(
                      context,
                      SampleSamajData.vadiInfo.contactPhone,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
