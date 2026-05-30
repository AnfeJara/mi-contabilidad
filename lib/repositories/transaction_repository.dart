import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/transaction_model.dart';
import '../models/category.dart';

class TransactionRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String uid;

  TransactionRepository(this.uid);

  CollectionReference get _ref =>
      _db.collection('users').doc(uid).collection('transactions');

  Stream<List<TransactionModel>> streamByMonth(DateTime month) {
    final start = Timestamp.fromDate(DateTime(month.year, month.month, 1));
    final end = Timestamp.fromDate(DateTime(month.year, month.month + 1, 1));
    return _ref
        .where('date', isGreaterThanOrEqualTo: start)
        .where('date', isLessThan: end)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => TransactionModel.fromFirestore(d)).toList());
  }

  Stream<List<TransactionModel>> streamFiltered({
    DateTime? from,
    DateTime? to,
    String? categoryId,
  }) {
    Query query = _ref;
    if (categoryId != null) query = query.where('categoryId', isEqualTo: categoryId);
    if (from != null) query = query.where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(from));
    if (to != null) query = query.where('date', isLessThan: Timestamp.fromDate(to.add(const Duration(days: 1))));
    return query.snapshots().map((snap) {
      final list = snap.docs.map((d) => TransactionModel.fromFirestore(d)).toList();
      list.sort((a, b) => b.date.compareTo(a.date));
      return list;
    });
  }

  Stream<List<TransactionModel>> streamByCategory(String categoryId) {
    return _ref
        .where('categoryId', isEqualTo: categoryId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => TransactionModel.fromFirestore(d)).toList());
  }

  Future<void> add(TransactionModel t) async {
    try {
      await _ref.add(t.toMap());
    } catch (e) {
      rethrow;
    }
  }

  Future<void> delete(String id) async {
    try {
      await _ref.doc(id).delete();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> seedData(List<Category> categories) async {
    final now = DateTime.now();
    final batch = _db.batch();

    Category byName(String name) =>
        categories.firstWhere((c) => c.name == name, orElse: () => categories.first);

    final seeds = [
      {'catName': 'Salario', 'amount': 3500000.0, 'desc': 'Quincena', 'day': 1},
      {'catName': 'Freelance', 'amount': 800000.0, 'desc': 'Proyecto diseño', 'day': 5},
      {'catName': 'Comida y mercado', 'amount': 120000.0, 'desc': 'Mercado semanal', 'day': 3},
      {'catName': 'Transporte', 'amount': 45000.0, 'desc': 'Recarga tarjeta', 'day': 2},
      {'catName': 'Entretenimiento', 'amount': 35000.0, 'desc': 'Netflix + Spotify', 'day': 1},
      {'catName': 'Servicios', 'amount': 89000.0, 'desc': 'Internet hogar', 'day': 5},
      {'catName': 'Ahorros / Inversiones', 'amount': 300000.0, 'desc': 'CDT mensual', 'day': 1},
    ];

    for (final s in seeds) {
      final cat = byName(s['catName'] as String);
      final date = DateTime(now.year, now.month, s['day'] as int);
      final doc = _ref.doc();
      batch.set(doc, {
        'categoryId': cat.id,
        'categoryName': cat.name,
        'categoryIcon': cat.icon,
        'categoryColor': cat.color,
        'amount': s['amount'],
        'type': cat.type,
        'description': s['desc'],
        'date': Timestamp.fromDate(date),
        'createdAt': Timestamp.now(),
      });
    }

    await batch.commit();
  }
}
