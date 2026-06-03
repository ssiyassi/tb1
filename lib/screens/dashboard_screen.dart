import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../models/category.dart';
import '../widgets/summary_card.dart';
import '../widgets/transaction_item.dart';
//import '../widgets/category_chart.dart';
import '../widgets/monthly_chart.dart'; // Import widget baru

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
      // Menggunakan BouncingScrollPhysics agar terasa lebih smooth di iOS/Android
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. SUMMARY CARD
          SummaryCard(
            totalIncome: income,
            totalExpense: expense,
            //balanceColor: themeColor,
          ),
          const SizedBox(height: 20),

          // FITUR BARU: GRAFIK KATEGORI
          //       CategoryChart(
          //         transactions: transactions,
          //       categories: categories,
          //      themeColor: Colors.red, // Bisa disesuaikan dengan tema aplikasi),
          //   ),

          // 2. FITUR BARU: GRAFIK PIE & BAR BULAN BERJALAN
          MonthlyCharts(
            transactions: transactions,
            themeColor: Colors.blue, // Bisa disesuaikan dengan tema aplikasi
          ),
          const SizedBox(height: 10),

          Text(
            "Transaksi Terbaru",
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),

          ...recentTransactions
              .map(
                (tx) => TransactionItem(
                  transaction: tx,
                  categories: categories,
                  onDelete: onDeleteTransaction,
                ),
              )
              .toList(),

          // Agar ListView di dalam SingleChildScrollView tidak error,
          // kita tidak menggunakan ListView.builder di sini, melainkan
          // melakukan mapping langsung agar mengikuti scroll utama.
          // ...transactions.take(10).map((tx) => _buildTxItem(tx)).toList(),
          if (recentTransactions.isEmpty)
            const Center(child: Text("Belum ada data")),
          const SizedBox(height: 80), // Padding bawah agar tidak tertutup FAB
        ],
      ),
    );
  }
}
