import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/bilingual_helper.dart';
import '../../l10n/app_localizations.dart';
import '../../models/donation_model.dart';
import '../../models/event_model.dart';
import '../../models/gallery_album_model.dart';
import '../../models/notice_model.dart';
import '../../models/samaj_info_model.dart';
import '../../models/team_member_model.dart';
import '../../models/transaction_model.dart';
import '../../models/vadi_model.dart';
import '../../providers/locale_provider.dart';
import '../../services/firestore_service.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/shimmer_loading.dart';

enum AdminSectionType {
  about,
  team,
  events,
  gallery,
  vadi,
  donations,
  finance,
  notices,
}

/// Manages Add / Edit / Delete operations for any Firestore collection.
class AdminCollectionScreen extends StatelessWidget {
  const AdminCollectionScreen({
    super.key,
    required this.firebaseReady,
    required this.section,
    required this.title,
  });

  final bool firebaseReady;
  final AdminSectionType section;
  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isEnglish = context.watch<LocaleProvider>().isEnglish;
    final service = FirestoreService(firebaseReady: firebaseReady);

    if (section == AdminSectionType.about) {
      return _SamajInfoEditorScreen(
        title: title,
        service: service,
        l10n: l10n,
      );
    }

    if (section == AdminSectionType.vadi) {
      return _VadiEditorScreen(
        title: title,
        service: service,
        l10n: l10n,
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primarySaffron,
        foregroundColor: Colors.white,
        onPressed: () => _openForm(context, service, null),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.addRecord),
      ),
      body: _buildListBody(context, service, isEnglish, l10n),
    );
  }

  Widget _buildListBody(
    BuildContext context,
    FirestoreService service,
    bool isEnglish,
    AppLocalizations l10n,
  ) {
    switch (section) {
      case AdminSectionType.team:
        return StreamBuilder<List<TeamMemberModel>>(
          stream: service.watchTeam(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const ShimmerLoadingList();
            final list = snapshot.data!;
            if (list.isEmpty) return const EmptyStateWidget();
            return _AdminRecordsList<TeamMemberModel>(
              items: list,
              titleOf: (m) => m.name(isEnglish),
              subtitleOf: (m) => '${m.role(isEnglish)} • ${m.termYear}',
              onEdit: (m) => _openForm(context, service, m),
              onDelete: (m) => _confirmDelete(context, service, 'team', m.id),
            );
          },
        );
      case AdminSectionType.events:
        return StreamBuilder<List<EventModel>>(
          stream: service.watchEvents(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const ShimmerLoadingList();
            final list = snapshot.data!;
            if (list.isEmpty) return const EmptyStateWidget();
            return _AdminRecordsList<EventModel>(
              items: list,
              titleOf: (e) => e.title(isEnglish),
              subtitleOf: (e) =>
                  '${BilingualHelper.formatDate(e.date, isEnglish: isEnglish)} • ${e.place(isEnglish)}',
              onEdit: (e) => _openForm(context, service, e),
              onDelete: (e) => _confirmDelete(context, service, 'events', e.id),
            );
          },
        );
      case AdminSectionType.gallery:
        return StreamBuilder<List<GalleryAlbumModel>>(
          stream: service.watchGallery(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const ShimmerLoadingList();
            final list = snapshot.data!;
            if (list.isEmpty) return const EmptyStateWidget();
            return _AdminRecordsList<GalleryAlbumModel>(
              items: list,
              titleOf: (g) => g.title(isEnglish),
              subtitleOf: (g) => '${g.imageUrls.length} ${l10n.photos}',
              onEdit: (g) => _openForm(context, service, g),
              onDelete: (g) =>
                  _confirmDelete(context, service, 'gallery', g.id),
            );
          },
        );
      case AdminSectionType.donations:
        return StreamBuilder<List<DonationModel>>(
          stream: service.watchDonations(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const ShimmerLoadingList();
            final list = snapshot.data!;
            if (list.isEmpty) return const EmptyStateWidget();
            return _AdminRecordsList<DonationModel>(
              items: list,
              titleOf: (d) => d.donorName(isEnglish),
              subtitleOf: (d) =>
                  '${BilingualHelper.formatRupees(d.amount)} • ${d.purpose(isEnglish)}',
              onEdit: (d) => _openForm(context, service, d),
              onDelete: (d) =>
                  _confirmDelete(context, service, 'donations', d.id),
            );
          },
        );
      case AdminSectionType.finance:
        return StreamBuilder<List<TransactionModel>>(
          stream: service.watchTransactions(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const ShimmerLoadingList();
            final list = snapshot.data!;
            if (list.isEmpty) return const EmptyStateWidget();
            return _AdminRecordsList<TransactionModel>(
              items: list,
              titleOf: (t) => t.category(isEnglish),
              subtitleOf: (t) =>
                  '${t.isIncome ? l10n.income : l10n.expense} • ${BilingualHelper.formatRupees(t.amount)}',
              onEdit: (t) => _openForm(context, service, t),
              onDelete: (t) =>
                  _confirmDelete(context, service, 'transactions', t.id),
            );
          },
        );
      case AdminSectionType.notices:
        return StreamBuilder<List<NoticeModel>>(
          stream: service.watchNotices(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const ShimmerLoadingList();
            final list = snapshot.data!;
            if (list.isEmpty) return const EmptyStateWidget();
            return _AdminRecordsList<NoticeModel>(
              items: list,
              titleOf: (n) => n.title(isEnglish),
              subtitleOf: (n) =>
                  BilingualHelper.formatDate(n.date, isEnglish: isEnglish),
              onEdit: (n) => _openForm(context, service, n),
              onDelete: (n) =>
                  _confirmDelete(context, service, 'notices', n.id),
            );
          },
        );
      case AdminSectionType.about:
      case AdminSectionType.vadi:
        return const SizedBox.shrink();
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    FirestoreService service,
    String collection,
    String id,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.confirmDelete),
        content: Text(l10n.confirmDeleteMsg),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.errorRed),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    try {
      await service.deleteDocument(collection, id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.deletedSuccess)),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  Future<void> _openForm(
    BuildContext context,
    FirestoreService service,
    Object? existing,
  ) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _GenericItemFormScreen(
          service: service,
          section: section,
          existing: existing,
        ),
      ),
    );
  }
}

