import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class Category {
  final String id;
  final String name;
  final String type;
  final String icon;
  final String color;
  final double? budgetLimit;
  final Timestamp createdAt;

  Category({
    required this.id,
    required this.name,
    required this.type,
    required this.icon,
    required this.color,
    this.budgetLimit,
    required this.createdAt,
  });

  factory Category.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Category(
      id: doc.id,
      name: data['name'] ?? '',
      type: data['type'] ?? 'expense',
      icon: data['icon'] ?? 'category',
      color: data['color'] ?? '#9E9E9E',
      budgetLimit: data['budgetLimit']?.toDouble(),
      createdAt: data['createdAt'] ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'type': type,
        'icon': icon,
        'color': color,
        'budgetLimit': budgetLimit,
        'createdAt': createdAt,
      };

  Color get colorValue {
    final hex = color.replaceAll('#', '');
    return Color(int.parse('FF$hex', radix: 16));
  }

  IconData get iconData => iconMap[icon] ?? Icons.category;

  static const Map<String, IconData> iconMap = {
    'work': Icons.work,
    'laptop': Icons.laptop,
    'shopping_cart': Icons.shopping_cart,
    'directions_bus': Icons.directions_bus,
    'movie': Icons.movie,
    'bolt': Icons.bolt,
    'savings': Icons.savings,
    'restaurant': Icons.restaurant,
    'home': Icons.home,
    'local_hospital': Icons.local_hospital,
    'school': Icons.school,
    'sports': Icons.sports,
    'flight': Icons.flight,
    'phone': Icons.phone,
    'category': Icons.category,
  };
}
