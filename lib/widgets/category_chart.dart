import 'package:flutter/material.dart';
import '../models/category.dart';
import '../models/transaction.dart';

class CategoryChart extends StatelessWidget {
  final List<Transaction> transactions;
  final List<Category> categories;
  final Color themeColor;

  const CategoryChart({
    super.key,
    required this.transactions,
    required this.categories,
    required this.themeColor,
  });

  @override
  Widget build(BuildContext context) {
    // 1. Filter hanya transaksi pengeluaran (expense)
    final expenses = transactions.where((t) => t.type == 'expense').toList();

    // 2. Hitung total per kategori
    Map<String, double> dataMap = {};
    for (var tx in expenses) {
      dataMap[tx.categoryId] = (dataMap[tx.categoryId] ?? 0) + tx.amount;
    }

    // 3. Cari nilai tertinggi untuk kalkulasi panjang batang
    double maxAmount = 0;
    dataMap.forEach((key, value) {
      if (value > maxAmount) maxAmount = value;
    });

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Pengeluaran per Kategori",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 20),
            if (expenses.isEmpty)
              const Center(
                child: Text(
                  "Belum ada data pengeluaran",
                  style: TextStyle(color: Colors.grey),
                ),
              )
            else
              Column(
                children: dataMap.entries.map((entry) {
                  final category = categories.firstWhere(
                    (c) => c.id == entry.key,
                  );
                  final percentage = entry.value / maxAmount;

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              category.name,
                              style: const TextStyle(fontSize: 12),
                            ),
                            Text(
                              "Rp ${entry.value.toInt()}",
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Stack(
                          children: [
                            Container(
                              height: 10,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: Colors.grey[200],
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 500),
                              height: 10,
                              // Mengambil persentase lebar berdasarkan nilai tertinggi
                              width:
                                  MediaQuery.of(context).size.width *
                                  0.7 *
                                  percentage,
                              decoration: BoxDecoration(
                                color: themeColor.withOpacity(0.7),
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }
}
