import 'package:flutter/material.dart';
import '../repositories/category_repository.dart';
import '../repositories/transaction_repository.dart';
import '../models/category.dart';

class FinanceProvider extends ChangeNotifier {
  final String uid;
  late final CategoryRepository categoryRepo;
  late final TransactionRepository transactionRepo;

  DateTime _activeMonth = DateTime.now();
  DateTime get activeMonth => _activeMonth;

  FinanceProvider(this.uid) {
    categoryRepo = CategoryRepository(uid);
    transactionRepo = TransactionRepository(uid);
    _initSeedData();
  }

  void changeMonth(int delta) {
    _activeMonth = DateTime(_activeMonth.year, _activeMonth.month + delta);
    notifyListeners();
  }

  Future<void> _initSeedData() async {
    final empty = await categoryRepo.isEmpty();
    if (empty) {
      await categoryRepo.seedData();
      final cats = await categoryRepo.getAll();
      await transactionRepo.seedData(cats);
    }
  }
}
