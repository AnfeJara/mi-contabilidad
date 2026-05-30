import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../models/transaction_model.dart';
import '../providers/finance_provider.dart';
import '../utils/formatters.dart';

class AddTransactionSheet extends StatefulWidget {
  const AddTransactionSheet({super.key});

  @override
  State<AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<AddTransactionSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descController = TextEditingController();
  String _type = 'income';
  String? _selectedCategoryId;
  List<Category> _categories = [];
  DateTime _date = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final provider = context.read<FinanceProvider>();
    provider.categoryRepo.streamByType(_type).listen((cats) {
      if (mounted) setState(() => _categories = cats);
    });
  }

  void _onTypeChanged(String newType) {
    final provider = context.read<FinanceProvider>();
    setState(() {
      _type = newType;
      _selectedCategoryId = null;
      _categories = [];
    });
    provider.categoryRepo.streamByType(newType).listen((cats) {
      if (mounted) setState(() => _categories = cats);
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Completa todos los campos')),
      );
      return;
    }

    final provider = context.read<FinanceProvider>();
    final cat = _categories.firstWhere((c) => c.id == _selectedCategoryId);
    final raw = _amountController.text.replaceAll('.', '').replaceAll(',', '');
    final amount = double.tryParse(raw) ?? 0;

    final t = TransactionModel(
      id: '',
      categoryId: cat.id,
      categoryName: cat.name,
      categoryIcon: cat.icon,
      categoryColor: cat.color,
      amount: amount,
      type: _type,
      description: _descController.text.trim(),
      date: Timestamp.fromDate(_date),
      createdAt: Timestamp.now(),
    );

    try {
      await provider.transactionRepo.add(t);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar: $e')),
        );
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
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Nueva transacción', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'income', label: Text('INGRESO'), icon: Icon(Icons.arrow_upward)),
                  ButtonSegment(value: 'expense', label: Text('GASTO'), icon: Icon(Icons.arrow_downward)),
                ],
                selected: {_type},
                onSelectionChanged: (val) => _onTypeChanged(val.first),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedCategoryId,
                decoration: const InputDecoration(labelText: 'Categoría', border: OutlineInputBorder()),
                hint: _categories.isEmpty
                    ? const Text('Cargando categorías...')
                    : const Text('Selecciona una categoría'),
                items: _categories.map((c) => DropdownMenuItem(
                  value: c.id,
                  child: Row(children: [
                    Icon(c.iconData, color: c.colorValue, size: 20),
                    const SizedBox(width: 8),
                    Text(c.name),
                  ]),
                )).toList(),
                onChanged: _categories.isEmpty ? null : (val) => setState(() => _selectedCategoryId = val),
                validator: (v) => v == null ? 'Selecciona una categoría' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: 'Monto (COP)',
                  border: OutlineInputBorder(),
                  prefixText: '\$',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (v) {
                  final val = double.tryParse(v?.replaceAll('.', '') ?? '');
                  if (val == null || val <= 0) return 'Ingresa un monto válido';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(labelText: 'Descripción', border: OutlineInputBorder()),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Ingresa una descripción' : null,
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Fecha: ${formatDate(Timestamp.fromDate(_date))}'),
                trailing: const Icon(Icons.calendar_today),
                onTap: _pickDate,
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                child: const Text('Guardar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
