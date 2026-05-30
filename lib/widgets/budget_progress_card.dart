import 'package:flutter/material.dart';
import '../models/category.dart';
import '../utils/formatters.dart';

class BudgetProgressCard extends StatelessWidget {
  final Category category;
  final double spent;
  final VoidCallback onEditLimit;

  const BudgetProgressCard({
    super.key,
    required this.category,
    required this.spent,
    required this.onEditLimit,
  });

  @override
  Widget build(BuildContext context) {
    final limit = category.budgetLimit ?? 0;
    final ratio = limit > 0 ? (spent / limit).clamp(0.0, 1.0) : 0.0;
    final exceeded = limit > 0 && spent > limit;
    final nearLimit = limit > 0 && ratio >= 0.8 && !exceeded;

    Color statusColor = Colors.green;
    String statusLabel = 'OK';
    if (exceeded) {
      statusColor = Colors.red;
      statusLabel = 'Excedido';
    } else if (nearLimit) {
      statusColor = Colors.orange;
      statusLabel = 'Cerca del límite';
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: category.colorValue.withOpacity(0.2),
                  child: Icon(category.iconData, color: category.colorValue),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(category.name,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
                if (limit > 0)
                  Chip(
                    label: Text(statusLabel, style: const TextStyle(color: Colors.white, fontSize: 12)),
                    backgroundColor: statusColor,
                    padding: EdgeInsets.zero,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (limit > 0) ...[
              LinearProgressIndicator(
                value: ratio,
                backgroundColor: Colors.grey.shade200,
                color: statusColor,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(formatCOP(spent), style: TextStyle(color: statusColor, fontWeight: FontWeight.bold)),
                  Text('/ ${formatCOP(limit)}', style: const TextStyle(color: Colors.grey)),
                ],
              ),
            ] else ...[
              Text(formatCOP(spent), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              const Text('Sin límite establecido', style: TextStyle(color: Colors.grey, fontSize: 12)),
            ],
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                icon: const Icon(Icons.edit, size: 14),
                label: const Text('Editar límite', style: TextStyle(fontSize: 12)),
                onPressed: onEditLimit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
