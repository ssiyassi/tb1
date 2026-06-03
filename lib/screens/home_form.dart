import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import '../widgets/summary_card.dart';
import 'transaction_form.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Database In-Memory
  final List<Transaction> _allTransactions = [];

  // Logika Kalkulasi
  double get _totalIncome => _allTransactions
      .where((tx) => tx.type == 'income')
      .fold(0, (sum, item) => sum + item.amount);

  double get _totalExpense => _allTransactions
      .where((tx) => tx.type == 'expense')
      .fold(0, (sum, item) => sum + item.amount);

  double get _totalBalance => _totalIncome - _totalExpense;

  // Fungsi CRUD
  void _addNewTransaction(Transaction tx) {
    setState(() {
      _allTransactions.insert(0, tx);
    });
  }

  void _updateTransaction(Transaction updatedTx) {
    setState(() {
      final index = _allTransactions.indexWhere((tx) => tx.id == updatedTx.id);
      if (index != -1) {
        _allTransactions[index] = updatedTx;
      }
    });
  }

  void _deleteTransaction(String id) {
    setState(() {
      _allTransactions.removeWhere((tx) => tx.id == id);
    });
  }

  // Navigasi
  void _openForm({Transaction? tx}) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => TransactionForm(existingTransaction: tx),
      ),
    );

    if (result != null && result is Transaction) {
      if (tx == null) {
        _addNewTransaction(result);
      } else {
        _updateTransaction(result);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      appBar: AppBar(title: const Text("Finance Tracker")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SummaryCard(
              income: _totalIncome,
              expense: _totalExpense,
              balance: _totalBalance,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Riwayat Transaksi",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          Expanded(
            child: _allTransactions.isEmpty
                ? const Center(child: Text("Belum ada data."))
                : ListView.builder(
                    itemCount: _allTransactions.length,
                    itemBuilder: (ctx, i) {
                      final tx = _allTransactions[i];
                      final isIncome = tx.type == 'income';
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isIncome
                                ? Colors.green.withOpacity(0.2)
                                : Colors.red.withOpacity(0.2),
                            child: Icon(
                              isIncome ? Icons.add : Icons.remove,
                              color: isIncome ? Colors.green : Colors.red,
                            ),
                          ),
                          title: Text(
                            tx.title,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            "${tx.category} • ${DateFormat('dd MMM yyyy').format(tx.date)}",
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                "${isIncome ? '+' : '-'} ${currencyFormat.format(tx.amount)}",
                                style: TextStyle(
                                  color: isIncome ? Colors.green : Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  GestureDetector(
                                    onTap: () => _openForm(tx: tx),
                                    child: const Icon(
                                      Icons.edit,
                                      size: 18,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  GestureDetector(
                                    onTap: () => _deleteTransaction(tx.id),
                                    child: const Icon(
                                      Icons.delete,
                                      size: 18,
                                      color: Colors.redAccent,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
