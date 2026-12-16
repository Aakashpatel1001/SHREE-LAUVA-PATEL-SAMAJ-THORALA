import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/app_preferences_provider.dart';
import '../../widgets/empty_state_widget.dart';

/// Manages family members list saved locally inside User Profile.
class FamilyMembersScreen extends StatelessWidget {
  const FamilyMembersScreen({super.key});

  static const List<String> _bloodGroups = <String>[
    '',
    'A+',
    'A-',
    'B+',
    'B-',
    'O+',
    'O-',
    'AB+',
    'AB-',
  ];

  Future<void> _showMemberDialog(
    BuildContext context,
    AppLocalizations l10n, {
    FamilyMemberItem? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final relationCtrl = TextEditingController(text: existing?.relation ?? '');
    final mobileCtrl = TextEditingController(text: existing?.mobile ?? '');
    var bloodGroup = existing?.bloodGroup ?? '';

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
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
                    existing == null ? l10n.addFamilyMember : l10n.editRecord,
                    style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                          color: AppColors.secondaryMaroon,
                        ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.fullName,
                      prefixIcon: const Icon(Icons.person_outline_rounded),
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
                    controller: relationCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.relationLabel,
                      prefixIcon: const Icon(Icons.family_restroom_rounded),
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
                    controller: mobileCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: '${l10n.mobileNumber} (Optional)',
                      prefixIcon: const Icon(Icons.phone_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _bloodGroups.contains(bloodGroup)
                        ? bloodGroup
                        : '',
                    decoration: InputDecoration(
                      labelText: l10n.bloodGroupOptional,
                      prefixIcon: const Icon(Icons.bloodtype_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    items: _bloodGroups
                        .map(
                          (bg) => DropdownMenuItem<String>(
                            value: bg,
                            child: Text(bg.isEmpty ? '—' : bg),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setModalState(() => bloodGroup = value ?? '');
                    },
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      if (!formKey.currentState!.validate()) return;
                      ctx
                          .read<AppPreferencesProvider>()
                          .addOrUpdateFamilyMember(
                            FamilyMemberItem(
                              id: existing?.id ??
                                  'fm_${DateTime.now().millisecondsSinceEpoch}',
                              name: nameCtrl.text.trim(),
                              relation: relationCtrl.text.trim(),
                              mobile: mobileCtrl.text.trim(),
                              bloodGroup: bloodGroup,
                            ),
                          );
                      Navigator.of(ctx).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.savedSuccess)),
                      );
                    },
                    icon: const Icon(Icons.save_outlined),
                    label: Text(l10n.save),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final prefs = context.watch<AppPreferencesProvider>();
    final members = prefs.familyMembers;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.familyMembers)),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primarySaffron,
        foregroundColor: Colors.white,
        onPressed: () => _showMemberDialog(context, l10n),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: Text(l10n.addFamilyMember),
      ),
      body: members.isEmpty
          ? EmptyStateWidget(
              icon: Icons.family_restroom_outlined,
              message: l10n.noFamilyMembersYet,
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              itemCount: members.length,
              itemBuilder: (context, index) {
                final member = members[index];
                return Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    leading: CircleAvatar(
                      radius: 24,
                      backgroundColor: AppColors.softTint,
                      child: Text(
                        member.name.isNotEmpty
                            ? member.name.characters.first.toUpperCase()
                            : '?',
                        style: const TextStyle(
                          color: AppColors.secondaryMaroon,
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(
                            member.name,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        if (member.bloodGroup.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.errorRed.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              member.bloodGroup,
                              style: const TextStyle(
                                color: AppColors.errorRed,
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                              ),
                            ),
                          ),
                      ],
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 2),
                        Text(member.relation),
                        if (member.mobile.isNotEmpty)
                          Text(
                            member.mobile,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 13,
                            ),
                          ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: l10n.editRecord,
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          onPressed: () => _showMemberDialog(
                            context,
                            l10n,
                            existing: member,
                          ),
                        ),
                        IconButton(
                          tooltip: l10n.delete,
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 20,
                            color: AppColors.errorRed,
                          ),
                          onPressed: () =>
                              prefs.removeFamilyMember(member.id),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
