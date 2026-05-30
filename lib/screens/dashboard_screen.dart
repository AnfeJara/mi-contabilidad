import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import '../models/transaction_model.dart';
import '../models/category.dart';
import '../utils/formatters.dart';
import '../widgets/transaction_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FinanceProvider>();
    return StreamBuilder<List<TransactionModel>>(
      stream: provider.transactionRepo.streamByMonth(provider.activeMonth),
      builder: (context, snap) {
        final transactions = snap.data ?? [];
        final income = transactions
            .where((t) => t.type == 'income')
            .fold(0.0, (s, t) => s + t.amount);
        final expense = transactions
            .where((t) => t.type == 'expense')
            .fold(0.0, (s, t) => s + t.amount);
        final balance = income - expense;

        return SingleChildScrollView(
          child: Column(
            children: [
              _BalanceHeader(balance: balance, income: income, expense: expense, provider: provider),
              if (transactions.isNotEmpty) ...[
                _ExpensePieChart(transactions: transactions),
                _LastSixMonthsChart(provider: provider),
              ],
              _RecentTransactions(transactions: transactions.take(5).toList(), provider: provider),
            ],
          ),
        );
      },
    );
  }
}

class _BalanceHeader extends StatelessWidget {
  final double balance, income, expense;
  final FinanceProvider provider;

  const _BalanceHeader({
    required this.balance,
    required this.income,
    required this.expense,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      color: Theme.of(context).colorScheme.primary,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left, color: Colors.white),
                  onPressed: () => provider.changeMonth(-1),
                ),
                Column(
                  children: [
                    Text(
                      formatMonth(provider.activeMonth),
                      style: const TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    Text(
                      formatCOP(balance),
                      style: const TextStyle(
                          color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                    ),
                    const Text('Balance del mes', style: TextStyle(color: Colors.white70)),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right, color: Colors.white),
                  onPressed: () => provider.changeMonth(1),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _SummaryChip(label: 'Ingresos', amount: income, color: Colors.greenAccent),
                _SummaryChip(label: 'Gastos', amount: expense, color: Colors.redAccent),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;

  const _SummaryChip({required this.label, required this.amount, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: TextStyle(color: color, fontSize: 12)),
        Text(formatCOP(amount),
            style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
      ],
    );
  }
}

class _ExpensePieChart extends StatelessWidget {
  final List<TransactionModel> transactions;

  const _ExpensePieChart({required this.transactions});

  @override
  Widget build(BuildContext context) {
    final expenses = transactions.where((t) => t.type == 'expense').toList();
    if (expenses.isEmpty) return const SizedBox.shrink();

    final Map<String, double> byCategory = {};
    final Map<String, Color> colors = {};
    for (final t in expenses) {
      byCategory[t.categoryName] = (byCategory[t.categoryName] ?? 0) + t.amount;
      final hex = t.categoryColor.replaceAll('#', '');
      colors[t.categoryName] = Color(int.parse('FF$hex', radix: 16));
    }

    final sections = byCategory.entries.map((e) {
      return PieChartSectionData(
        value: e.value,
        title: e.key,
        color: colors[e.key],
        radius: 80,
        titleStyle: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold),
      );
    }).toList();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Gastos por categoría', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            SizedBox(height: 200, child: PieChart(PieChartData(sections: sections, sectionsSpace: 2))),
          ],
        ),
      ),
    );
  }
}

class _LastSixMonthsChart extends StatelessWidget {
  final FinanceProvider provider;

  const _LastSixMonthsChart({required this.provider});

  @override
  Widget build(BuildContext context) {
    final months = List.generate(6, (i) {
      final m = provider.activeMonth;
      return DateTime(m.year, m.month - 5 + i);
    });

    return FutureBuilder<List<Map<String, double>>>(
      future: Future.wait(months.map((m) async {
        final start = DateTime(m.year, m.month, 1);
        final end = DateTime(m.year, m.month + 1, 1);
        final snap = await provider.transactionRepo
            .streamFiltered(from: start, to: end.subtract(const Duration(days: 1)))
            .first;
        final income = snap.where((t) => t.type == 'income').fold(0.0, (s, t) => s + t.amount);
        final expense = snap.where((t) => t.type == 'expense').fold(0.0, (s, t) => s + t.amount);
        return {'income': income, 'expense': expense};
      })),
      builder: (context, snap) {
        if (!snap.hasData) return const SizedBox.shrink();
        final data = snap.data!;
        final maxY = data.fold(0.0, (m, d) => [m, d['income']!, d['expense']!].reduce((a, b) => a > b ? a : b));

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Últimos 6 meses', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 12),
                SizedBox(
                  height: 200,
                  child: BarChart(BarChartData(
                    maxY: maxY * 1.2,
                    barGroups: List.generate(6, (i) => BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(toY: data[i]['income']!, color: Colors.green, width: 10),
                        BarChartRodData(toY: data[i]['expense']!, color: Colors.red, width: 10),
                      ],
                    )),
                    titlesData: FlTitlesData(
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (val, meta) => Text(
                            months[val.toInt()].month.toString().padLeft(2, '0'),
                            style: const TextStyle(fontSize: 10),
                          ),
                        ),
                      ),
                      leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    gridData: FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                  )),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _LegendDot(color: Colors.green, label: 'Ingresos'),
                    const SizedBox(width: 16),
                    _LegendDot(color: Colors.red, label: 'Gastos'),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 4),
      Text(label, style: const TextStyle(fontSize: 12)),
    ]);
  }
}

class _RecentTransactions extends StatelessWidget {
  final List<TransactionModel> transactions;
  final FinanceProvider provider;

  const _RecentTransactions({required this.transactions, required this.provider});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Text('Últimas transacciones',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ),
        if (transactions.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('No hay transacciones este mes', style: TextStyle(color: Colors.grey)),
          )
        else
          ...transactions.map((t) => TransactionCard(
                transaction: t,
                onDelete: () => provider.transactionRepo.delete(t.id),
              )),
        const SizedBox(height: 16),
      ],
    );
  }
}
