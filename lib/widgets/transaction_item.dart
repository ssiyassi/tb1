import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import '../models/category.dart';

class TransactionItem extends StatelessWidget {
  final Transaction transaction;
  final List<Category> categories;
  final Function(String) onDelete;

  const TransactionItem({
    super.key,
    required this.transaction,
    required this.categories,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final category = categories.firstWhere(
      (cat) => cat.id == transaction.categoryId,
      orElse: () => Category(
        id: '',
        name: 'Tanpa Kategori',
        type: '',
        icon: Icons.category,
      ),
    );

    final isIncome = transaction.type == 'income';
    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isIncome ? Colors.green[100] : Colors.red[100],
          child: Icon(
            category.icon, // Gunakan ikon dari kategori
            //isIncome ? Icons.arrow_downward : Icons.arrow_upward,
            color: isIncome ? Colors.green : Colors.red,
          ),
        ),
        title: Text(
          transaction.title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          "${DateFormat('dd MMM yyyy').format(transaction.date)}",
          style: const TextStyle(fontSize: 10, color: Colors.grey),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "${isIncome ? '+' : '-'} ${currency.format(transaction.amount)}",
              style: TextStyle(
                color: isIncome ? Colors.green : Colors.red,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            const SizedBox(width: 8),
            // TOMBOL HAPUS
            IconButton(
              icon: const Icon(
                Icons.delete_outline,
                color: Colors.red,
                size: 16,
              ),
              onPressed: () => onDelete(transaction.id),
            ),
          ],
        ),
      ),
    );
  }
}
