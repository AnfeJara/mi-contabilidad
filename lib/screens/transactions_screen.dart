import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import '../models/transaction_model.dart';
import '../models/category.dart';
import '../widgets/transaction_card.dart';
import '../widgets/add_transaction_sheet.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  DateTime? _from;
  DateTime? _to;
  Category? _filterCategory;

  Future<void> _pickDate(bool isFrom) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => isFrom ? _from = picked : _to = picked);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<FinanceProvider>();
    return Scaffold(
      body: Column(
        children: [
          _FilterBar(
            from: _from,
            to: _to,
            filterCategory: _filterCategory,
            onFromTap: () => _pickDate(true),
            onToTap: () => _pickDate(false),
            onCategoryChanged: (c) => setState(() => _filterCategory = c),
            onClear: () => setState(() {
              _from = null;
              _to = null;
              _filterCategory = null;
            }),
            provider: provider,
          ),
          Expanded(
            child: StreamBuilder<List<TransactionModel>>(
              stream: provider.transactionRepo.streamFiltered(
                from: _from,
                to: _to,
                categoryId: _filterCategory?.id,
              ),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final transactions = snap.data ?? [];
                if (transactions.isEmpty) {
                  return const Center(
                    child: Text('No hay transacciones', style: TextStyle(color: Colors.grey)),
                  );
                }
                return ListView.builder(
                  itemCount: transactions.length,
                  itemBuilder: (_, i) => TransactionCard(
                    transaction: transactions[i],
                    onDelete: () => provider.transactionRepo.delete(transactions[i].id),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (_) => ChangeNotifierProvider.value(
            value: provider,
            child: const AddTransactionSheet(),
          ),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  final DateTime? from;
  final DateTime? to;
  final Category? filterCategory;
  final VoidCallback onFromTap;
  final VoidCallback onToTap;
  final ValueChanged<Category?> onCategoryChanged;
  final VoidCallback onClear;
  final FinanceProvider provider;

  const _FilterBar({
    required this.from,
    required this.to,
    required this.filterCategory,
    required this.onFromTap,
    required this.onToTap,
    required this.onCategoryChanged,
    required this.onClear,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          Expanded(
            child: ActionChip(
              label: Text(from == null ? 'Desde' : '${from!.day}/${from!.month}/${from!.year}'),
              avatar: const Icon(Icons.calendar_today, size: 14),
              onPressed: onFromTap,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: ActionChip(
              label: Text(to == null ? 'Hasta' : '${to!.day}/${to!.month}/${to!.year}'),
              avatar: const Icon(Icons.calendar_today, size: 14),
              onPressed: onToTap,
            ),
          ),
          const SizedBox(width: 4),
          StreamBuilder<List<Category>>(
            stream: provider.categoryRepo.streamAll(),
            builder: (context, snap) {
              final cats = snap.data ?? [];
              return DropdownButton<Category?>(
                value: filterCategory,
                hint: const Text('Cat.'),
                underline: const SizedBox.shrink(),
                items: [
                  const DropdownMenuItem(value: null, child: Text('Todas')),
                  ...cats.map((c) => DropdownMenuItem(value: c, child: Text(c.name))),
                ],
                onChanged: onCategoryChanged,
              );
            },
          ),
          IconButton(icon: const Icon(Icons.clear), onPressed: onClear),
        ],
      ),
    );
  }
}