class _AdminRecordsList<T> extends StatelessWidget {
  const _AdminRecordsList({
    required this.items,
    required this.titleOf,
    required this.subtitleOf,
    required this.onEdit,
    required this.onDelete,
  });

  final List<T> items;
  final String Function(T) titleOf;
  final String Function(T) subtitleOf;
  final ValueChanged<T> onEdit;
  final ValueChanged<T> onDelete;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final item = items[index];
        return Card(
          margin: EdgeInsets.zero,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 6,
            ),
            title: Text(
              titleOf(item),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            subtitle: Text(
              subtitleOf(item),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined, color: AppColors.primaryDark),
                  onPressed: () => onEdit(item),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: AppColors.errorRed),
                  onPressed: () => onDelete(item),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Add / Edit form for Team, Events, Gallery, Donations, Finance, and Notices.
class _GenericItemFormScreen extends StatefulWidget {
  const _GenericItemFormScreen({
    required this.service,
    required this.section,
    required this.existing,
  });

  final FirestoreService service;
  final AdminSectionType section;
  final Object? existing;

  @override
  State<_GenericItemFormScreen> createState() => _GenericItemFormScreenState();
}

class _GenericItemFormScreenState extends State<_GenericItemFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _field1Gu = TextEditingController();
  final _field1En = TextEditingController();
  final _field2Gu = TextEditingController();
  final _field2En = TextEditingController();
  final _field3Gu = TextEditingController();
  final _field3En = TextEditingController();
  final _phoneOrTerm = TextEditingController();
  final _extraText = TextEditingController();
  final _urlCtrl = TextEditingController();
  final _amountOrOrder = TextEditingController();

