import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import 'admin_screen.dart';
import 'app_state.dart';
import 'community_data.dart';
import 'ui_components.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key, this.firebaseIssue});

  final String? firebaseIssue;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  void _openCollection(
    String collection,
    String titleGu,
    String titleEn,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CollectionScreen(
          collection: collection,
          titleGu: titleGu,
          titleEn: titleEn,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final titles = <String>[
      tr('લૌવા પટેલ સમાજ', 'Lauva Patel Samaj'),
      tr('સમાજ વિશે', 'About the Samaj'),
      tr('કાર્યક્રમો', 'Events'),
      tr('દાન અને હિસાબ', 'Donations & accounts'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_selectedIndex]),
        actions: <Widget>[
          IconButton(
            tooltip: tr('ભાષા બદલો', 'Change language'),
            onPressed: () => useEnglish.value = !useEnglish.value,
            icon: const Icon(Icons.translate),
          ),
          IconButton(
            tooltip: tr('સમિતિ પ્રવેશ', 'Committee sign-in'),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => AdminScreen(firebaseIssue: widget.firebaseIssue),
              ),
            ),
            icon: const Icon(Icons.admin_panel_settings_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: <Widget>[
          if (!communityRepository.isConfigured || widget.firebaseIssue != null)
            FirebaseNotice(issue: widget.firebaseIssue),
          Expanded(
            child: IndexedStack(
              index: _selectedIndex,
              children: <Widget>[
                HomeScreen(
                  onOpen: _openCollection,
                  onAbout: () => setState(() => _selectedIndex = 1),
                  onEvents: () => setState(() => _selectedIndex = 2),
                  onFunds: () => setState(() => _selectedIndex = 3),
                ),
                CollectionScreen(
                  collection: 'about',
                  titleGu: 'સમાજ વિશે',
                  titleEn: 'About the Samaj',
                  embedded: true,
                ),
                CollectionScreen(
                  collection: 'events',
                  titleGu: 'કાર્યક્રમો',
                  titleEn: 'Events',
                  embedded: true,
                ),
                const FinanceScreen(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: <NavigationDestination>[
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: tr('હોમ', 'Home'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.account_balance_outlined),
            selectedIcon: const Icon(Icons.account_balance),
            label: tr('સમાજ', 'Samaj'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.event_outlined),
            selectedIcon: const Icon(Icons.event),
            label: tr('કાર્યક્રમો', 'Events'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: const Icon(Icons.account_balance_wallet),
            label: tr('હિસાબ', 'Accounts'),
          ),
        ],
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    required this.onOpen,
    required this.onAbout,
    required this.onEvents,
    required this.onFunds,
    super.key,
  });

  final void Function(String, String, String) onOpen;
  final VoidCallback onAbout;
  final VoidCallback onEvents;
  final VoidCallback onFunds;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              colors: <Color>[Color(0xFFE77924), Color(0xFFF2A24E)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Icon(Icons.diversity_3, color: Colors.white, size: 36),
              const SizedBox(height: 16),
              Text(
                tr('લૌવા પટેલ સમાજ, થોરાળા', 'Lauva Patel Samaj, Thorala'),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                tr('એકતા • સંસ્કાર • સેવા', 'Unity • Values • Service'),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                    ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SectionHeading(
          title: tr('ઝડપી માહિતી', 'Quick links'),
          actionLabel: tr('સમાજ વિશે', 'About'),
          onAction: onAbout,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: <Widget>[
            _QuickLink(
              icon: Icons.info_outline,
              label: tr('સમાજ વિશે', 'About us'),
              onTap: onAbout,
            ),
            _QuickLink(
              icon: Icons.holiday_village_outlined,
              label: tr('વાડી', 'Vadi'),
              onTap: () => onOpen('vadi', 'વાડીની માહિતી', 'Vadi details'),
            ),
            _QuickLink(
              icon: Icons.groups_outlined,
              label: tr('સમિતિ', 'Committee'),
              onTap: () =>
                  onOpen('committee', 'સમિતિ', 'Committee'),
            ),
            _QuickLink(
              icon: Icons.photo_library_outlined,
              label: tr('ફોટો ગેલેરી', 'Photo gallery'),
              onTap: () => onOpen('gallery', 'ફોટો ગેલેરી', 'Photo gallery'),
            ),
            _QuickLink(
              icon: Icons.account_balance_wallet_outlined,
              label: tr('દાન અને હિસાબ', 'Donations & accounts'),
              onTap: onFunds,
            ),
          ],
        ),
        const SizedBox(height: 24),
        SectionHeading(
          title: tr('સમાજના સમાચાર', 'Community notices'),
          actionLabel: tr('બધા જુઓ', 'View all'),
          onAction: () =>
              onOpen('notices', 'સમાજના સમાચાર', 'Community notices'),
        ),
        const SizedBox(height: 8),
        const EntryPreview(collection: 'notices'),
        const SizedBox(height: 20),
        SectionHeading(
          title: tr('આગામી કાર્યક્રમો', 'Upcoming events'),
          actionLabel: tr('બધા જુઓ', 'View all'),
          onAction: onEvents,
        ),
        const SizedBox(height: 8),
        const EntryPreview(collection: 'events'),
      ],
    );
  }
}

class _QuickLink extends StatelessWidget {
  const _QuickLink({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 108,
      child: Card(
        margin: EdgeInsets.zero,
        color: const Color(0xFFF6F0E7),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
            child: Column(
              children: <Widget>[
                Icon(icon, color: const Color(0xFF217347), size: 28),
                const SizedBox(height: 8),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SectionHeading extends StatelessWidget {
  const SectionHeading({
    required this.title,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
        if (actionLabel != null)
          TextButton(onPressed: onAction, child: Text(actionLabel!)),
      ],
    );
  }
}

class EntryPreview extends StatelessWidget {
  const EntryPreview({required this.collection, super.key});

  final String collection;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<CommunityEntry>>(
      stream: communityRepository.watch(collection),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return DataMessage(
            icon: Icons.error_outline,
            message: tr(
              'માહિતી લોડ થઈ શકી નથી. ઇન્ટરનેટ અને Firebase તપાસો.',
              'Could not load content. Check the connection and Firebase setup.',
            ),
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),
          );
        }

        final entries = List<CommunityEntry>.of(
          snapshot.data ?? const <CommunityEntry>[],
        );
        if (collection == 'events') {
          entries.removeWhere((entry) => !_isUpcoming(entry.date));
        }
        entries.sort((a, b) {
          final left = a.date ?? DateTime(0);
          final right = b.date ?? DateTime(0);
          return collection == 'events'
              ? left.compareTo(right)
              : right.compareTo(left);
        });
        if (entries.isEmpty) {
          return DataMessage(
            icon: Icons.inbox_outlined,
            message: tr(
              'હજુ કોઈ માહિતી પ્રકાશિત થઈ નથી.',
              'No information has been published yet.',
            ),
          );
        }
        return Column(
          children: entries
              .take(3)
              .map((entry) => CommunityEntryCard(entry: entry))
              .toList(),
        );
      },
    );
  }
}

class CollectionScreen extends StatelessWidget {
  const CollectionScreen({
    required this.collection,
    required this.titleGu,
    required this.titleEn,
    this.embedded = false,
    super.key,
  });

  final String collection;
  final String titleGu;
  final String titleEn;
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: embedded
          ? null
          : AppBar(
              title: Text(tr(titleGu, titleEn)),
              actions: const <Widget>[LanguageButton()],
            ),
      body: Column(
        children: <Widget>[
          if (!embedded && !communityRepository.isConfigured)
            const FirebaseNotice(),
          Expanded(
            child: StreamBuilder<List<CommunityEntry>>(
              stream: communityRepository.watch(collection),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return DataMessage(
                    icon: Icons.error_outline,
                    message: tr(
                      'માહિતી લોડ થઈ શકી નથી. કૃપા કરીને ફરી પ્રયાસ કરો.',
                      'Could not load this information. Please try again.',
                    ),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final entries = List<CommunityEntry>.of(
                  snapshot.data ?? const <CommunityEntry>[],
                );
                entries.sort((a, b) {
                  final left = a.date ?? DateTime(0);
                  final right = b.date ?? DateTime(0);
                  if (collection != 'events') return right.compareTo(left);
                  final leftUpcoming = _isUpcoming(a.date);
                  final rightUpcoming = _isUpcoming(b.date);
                  if (leftUpcoming != rightUpcoming) {
                    return leftUpcoming ? -1 : 1;
                  }
                  return leftUpcoming
                      ? left.compareTo(right)
                      : right.compareTo(left);
                });
                if (entries.isEmpty) {
                  return DataMessage(
                    icon: collection == 'gallery'
                        ? Icons.photo_library_outlined
                        : Icons.inbox_outlined,
                    message: tr(
                      'આ વિભાગમાં હજી માહિતી ઉમેરવામાં આવી નથી.',
                      'There is no information in this section yet.',
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: entries.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) => CommunityEntryCard(
                    entry: entries[index],
                    showPhone: collection == 'committee',
                    showMap: collection == 'vadi',
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

bool _isUpcoming(DateTime? date) {
  if (date == null) return false;
  final today = DateTime.now();
  return !date.isBefore(DateTime(today.year, today.month, today.day));
}

class CommunityEntryCard extends StatelessWidget {
  const CommunityEntryCard({
    required this.entry,
    this.showPhone = false,
    this.showMap = false,
    super.key,
  });

  final CommunityEntry entry;
  final bool showPhone;
  final bool showMap;

  Future<void> _openLink(BuildContext context, Uri uri) async {
    if (!uri.hasScheme ||
        !(const <String>{'http', 'https', 'tel'}).contains(uri.scheme)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr('આ લિંક માન્ય નથી.', 'This link is not valid.'),
          ),
        ),
      );
      return;
    }

    final opened = await launchUrl(uri);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr('લિંક ખોલી શકાઈ નથી.', 'Could not open the link.'),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = entry.title(useEnglish.value);
    final body = entry.body(useEnglish.value);
    final mapUri = Uri.tryParse(entry.mapsUrl);
    final dateText = entry.date == null
        ? ''
        : DateFormat.yMMMd(useEnglish.value ? 'en_IN' : 'gu_IN')
            .format(entry.date!);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (entry.imageUrl.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  entry.imageUrl,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 180,
                    color: const Color(0xFFF6F0E7),
                    child: const Center(
                      child: Icon(Icons.broken_image_outlined, size: 36),
                    ),
                  ),
                ),
              ),
            if (entry.imageUrl.isNotEmpty) const SizedBox(height: 12),
            if (title.isNotEmpty)
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            if (entry.role(useEnglish.value).isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Text(entry.role(useEnglish.value)),
              ),
            if (entry.term.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Text(entry.term),
              ),
            if (body.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(body, style: const TextStyle(fontSize: 16)),
              ),
            if (dateText.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  dateText,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            if (showPhone && entry.phone.isNotEmpty)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => _openLink(
                    context,
                    Uri(scheme: 'tel', path: entry.phone),
                  ),
                  icon: const Icon(Icons.call_outlined),
                  label: Text(entry.phone),
                ),
              ),
            if (showMap && entry.mapsUrl.isNotEmpty && mapUri != null)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => _openLink(context, mapUri),
                  icon: const Icon(Icons.map_outlined),
                  label: Text(tr('નકશામાં જુઓ', 'Open map')),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class FinanceScreen extends StatefulWidget {
  const FinanceScreen({super.key});

  @override
  State<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends State<FinanceScreen> {
  bool _yearly = false;
  int _month = DateTime.now().month;

  bool _matchesPeriod(CommunityEntry entry, int year) {
    final date = entry.date;
    return date != null &&
        date.year == year &&
        (_yearly || date.month == _month);
  }

  double _total(List<CommunityEntry> entries, int year) => entries
      .where((entry) => _matchesPeriod(entry, year))
      .fold(0, (total, entry) => total + entry.amount);

  double _allTimeTotal(List<CommunityEntry> entries) =>
      entries.fold(0, (total, entry) => total + entry.amount);

  @override
  Widget build(BuildContext context) {
    final year = DateTime.now().year;
    final locale = useEnglish.value ? 'en_IN' : 'gu_IN';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: <Widget>[
        if (!communityRepository.isConfigured) const FirebaseNotice(),
        Text(
          tr('નાણાકીય અહેવાલ', 'Financial report'),
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: <Widget>[
            ChoiceChip(
              label: Text(tr('માસિક', 'Monthly')),
              selected: !_yearly,
              onSelected: (_) => setState(() => _yearly = false),
            ),
            ChoiceChip(
              label: Text(tr('વાર્ષિક', 'Yearly')),
              selected: _yearly,
              onSelected: (_) => setState(() => _yearly = true),
            ),
            if (!_yearly)
              DropdownButton<int>(
                value: _month,
                items: List<DropdownMenuItem<int>>.generate(
                  12,
                  (index) => DropdownMenuItem<int>(
                    value: index + 1,
                    child: Text(
                      DateFormat.MMMM(locale).format(DateTime(year, index + 1)),
                    ),
                  ),
                ),
                onChanged: (value) {
                  if (value != null) setState(() => _month = value);
                },
              ),
          ],
        ),
        const SizedBox(height: 12),
        StreamBuilder<List<CommunityEntry>>(
          stream: communityRepository.watch('donations'),
          builder: (context, donationsSnapshot) {
            if (donationsSnapshot.hasError) {
              return DataMessage(
                icon: Icons.error_outline,
                message: tr(
                  'દાનની માહિતી લોડ થઈ શકી નથી.',
                  'Could not load donation records.',
                ),
              );
            }
            if (donationsSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final donations =
                donationsSnapshot.data ?? const <CommunityEntry>[];
            return StreamBuilder<List<CommunityEntry>>(
              stream: communityRepository.watch('expenses'),
              builder: (context, expensesSnapshot) {
                if (expensesSnapshot.hasError) {
                  return DataMessage(
                    icon: Icons.error_outline,
                    message: tr(
                      'ખર્ચની માહિતી લોડ થઈ શકી નથી.',
                      'Could not load expense records.',
                    ),
                  );
                }
                if (expensesSnapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final expenses =
                    expensesSnapshot.data ?? const <CommunityEntry>[];
                final income = _total(donations, year);
                final expense = _total(expenses, year);
                final currentBalance =
                    _allTimeTotal(donations) - _allTimeTotal(expenses);
                final currency = NumberFormat.currency(
                  locale: 'en_IN',
                  symbol: '₹',
                  decimalDigits: 0,
                );
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Card(
                      color: const Color(0xFFF2F6F0),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _MoneyLine(
                              label: tr('કુલ આવક', 'Total income'),
                              amount: currency.format(income),
                              color: const Color(0xFF217347),
                            ),
                            const SizedBox(height: 10),
                            _MoneyLine(
                              label: tr('કુલ ખર્ચ', 'Total expenses'),
                              amount: currency.format(expense),
                              color: const Color(0xFFB34331),
                            ),
                            const Divider(height: 24),
                            _MoneyLine(
                              label: tr('હાલનું બેલેન્સ', 'Current balance'),
                              amount: currency.format(currentBalance),
                              color: const Color(0xFF29251F),
                              bold: true,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    SectionHeading(title: tr('દાનની યાદી', 'Donations')),
                    if (donations.isEmpty)
                      DataMessage(
                        icon: Icons.volunteer_activism_outlined,
                        message: tr(
                          'હજુ દાનની માહિતી ઉમેરાઈ નથી.',
                          'No donations have been added yet.',
                        ),
                      )
                    else
                      ..._periodEntries(donations, year).map(
                        (entry) => _FinanceEntry(
                          entry: entry,
                          amount: currency.format(entry.amount),
                        ),
                      ),
                    const SizedBox(height: 12),
                    SectionHeading(title: tr('ખર્ચની યાદી', 'Expenses')),
                    if (expenses.isEmpty)
                      DataMessage(
                        icon: Icons.receipt_long_outlined,
                        message: tr(
                          'હજુ ખર્ચની માહિતી ઉમેરાઈ નથી.',
                          'No expenses have been added yet.',
                        ),
                      )
                    else
                      ..._periodEntries(expenses, year).map(
                        (entry) => _FinanceEntry(
                          entry: entry,
                          amount: currency.format(entry.amount),
                          expense: true,
                        ),
                      ),
                  ],
                );
              },
            );
          },
        ),
      ],
    );
  }

  List<CommunityEntry> _periodEntries(
    List<CommunityEntry> entries,
    int year,
  ) {
    final result =
        entries.where((entry) => _matchesPeriod(entry, year)).toList();
    result.sort(
      (a, b) => (b.date ?? DateTime(0)).compareTo(a.date ?? DateTime(0)),
    );
    return result;
  }
}

class _MoneyLine extends StatelessWidget {
  const _MoneyLine({
    required this.label,
    required this.amount,
    required this.color,
    this.bold = false,
  });

  final String label;
  final String amount;
  final Color color;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      color: color,
      fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
      fontSize: bold ? 18 : 16,
    );
    return Row(
      children: <Widget>[
        Expanded(child: Text(label, style: style)),
        Text(amount, style: style),
      ],
    );
  }
}

class _FinanceEntry extends StatelessWidget {
  const _FinanceEntry({
    required this.entry,
    required this.amount,
    this.expense = false,
  });

  final CommunityEntry entry;
  final String amount;
  final bool expense;

  @override
  Widget build(BuildContext context) {
    final date = entry.date == null
        ? ''
        : DateFormat.yMMMd(useEnglish.value ? 'en_IN' : 'gu_IN')
            .format(entry.date!);
    final title = entry.donorName.isNotEmpty
        ? entry.donorName
        : entry.title(useEnglish.value);
    return Card(
      child: ListTile(
        leading: Icon(
          expense ? Icons.receipt_long_outlined : Icons.volunteer_activism,
          color: expense ? const Color(0xFFB34331) : const Color(0xFF217347),
        ),
        title: Text(title.isEmpty ? tr('માહિતી', 'Record') : title),
        subtitle: Text(
          <String>[entry.body(useEnglish.value), date]
              .where((value) => value.isNotEmpty)
              .join(' • '),
        ),
        trailing: Text(
          amount,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: expense ? const Color(0xFFB34331) : const Color(0xFF217347),
          ),
        ),
      ),
    );
  }
}

