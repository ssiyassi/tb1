import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../models/category.dart';
import '../widgets/summary_card.dart';
import '../widgets/transaction_item.dart';

class DashboardScreen extends StatelessWidget {
  final List<Transaction> transactions;
  final List<Category> categories;
  final Function(String) onDeleteTransaction;

  const DashboardScreen({
    super.key,
    required this.transactions,
    required this.categories,
    required this.onDeleteTransaction,
  });

  @override
  Widget build(BuildContext context) {
    double income = transactions
        .where((t) => t.type == 'income')
        .fold(0, (sum, t) => sum + t.amount);
    double expense = transactions
        .where((t) => t.type == 'expense')
        .fold(0, (sum, t) => sum + t.amount);

    // Ambil 5 transaksi terbaru
    final recentTransactions = transactions.take(5).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SummaryCard(totalIncome: income, totalExpense: expense),
          const SizedBox(height: 20),
          const Text(
            "Transaksi Terbaru",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          ...recentTransactions
              .map(
                (tx) => TransactionItem(
                  transaction: tx,
                  categories: categories,
                  onDelete: onDeleteTransaction,
                ),
              )
              .toList(),
          if (recentTransactions.isEmpty)
            const Center(child: Text("Belum ada data")),
        ],
      ),
    );
  }
}
