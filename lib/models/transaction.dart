class Transaction {
  final String id;
  final String title;
  final double amount;
  final String type; // 'income' atau 'expense'
  final String categoryId;
  final DateTime date;

  Transaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.categoryId,
    required this.date,
  });
}
