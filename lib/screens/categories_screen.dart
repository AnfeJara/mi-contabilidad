import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import '../models/category.dart';
import '../models/transaction_model.dart';
import '../widgets/transaction_card.dart';
import '../utils/formatters.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<FinanceProvider>();
    return StreamBuilder<List<Category>>(
      stream: provider.categoryRepo.streamAll(),
      builder: (context, snap) {
        final categories = snap.data ?? [];
        final incomes = categories.where((c) => c.type == 'income').toList();
        final expenses = categories.where((c) => c.type == 'expense').toList();

        return Scaffold(
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _SectionHeader(title: 'Ingresos', count: incomes.length),
              ...incomes.map((c) => _CategoryTile(category: c, provider: provider)),
              const SizedBox(height: 16),
              _SectionHeader(title: 'Gastos', count: expenses.length),
              ...expenses.map((c) => _CategoryTile(category: c, provider: provider)),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showAddCategorySheet(context, provider),
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }

  Future<void> _showAddCategorySheet(BuildContext context, FinanceProvider provider) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => ChangeNotifierProvider.value(
        value: provider,
        child: const _AddCategorySheet(),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;

  const _SectionHeader({required this.title, required this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(width: 8),
          Chip(
            label: Text('$count'),
            padding: EdgeInsets.zero,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ],
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final Category category;
  final FinanceProvider provider;

  const _CategoryTile({required this.category, required this.provider});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: category.colorValue.withOpacity(0.2),
          child: Icon(category.iconData, color: category.colorValue),
        ),
        title: Text(category.name),
        subtitle: category.budgetLimit != null
            ? Text('Límite: ${formatCOP(category.budgetLimit!)}')
            : const Text('Sin límite'),
        onTap: () => _showCategoryTransactions(context, category, provider),
      ),
    );
  }

  Future<void> _showCategoryTransactions(
      BuildContext context, Category category, FinanceProvider provider) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        builder: (_, controller) => _CategoryTransactionsSheet(
          category: category,
          provider: provider,
          scrollController: controller,
        ),
      ),
    );
  }
}

class _CategoryTransactionsSheet extends StatelessWidget {
  final Category category;
  final FinanceProvider provider;
  final ScrollController scrollController;

  const _CategoryTransactionsSheet({
    required this.category,
    required this.provider,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(category.name)),
      body: StreamBuilder<List<TransactionModel>>(
        stream: provider.transactionRepo.streamByCategory(category.id),
        builder: (context, snap) {
          final transactions = snap.data ?? [];
          if (transactions.isEmpty) {
            return const Center(child: Text('Sin transacciones'));
          }
          return ListView.builder(
            controller: scrollController,
            itemCount: transactions.length,
            itemBuilder: (_, i) => TransactionCard(
              transaction: transactions[i],
              onDelete: () => provider.transactionRepo.delete(transactions[i].id),
            ),
          );
        },
      ),
    );
  }
}

class _AddCategorySheet extends StatefulWidget {
  const _AddCategorySheet();

  @override
  State<_AddCategorySheet> createState() => _AddCategorySheetState();
}

class _AddCategorySheetState extends State<_AddCategorySheet> {
  final _nameController = TextEditingController();
  final _limitController = TextEditingController();
  String _type = 'expense';
  String _selectedIcon = 'category';
  String _selectedColor = '#9C27B0';

  static const _availableIcons = [
    'work', 'laptop', 'shopping_cart', 'directions_bus', 'movie',
    'bolt', 'savings', 'restaurant', 'home', 'local_hospital',
    'school', 'sports', 'flight', 'phone', 'category',
  ];

  static const _availableColors = [
    '#F44336', '#E91E63', '#9C27B0', '#3F51B5', '#2196F3',
    '#009688', '#4CAF50', '#8BC34A', '#FF9800', '#FF5722',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _limitController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_nameController.text.trim().isEmpty) return;
    final provider = context.read<FinanceProvider>();
    final limit = double.tryParse(_limitController.text);
    final category = Category(
      id: '',
      name: _nameController.text.trim(),
      type: _type,
      icon: _selectedIcon,
      color: _selectedColor,
      budgetLimit: _type == 'expense' ? limit : null,
      createdAt: Timestamp.now(),
    );
    try {
      await provider.categoryRepo.add(category);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16, right: 16, top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Nueva categoría', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'income', label: Text('INGRESO')),
                ButtonSegment(value: 'expense', label: Text('GASTO')),
              ],
              selected: {_type},
              onSelectionChanged: (val) => setState(() => _type = val.first),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nombre', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            if (_type == 'expense')
              TextField(
                controller: _limitController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Límite mensual (opcional)',
                  border: OutlineInputBorder(),
                  prefixText: '\$',
                ),
              ),
            const SizedBox(height: 12),
            const Text('Ícono:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _availableIcons.map((icon) {
                final selected = _selectedIcon == icon;
                return GestureDetector(
                  onTap: () => setState(() => _selectedIcon = icon),
                  child: CircleAvatar(
                    backgroundColor: selected
                        ? Theme.of(context).colorScheme.primary.withOpacity(0.2)
                        : Colors.grey.shade200,
                    child: Icon(
                      Category.iconMap[icon] ?? Icons.category,
                      color: selected ? Theme.of(context).colorScheme.primary : Colors.grey,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            const Text('Color:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _availableColors.map((hex) {
                final color = Color(int.parse('FF${hex.replaceAll('#', '')}', radix: 16));
                final selected = _selectedColor == hex;
                return GestureDetector(
                  onTap: () => setState(() => _selectedColor = hex),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: selected ? Border.all(color: Colors.black, width: 3) : null,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
              child: const Text('Guardar categoría'),
            ),
          ],
        ),
      ),
    );
  }
}
