import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/category.dart';

class CategoryRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String uid;

  CategoryRepository(this.uid);

  CollectionReference get _ref => _db.collection('users').doc(uid).collection('categories');

  Stream<List<Category>> streamAll() {
    return _ref.orderBy('createdAt').snapshots().map(
          (snap) => snap.docs.map((d) => Category.fromFirestore(d)).toList(),
        );
  }

  Stream<List<Category>> streamByType(String type) {
    return _ref.where('type', isEqualTo: type).snapshots().map(
          (snap) => snap.docs.map((d) => Category.fromFirestore(d)).toList(),
        );
  }

  Future<void> add(Category category) async {
    try {
      await _ref.add(category.toMap());
    } catch (e) {
      rethrow;
    }
  }

  Future<void> update(String id, Map<String, dynamic> data) async {
    try {
      await _ref.doc(id).update(data);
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

  Future<bool> isEmpty() async {
    final snap = await _ref.limit(1).get();
    return snap.docs.isEmpty;
  }

  Future<List<Category>> getAll() async {
    final snap = await _ref.get();
    return snap.docs.map((d) => Category.fromFirestore(d)).toList();
  }

  Future<void> seedData() async {
    final batch = _db.batch();
    final now = Timestamp.now();

    final incomes = [
      {'name': 'Salario', 'icon': 'work', 'color': '#4CAF50', 'type': 'income', 'budgetLimit': null},
      {'name': 'Freelance', 'icon': 'laptop', 'color': '#8BC34A', 'type': 'income', 'budgetLimit': null},
    ];

    final expenses = [
      {'name': 'Comida y mercado', 'icon': 'shopping_cart', 'color': '#FF5722', 'type': 'expense', 'budgetLimit': 500000.0},
      {'name': 'Transporte', 'icon': 'directions_bus', 'color': '#2196F3', 'type': 'expense', 'budgetLimit': 150000.0},
      {'name': 'Entretenimiento', 'icon': 'movie', 'color': '#9C27B0', 'type': 'expense', 'budgetLimit': 200000.0},
      {'name': 'Servicios', 'icon': 'bolt', 'color': '#FF9800', 'type': 'expense', 'budgetLimit': 180000.0},
      {'name': 'Ahorros / Inversiones', 'icon': 'savings', 'color': '#009688', 'type': 'expense', 'budgetLimit': null},
    ];

    for (final item in [...incomes, ...expenses]) {
      final doc = _ref.doc();
      batch.set(doc, {...item, 'createdAt': now});
    }

    await batch.commit();
  }
}