  DateTime _date = DateTime.now();
  bool _flag = true;
  String _txType = 'income';
  bool _saving = false;

  String? get _docId {
    final e = widget.existing;
    if (e is TeamMemberModel) return e.id;
    if (e is EventModel) return e.id;
    if (e is GalleryAlbumModel) return e.id;
    if (e is DonationModel) return e.id;
    if (e is TransactionModel) return e.id;
    if (e is NoticeModel) return e.id;
    return null;
  }

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e is TeamMemberModel) {
      _field1Gu.text = e.nameGu;
      _field1En.text = e.nameEn;
      _field2Gu.text = e.roleGu;
      _field2En.text = e.roleEn;
      _field3Gu.text = e.villageGu;
      _field3En.text = e.villageEn;
      _phoneOrTerm.text = e.phone;
      _extraText.text = e.termYear;
      _urlCtrl.text = e.photoUrl;
      _amountOrOrder.text = e.order.toString();
      _flag = e.isCurrent;
    } else if (e is EventModel) {
      _field1Gu.text = e.titleGu;
      _field1En.text = e.titleEn;
      _field2Gu.text = e.descriptionGu;
      _field2En.text = e.descriptionEn;
      _field3Gu.text = e.placeGu;
      _field3En.text = e.placeEn;
      _urlCtrl.text = e.photoUrls.join(', ');
      _date = e.date;
      _flag = e.isUpcoming;
    } else if (e is GalleryAlbumModel) {
      _field1Gu.text = e.albumTitleGu;
      _field1En.text = e.albumTitleEn;
      _urlCtrl.text = e.coverUrl;
      _extraText.text = e.imageUrls.join(', ');
    } else if (e is DonationModel) {
      _field1Gu.text = e.donorNameGu;
      _field1En.text = e.donorNameEn;
      _field2Gu.text = e.purposeGu;
      _field2En.text = e.purposeEn;
      _amountOrOrder.text = e.amount.toStringAsFixed(0);
      _date = e.date;
    } else if (e is TransactionModel) {
      _txType = e.type;
      _field1Gu.text = e.categoryGu;
      _field1En.text = e.categoryEn;
      _field2Gu.text = e.noteGu;
      _field2En.text = e.noteEn;
      _amountOrOrder.text = e.amount.toStringAsFixed(0);
      _date = e.date;
    } else if (e is NoticeModel) {
      _field1Gu.text = e.titleGu;
      _field1En.text = e.titleEn;
      _field2Gu.text = e.bodyGu;
      _field2En.text = e.bodyEn;
      _date = e.date;
    }
  }

  @override
  void dispose() {
    _field1Gu.dispose();
    _field1En.dispose();
    _field2Gu.dispose();
    _field2En.dispose();
    _field3Gu.dispose();
    _field3En.dispose();
    _phoneOrTerm.dispose();
    _extraText.dispose();
    _urlCtrl.dispose();
    _amountOrOrder.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2035),
    );
    if (picked != null) setState(() => _date = picked);
  }

  List<String> _splitUrls(String raw) => raw
      .split(',')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _saving = true);

    try {
      late final String collection;
      late final Map<String, dynamic> data;

      switch (widget.section) {
        case AdminSectionType.team:
          collection = 'team';
          data = TeamMemberModel(
            id: _docId ?? '',
            nameGu: _field1Gu.text.trim(),
            nameEn: _field1En.text.trim(),
            roleGu: _field2Gu.text.trim(),
            roleEn: _field2En.text.trim(),
            villageGu: _field3Gu.text.trim(),
            villageEn: _field3En.text.trim(),
            phone: _phoneOrTerm.text.trim(),
            photoUrl: _urlCtrl.text.trim(),
            order: int.tryParse(_amountOrOrder.text.trim()) ?? 1,
            isCurrent: _flag,
            termYear: _extraText.text.trim(),
          ).toMap();
        case AdminSectionType.events:
          collection = 'events';
          data = EventModel(
            id: _docId ?? '',
            titleGu: _field1Gu.text.trim(),
            titleEn: _field1En.text.trim(),
            descriptionGu: _field2Gu.text.trim(),
            descriptionEn: _field2En.text.trim(),
            placeGu: _field3Gu.text.trim(),
            placeEn: _field3En.text.trim(),
            date: _date,
            photoUrls: _splitUrls(_urlCtrl.text),
            isUpcoming: _flag,
          ).toMap();
        case AdminSectionType.gallery:
          collection = 'gallery';
          data = GalleryAlbumModel(
            id: _docId ?? '',
            albumTitleGu: _field1Gu.text.trim(),
            albumTitleEn: _field1En.text.trim(),
            coverUrl: _urlCtrl.text.trim(),
            imageUrls: _splitUrls(_extraText.text),
          ).toMap();
        case AdminSectionType.donations:
          collection = 'donations';
          data = DonationModel(
            id: _docId ?? '',
            donorNameGu: _field1Gu.text.trim(),
            donorNameEn: _field1En.text.trim(),
            purposeGu: _field2Gu.text.trim(),
            purposeEn: _field2En.text.trim(),
            amount: double.tryParse(_amountOrOrder.text.trim()) ?? 0,
            date: _date,
          ).toMap();
        case AdminSectionType.finance:
          collection = 'transactions';
          data = TransactionModel(
            id: _docId ?? '',
            type: _txType,
            amount: double.tryParse(_amountOrOrder.text.trim()) ?? 0,
            date: _date,
            categoryGu: _field1Gu.text.trim(),
            categoryEn: _field1En.text.trim(),
            noteGu: _field2Gu.text.trim(),
            noteEn: _field2En.text.trim(),
          ).toMap();
        case AdminSectionType.notices:
          collection = 'notices';
          data = NoticeModel(
            id: _docId ?? '',
            titleGu: _field1Gu.text.trim(),
            titleEn: _field1En.text.trim(),
            bodyGu: _field2Gu.text.trim(),
            bodyEn: _field2En.text.trim(),
            date: _date,
          ).toMap();
        case AdminSectionType.about:
        case AdminSectionType.vadi:
          return;
      }

      await widget.service.saveDocument(collection, _docId, data);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.savedSuccess)),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isEdit = widget.existing != null;
    final isEnglish = context.watch<LocaleProvider>().isEnglish;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? l10n.editRecord : l10n.addRecord)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (widget.section == AdminSectionType.finance) ...[
              DropdownButtonFormField<String>(
                initialValue: _txType,
                decoration: InputDecoration(labelText: l10n.recordType),
                items: [
                  DropdownMenuItem(value: 'income', child: Text(l10n.income)),
                  DropdownMenuItem(value: 'expense', child: Text(l10n.expense)),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _txType = v);
                },
              ),
              const SizedBox(height: 12),
            ],

            // Field 1 (Name / Title / Donor / Category)
            _input(
              _field1Gu,
              widget.section == AdminSectionType.team ||
                      widget.section == AdminSectionType.donations
                  ? l10n.nameGu
                  : (widget.section == AdminSectionType.finance
                      ? '${l10n.category} (ગુજરાતી)'
                      : l10n.titleGu),
              required: true,
              l10n: l10n,
            ),
            _input(
              _field1En,
              widget.section == AdminSectionType.team ||
                      widget.section == AdminSectionType.donations
                  ? l10n.nameEn
                  : (widget.section == AdminSectionType.finance
                      ? '${l10n.category} (English)'
                      : l10n.titleEn),
              l10n: l10n,
            ),

            // Field 2 (Role / Description / Purpose / Note / Body)
            if (widget.section != AdminSectionType.gallery) ...[
              _input(
                _field2Gu,
                widget.section == AdminSectionType.team
                    ? l10n.roleGu
                    : (widget.section == AdminSectionType.donations
                        ? '${l10n.purpose} (ગુજરાતી)'
                        : l10n.descriptionGu),
                maxLines: widget.section == AdminSectionType.team ? 1 : 3,
                l10n: l10n,
              ),
              _input(
                _field2En,
                widget.section == AdminSectionType.team
                    ? l10n.roleEn
                    : (widget.section == AdminSectionType.donations
                        ? '${l10n.purpose} (English)'
                        : l10n.descriptionEn),
                maxLines: widget.section == AdminSectionType.team ? 1 : 3,
                l10n: l10n,
              ),
            ],

            // Field 3 (Village for Team / Place for Events)
            if (widget.section == AdminSectionType.team ||
                widget.section == AdminSectionType.events) ...[
              _input(
                _field3Gu,
                widget.section == AdminSectionType.team
                    ? '${l10n.village} (ગુજરાતી)'
                    : '${l10n.place} (ગુજરાતી)',
                l10n: l10n,
              ),
              _input(
                _field3En,
                widget.section == AdminSectionType.team
                    ? '${l10n.village} (English)'
                    : '${l10n.place} (English)',
                l10n: l10n,
              ),
            ],

            if (widget.section == AdminSectionType.team) ...[
              _input(_phoneOrTerm, l10n.phone, l10n: l10n),
              _input(_extraText, l10n.termYear, l10n: l10n),
              _input(
                _amountOrOrder,
                'Order (1, 2, 3...)',
                keyboardType: TextInputType.number,
                l10n: l10n,
              ),
              _input(_urlCtrl, l10n.imageUrl, l10n: l10n),
              SwitchListTile(
                value: _flag,
                title: Text(l10n.isCurrentMember),
                onChanged: (v) => setState(() => _flag = v),
              ),
            ],

            if (widget.section == AdminSectionType.events) ...[
              _input(_urlCtrl, l10n.imageUrlsComma, maxLines: 2, l10n: l10n),
              SwitchListTile(
                value: _flag,
                title: Text(l10n.isUpcomingEvent),
                onChanged: (v) => setState(() => _flag = v),
              ),
            ],

            if (widget.section == AdminSectionType.gallery) ...[
              _input(_urlCtrl, l10n.imageUrl, l10n: l10n),
              _input(_extraText, l10n.imageUrlsComma, maxLines: 3, l10n: l10n),
            ],

            if (widget.section == AdminSectionType.donations ||
                widget.section == AdminSectionType.finance)
              _input(
                _amountOrOrder,
                l10n.amountLabel,
                required: true,
                keyboardType: TextInputType.number,
                l10n: l10n,
              ),

            if (widget.section == AdminSectionType.events ||
                widget.section == AdminSectionType.donations ||
                widget.section == AdminSectionType.finance ||
                widget.section == AdminSectionType.notices) ...[
              const SizedBox(height: 6),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today_rounded),
                label: Text(
                  '${l10n.dateLabel}: ${BilingualHelper.formatDate(_date, isEnglish: isEnglish)}',
                ),
              ),
            ],

            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save_rounded),
              label: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }

  Widget _input(
    TextEditingController controller,
    String label, {
    required AppLocalizations l10n,
    bool required = false,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: required
            ? (v) => (v == null || v.trim().isEmpty) ? l10n.requiredField : null
            : null,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}

/// Editor for the single `samaj_info` document (History, Mission, Rules, Contact).
class _SamajInfoEditorScreen extends StatefulWidget {
  const _SamajInfoEditorScreen({
    required this.title,
    required this.service,
    required this.l10n,
  });

  final String title;
  final FirestoreService service;
  final AppLocalizations l10n;

  @override
  State<_SamajInfoEditorScreen> createState() => _SamajInfoEditorScreenState();
}

class _SamajInfoEditorScreenState extends State<_SamajInfoEditorScreen> {
  final _historyGu = TextEditingController();
  final _historyEn = TextEditingController();
  final _missionGu = TextEditingController();
  final _missionEn = TextEditingController();
  final _rulesGu = TextEditingController();
  final _rulesEn = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _addressGu = TextEditingController();
  final _addressEn = TextEditingController();
  bool _loaded = false;
  bool _saving = false;
  SamajInfoModel? _current;

  @override
  void dispose() {
    _historyGu.dispose();
    _historyEn.dispose();
    _missionGu.dispose();
    _missionEn.dispose();
    _rulesGu.dispose();
    _rulesEn.dispose();
    _phone.dispose();
    _email.dispose();
    _addressGu.dispose();
    _addressEn.dispose();
    super.dispose();
  }

  void _populate(SamajInfoModel info) {
    if (_loaded) return;
    _loaded = true;
    _current = info;
    _historyGu.text = info.historyGu;
    _historyEn.text = info.historyEn;
    _missionGu.text = info.missionGu;
    _missionEn.text = info.missionEn;
    _rulesGu.text = info.rulesGu;
    _rulesEn.text = info.rulesEn;
    _phone.text = info.phone;
    _email.text = info.email;
    _addressGu.text = info.addressGu;
    _addressEn.text = info.addressEn;
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final updated = SamajInfoModel(
        id: _current?.id ?? 'main',
        historyGu: _historyGu.text.trim(),
        historyEn: _historyEn.text.trim(),
        missionGu: _missionGu.text.trim(),
        missionEn: _missionEn.text.trim(),
        rulesGu: _rulesGu.text.trim(),
        rulesEn: _rulesEn.text.trim(),
        phone: _phone.text.trim(),
        whatsapp: _phone.text.trim(),
        email: _email.text.trim(),
        addressGu: _addressGu.text.trim(),
        addressEn: _addressEn.text.trim(),
        timeline: _current?.timeline ?? const <HistoryMilestone>[],
      );
      await widget.service.saveSamajInfo(updated);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.l10n.savedSuccess)),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: StreamBuilder<SamajInfoModel>(
        stream: widget.service.watchSamajInfo(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const ShimmerLoadingList();
          _populate(snapshot.data!);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _box(_historyGu, '${widget.l10n.history} (ગુજરાતી)', lines: 4),
              _box(_historyEn, '${widget.l10n.history} (English)', lines: 4),
              _box(_missionGu, '${widget.l10n.mission} (ગુજરાતી)', lines: 4),
              _box(_missionEn, '${widget.l10n.mission} (English)', lines: 4),
              _box(_rulesGu, '${widget.l10n.rulesBylaws} (ગુજરાતી)', lines: 4),
              _box(_rulesEn, '${widget.l10n.rulesBylaws} (English)', lines: 4),
              _box(_phone, widget.l10n.phone),
              _box(_email, widget.l10n.emailLabel),
              _box(_addressGu, '${widget.l10n.address} (ગુજરાતી)', lines: 2),
              _box(_addressEn, '${widget.l10n.address} (English)', lines: 2),
              const SizedBox(height: 10),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: const Icon(Icons.save_rounded),
                label: Text(widget.l10n.save),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _box(TextEditingController ctrl, String label, {int lines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        maxLines: lines,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}

/// Editor for the single `vadi` document.
class _VadiEditorScreen extends StatefulWidget {
  const _VadiEditorScreen({
    required this.title,
    required this.service,
    required this.l10n,
  });

  final String title;
  final FirestoreService service;
  final AppLocalizations l10n;

  @override
  State<_VadiEditorScreen> createState() => _VadiEditorScreenState();
}

class _VadiEditorScreenState extends State<_VadiEditorScreen> {
  final _descGu = TextEditingController();
  final _descEn = TextEditingController();
  final _addrGu = TextEditingController();
  final _addrEn = TextEditingController();
  final _mapLink = TextEditingController();
  final _rulesGu = TextEditingController();
  final _rulesEn = TextEditingController();
  final _chargesGu = TextEditingController();
  final _chargesEn = TextEditingController();
  final _contactGu = TextEditingController();
  final _contactEn = TextEditingController();
  final _contactPhone = TextEditingController();
  final _photos = TextEditingController();
  bool _loaded = false;
  bool _saving = false;
  String _docId = 'main';

  @override
  void dispose() {
    _descGu.dispose();
    _descEn.dispose();
    _addrGu.dispose();
    _addrEn.dispose();
    _mapLink.dispose();
    _rulesGu.dispose();
    _rulesEn.dispose();
    _chargesGu.dispose();
    _chargesEn.dispose();
    _contactGu.dispose();
    _contactEn.dispose();
    _contactPhone.dispose();
    _photos.dispose();
    super.dispose();
  }

  void _populate(VadiModel v) {
    if (_loaded) return;
    _loaded = true;
    _docId = v.id;
    _descGu.text = v.descriptionGu;
    _descEn.text = v.descriptionEn;
    _addrGu.text = v.addressGu;
    _addrEn.text = v.addressEn;
    _mapLink.text = v.mapLink;
    _rulesGu.text = v.rulesGu;
    _rulesEn.text = v.rulesEn;
    _chargesGu.text = v.chargesGu;
    _chargesEn.text = v.chargesEn;
    _contactGu.text = v.contactNameGu;
    _contactEn.text = v.contactNameEn;
    _contactPhone.text = v.contactPhone;
    _photos.text = v.photoUrls.join(', ');
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final urls = _photos.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      final model = VadiModel(
        id: _docId,
        descriptionGu: _descGu.text.trim(),
        descriptionEn: _descEn.text.trim(),
        addressGu: _addrGu.text.trim(),
        addressEn: _addrEn.text.trim(),
        mapLink: _mapLink.text.trim(),
        rulesGu: _rulesGu.text.trim(),
        rulesEn: _rulesEn.text.trim(),
        chargesGu: _chargesGu.text.trim(),
        chargesEn: _chargesEn.text.trim(),
        photoUrls: urls,
        contactNameGu: _contactGu.text.trim(),
        contactNameEn: _contactEn.text.trim(),
        contactPhone: _contactPhone.text.trim(),
      );
      await widget.service.saveDocument('vadi', _docId, model.toMap());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.l10n.savedSuccess)),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: StreamBuilder<VadiModel>(
        stream: widget.service.watchVadi(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const ShimmerLoadingList();
          _populate(snapshot.data!);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _box(_descGu, widget.l10n.descriptionGu, lines: 3),
              _box(_descEn, widget.l10n.descriptionEn, lines: 3),
              _box(_addrGu, '${widget.l10n.address} (ગુજરાતી)', lines: 2),
              _box(_addrEn, '${widget.l10n.address} (English)', lines: 2),
              _box(_mapLink, widget.l10n.mapLink),
              _box(_rulesGu, '${widget.l10n.bookingRules} (ગુજરાતી)', lines: 3),
              _box(_rulesEn, '${widget.l10n.bookingRules} (English)', lines: 3),
              _box(_chargesGu, '${widget.l10n.charges} (ગુજરાતી)', lines: 2),
              _box(_chargesEn, '${widget.l10n.charges} (English)', lines: 2),
              _box(_contactGu, '${widget.l10n.contactPerson} (ગુજરાતી)'),
              _box(_contactEn, '${widget.l10n.contactPerson} (English)'),
              _box(_contactPhone, widget.l10n.phone),
              _box(_photos, widget.l10n.imageUrlsComma, lines: 2),
              const SizedBox(height: 10),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: const Icon(Icons.save_rounded),
                label: Text(widget.l10n.save),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _box(TextEditingController ctrl, String label, {int lines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        maxLines: lines,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}
