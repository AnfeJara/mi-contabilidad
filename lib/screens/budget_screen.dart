import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import '../models/category.dart';
import '../models/transaction_model.dart';
import '../widgets/budget_progress_card.dart';

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FinanceProvider>();
    return StreamBuilder<List<Category>>(
      stream: provider.categoryRepo.streamByType('expense'),
      builder: (context, catSnap) {
        final categories = catSnap.data ?? [];
        if (categories.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        return StreamBuilder<List<TransactionModel>>(
          stream: provider.transactionRepo.streamByMonth(provider.activeMonth),
          builder: (context, txSnap) {
            final transactions = txSnap.data ?? [];
            final Map<String, double> spentByCategory = {};
            for (final t in transactions.where((t) => t.type == 'expense')) {
              spentByCategory[t.categoryId] = (spentByCategory[t.categoryId] ?? 0) + t.amount;
            }

            return ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: categories.map((cat) {
                final spent = spentByCategory[cat.id] ?? 0;
                return BudgetProgressCard(
                  category: cat,
                  spent: spent,
                  onEditLimit: () => _showEditLimitDialog(context, cat, provider),
                );
              }).toList(),
            );
          },
        );
      },
    );
  }

  Future<void> _showEditLimitDialog(
      BuildContext context, Category category, FinanceProvider provider) async {
    final controller = TextEditingController(
      text: category.budgetLimit?.toInt().toString() ?? '',
    );
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Límite para ${category.name}'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(
            labelText: 'Límite mensual (COP)',
            border: OutlineInputBorder(),
            prefixText: '\$',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              final val = double.tryParse(controller.text);
              try {
                await provider.categoryRepo.update(category.id, {'budgetLimit': val});
              } catch (e) {
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }
}
