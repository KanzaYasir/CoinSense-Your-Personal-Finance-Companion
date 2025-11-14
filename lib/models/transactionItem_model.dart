class TransactionItem {
  final String id;
  final String category;
  final double amount;
  final DateTime dateTime;
  final bool isIncome; // true if income, false if expense
  final String? notes;

  TransactionItem({
    required this.id,
    required this.category,
    required this.amount,
    required this.dateTime,
    required this.isIncome,
    this.notes,
  });
}
