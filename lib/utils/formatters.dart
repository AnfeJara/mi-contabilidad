import 'package:cloud_firestore/cloud_firestore.dart';

String formatCOP(double amount) {
  final parts = amount.toInt().toString().split('');
  final result = StringBuffer();
  for (int i = 0; i < parts.length; i++) {
    if (i > 0 && (parts.length - i) % 3 == 0) result.write('.');
    result.write(parts[i]);
  }
  return '\$${result.toString()}';
}

const _months = [
  '', 'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
  'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'
];

const _monthsFull = [
  '', 'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
  'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'
];

String formatDate(Timestamp timestamp) {
  final date = timestamp.toDate();
  return '${date.day} ${_months[date.month]} ${date.year}';
}

String formatMonth(DateTime date) {
  return '${_monthsFull[date.month]} ${date.year}';
}
