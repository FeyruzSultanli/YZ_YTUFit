import 'package:uuid/uuid.dart';

enum TransactionType {
  income, // Üyelik ödemesi vs.
  expense, // Alet tamiri vs.
}

class FinancialTransaction {
  final String id;
  String description;
  double amount;
  DateTime date;
  TransactionType type;
  String? relatedId; // İlgili üyenin veya aletin ID'si (opsiyonel)

  FinancialTransaction({
    String? id,
    required this.description,
    required this.amount,
    required this.date,
    required this.type,
    this.relatedId,
  }) : id = id ?? const Uuid().v4();
}
