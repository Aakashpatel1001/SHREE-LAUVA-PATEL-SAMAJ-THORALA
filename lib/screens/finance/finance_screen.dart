import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/bilingual_helper.dart';
import '../../l10n/app_localizations.dart';
import '../../models/transaction_model.dart';
import '../../providers/locale_provider.dart';
import '../../services/firestore_service.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/language_switch_button.dart';
import '../../widgets/shimmer_loading.dart';

/// Screen 9: Income & Expense — Monthly/Yearly reports, totals, balance & chart.
class FinanceScreen extends StatefulWidget {
  const FinanceScreen({super.key, required this.firebaseReady});

  final bool firebaseReady;

  @override
  State<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends State<FinanceScreen> {
  bool _monthlyMode = false; // false = Yearly, true = Monthly
  int? _selectedYear;
  int? _selectedMonth;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isEnglish = context.watch<LocaleProvider>().isEnglish;
    final service = FirestoreService(firebaseReady: widget.firebaseReady);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.incomeExpense),
        actions: const [LanguageSwitchButton()],
      ),
      body: StreamBuilder<List<TransactionModel>>(
        stream: service.watchTransactions(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const ShimmerLoadingList(itemCount: 5, height: 110);
          }
          if (snapshot.hasError) {
            return EmptyStateWidget(
              icon: Icons.error_outline,
              message: snapshot.error.toString(),
            );
          }

          final all = snapshot.data ?? const <TransactionModel>[];
          if (all.isEmpty) {
            return const EmptyStateWidget(icon: Icons.bar_chart_rounded);
          }

          final years = all.map((t) => t.date.year).toSet().toList()
            ..sort((a, b) => b.compareTo(a));
          final activeYear = _selectedYear ?? years.first;

          final yearFiltered =
              all.where((t) => t.date.year == activeYear).toList();
          final months = yearFiltered.map((t) => t.date.month).toSet().toList()
            ..sort((a, b) => b.compareTo(a));
          final activeMonth =
              (_selectedMonth != null && months.contains(_selectedMonth))
                  ? _selectedMonth!
                  : (months.isNotEmpty ? months.first : DateTime.now().month);

          final displayed = _monthlyMode
              ? yearFiltered
                  .where((t) => t.date.month == activeMonth)
                  .toList()
              : yearFiltered;
          displayed.sort((a, b) => b.date.compareTo(a.date));

          final totalIncome = displayed
              .where((t) => t.isIncome)
              .fold<double>(0, (sum, t) => sum + t.amount);
          final totalExpense = displayed
              .where((t) => !t.isIncome)
              .fold<double>(0, (sum, t) => sum + t.amount);
          final balance = totalIncome - totalExpense;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Report Mode Segmented Switch (Yearly / Monthly)
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment<bool>(
                    value: false,
                    icon: const Icon(Icons.calendar_today_rounded),
                    label: Text(l10n.yearlyReport),
                  ),
                  ButtonSegment<bool>(
                    value: true,
                    icon: const Icon(Icons.date_range_rounded),
                    label: Text(l10n.monthlyReport),
                  ),
                ],
                selected: <bool>{_monthlyMode},
                onSelectionChanged: (selection) {
                  setState(() => _monthlyMode = selection.first);
                },
              ),

              const SizedBox(height: 12),

              // Year selector chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: years
                      .map(
                        (y) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(y.toString()),
                            selected: activeYear == y,
                            selectedColor: AppColors.softTint,
                            onSelected: (_) => setState(() {
                              _selectedYear = y;
                              _selectedMonth = null;
                            }),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),

              // Month selector chips when Monthly report is chosen
              if (_monthlyMode && months.isNotEmpty) ...[
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: months.map((m) {
                      final monthLabel = DateFormat.MMM(
                        isEnglish ? 'en_IN' : 'gu_IN',
                      ).format(DateTime(activeYear, m));
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(monthLabel),
                          selected: activeMonth == m,
                          selectedColor: AppColors.softTint,
                          onSelected: (_) => setState(() => _selectedMonth = m),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],

              const SizedBox(height: 14),

              // Net Balance Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.secondaryMaroon, Color(0xFFA83226)],
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.currentBalance,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.creamBackground,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      BilingualHelper.formatRupees(balance),
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Income & Expense Summary Row
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      title: l10n.totalIncome,
                      amount: BilingualHelper.formatRupees(totalIncome),
                      color: AppColors.accentGreen,
                      icon: Icons.arrow_downward_rounded,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatCard(
                      title: l10n.totalExpense,
                      amount: BilingualHelper.formatRupees(totalExpense),
                      color: AppColors.errorRed,
                      icon: Icons.arrow_upward_rounded,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // fl_chart Bar Chart: Income vs Expense
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.incomeVsExpense,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: AppColors.secondaryMaroon,
                            ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        height: 200,
                        child: _FinanceBarChart(
                          income: totalIncome,
                          expense: totalExpense,
                          incomeLabel: l10n.income,
                          expenseLabel: l10n.expense,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Transaction History List
              ...displayed.map(
                (tx) => Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    leading: CircleAvatar(
                      backgroundColor: (tx.isIncome
                              ? AppColors.accentGreen
                              : AppColors.errorRed)
                          .withValues(alpha: 0.14),
                      child: Icon(
                        tx.isIncome
                            ? Icons.add_rounded
                            : Icons.remove_rounded,
                        color: tx.isIncome
                            ? AppColors.accentGreen
                            : AppColors.errorRed,
                      ),
                    ),
                    title: Text(
                      tx.category(isEnglish),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (tx.note(isEnglish).isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            tx.note(isEnglish),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                        const SizedBox(height: 3),
                        Text(
                          BilingualHelper.formatDate(
                            tx.date,
                            isEnglish: isEnglish,
                          ),
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    trailing: Text(
                      '${tx.isIncome ? '+' : '-'} ${BilingualHelper.formatRupees(tx.amount)}',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: tx.isIncome
                            ? AppColors.accentGreen
                            : AppColors.errorRed,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.amount,
    required this.color,
    required this.icon,
  });

  final String title;
  final String amount;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
              amount,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: color,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FinanceBarChart extends StatelessWidget {
  const _FinanceBarChart({
    required this.income,
    required this.expense,
    required this.incomeLabel,
    required this.expenseLabel,
  });

  final double income;
  final double expense;
  final String incomeLabel;
  final String expenseLabel;

  @override
  Widget build(BuildContext context) {
    final maxValue = (income > expense ? income : expense);
    final topY = maxValue <= 0 ? 1000.0 : maxValue * 1.25;

    return BarChart(
      BarChartData(
        maxY: topY,
        alignment: BarChartAlignment.spaceEvenly,
        borderData: FlBorderData(show: false),
        gridData: const FlGridData(show: true, drawVerticalLine: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 56,
              getTitlesWidget: (value, _) => Text(
                NumberFormat.compact(locale: 'en_IN').format(value),
                style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 32,
              getTitlesWidget: (value, _) {
                final text = value.toInt() == 0 ? incomeLabel : expenseLabel;
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    text,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: [
          BarChartGroupData(
            x: 0,
            barRods: [
              BarChartRodData(
                toY: income,
                width: 38,
                color: AppColors.accentGreen,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(8),
                ),
              ),
            ],
          ),
          BarChartGroupData(
            x: 1,
            barRods: [
              BarChartRodData(
                toY: expense,
                width: 38,
                color: AppColors.errorRed,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
