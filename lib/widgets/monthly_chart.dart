import 'package:flutter/material.dart';
import 'dart:math';
import 'package:intl/intl.dart';
import '../models/transaction.dart';

class MonthlyCharts extends StatelessWidget {
  final List<Transaction> transactions;
  final Color themeColor;

  const MonthlyCharts({
    super.key,
    required this.transactions,
    required this.themeColor,
  });

  @override
  Widget build(BuildContext context) {
    // 1. Filter transaksi untuk bulan berjalan saja
    final now = DateTime.now();
    final monthlyTxs = transactions
        .where((t) => t.date.month == now.month && t.date.year == now.year)
        .toList();

    double income = monthlyTxs
        .where((t) => t.type == 'income')
        .fold(0, (sum, t) => sum + t.amount);
    double expense = monthlyTxs
        .where((t) => t.type == 'expense')
        .fold(0, (sum, t) => sum + t.amount);
    double total = income + expense;

    String monthName = DateFormat('MMMM yyyy').format(now);

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              "Analisis $monthName",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                // BAGIAN 1: PIE CHART (DONUT)
                SizedBox(
                  height: 120,
                  width: 120,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(
                        size: const Size(120, 120),
                        painter: DonutPainter(income: income, expense: expense),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text("Total", style: TextStyle(fontSize: 10)),
                          Text(
                            "${(total / 1000).toStringAsFixed(1)}rb",
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // BAGIAN 2: BAR CHART (INCOME VS EXPENSE)
                SizedBox(
                  height: 120,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _buildBar("In", income, Colors.green, total),
                      const SizedBox(width: 15),
                      _buildBar("Out", expense, Colors.red, total),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            // Keterangan Warna
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildIndicator(Colors.green, "Pemasukan"),
                const SizedBox(width: 20),
                _buildIndicator(Colors.red, "Pengeluaran"),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBar(String label, double val, Color color, double total) {
    double heightFactor = total == 0 ? 0 : (val / total);
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          "${(heightFactor * 100).toStringAsFixed(0)}%",
          style: const TextStyle(fontSize: 10),
        ),
        const SizedBox(height: 4),
        AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          width: 25,
          height: 80 * heightFactor, // Maksimal tinggi bar 80px
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildIndicator(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 10)),
      ],
    );
  }
}

// PAINTER UNTUK PIE CHART (RING)
class DonutPainter extends CustomPainter {
  final double income;
  final double expense;

  DonutPainter({required this.income, required this.expense});

  @override
  void paint(Canvas canvas, Size size) {
    double total = income + expense;
    if (total == 0) {
      // Jika kosong, gambar lingkaran abu-abu
      Paint emptyPaint = Paint()
        ..color = Colors.grey[200]!
        ..style = PaintingStyle.stroke
        ..strokeWidth = 15;
      canvas.drawCircle(size.center(Offset.zero), size.width / 2, emptyPaint);
      return;
    }

    double sweepIncome = (income / total) * 2 * pi;
    double sweepExpense = (expense / total) * 2 * pi;

    Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 15
      ..strokeCap = StrokeCap.round;

    // Gambar Income (Hijau)
    paint.color = Colors.green;
    canvas.drawArc(
      Rect.fromLTWH(0, 0, size.width, size.height),
      -pi / 2,
      sweepIncome,
      false,
      paint,
    );

    // Gambar Expense (Merah)
    paint.color = Colors.red;
    canvas.drawArc(
      Rect.fromLTWH(0, 0, size.width, size.height),
      -pi / 2 + sweepIncome,
      sweepExpense,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
