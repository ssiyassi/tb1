import 'package:flutter/material.dart';
//import 'package:intl/intl.dart';
import '../models/category.dart';
import '../models/transaction.dart';
import 'dashboard_screen.dart';
import 'category_screen.dart';
import '../widgets/transaction_item.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  // IN-MEMORY DATA
  List<Category> categories = [
    Category(id: 'c1', name: 'Gaji', type: 'income'),
    Category(id: 'c2', name: 'Bonus', type: 'income'),
    Category(id: 'c3', name: 'Makanan', type: 'expense'),
    Category(id: 'c4', name: 'Transportasi', type: 'expense'),
    Category(id: 'c5', name: 'Hiburan', type: 'expense'),
  ];

  List<Transaction> transactions = [];

  // LOGIC TRANSAKSI
  void _addTransaction(Transaction tx) =>
      setState(() => transactions.insert(0, tx));
  void _deleteTransaction(String id) =>
      setState(() => transactions.removeWhere((tx) => tx.id == id));

  // LOGIC KATEGORI
  void _addCategory(Category cat) => setState(() => categories.add(cat));
  void _deleteCategory(String id) =>
      setState(() => categories.removeWhere((cat) => cat.id == id));

  void _showAddTransactionForm() {
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    String selectedType = 'expense';
    String? selectedCategoryId;
    DateTime selectedDate = DateTime.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          // Filter kategori sesuai tipe
          final filteredCats = categories
              .where((c) => c.type == selectedType)
              .toList();

          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              top: 20,
              left: 20,
              right: 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Tambah Transaksi",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: "Judul"),
                ),
                TextField(
                  controller: amountController,
                  decoration: const InputDecoration(labelText: "Jumlah"),
                  keyboardType: TextInputType.number,
                ),
                DropdownButtonFormField(
                  value: selectedType,
                  items: const [
                    DropdownMenuItem(value: 'income', child: Text("Income")),
                    DropdownMenuItem(value: 'expense', child: Text("Expense")),
                  ],
                  onChanged: (val) {
                    setModalState(() {
                      selectedType = val.toString();
                      selectedCategoryId =
                          null; // Reset category saat tipe berubah
                    });
                  },
                ),
                DropdownButtonFormField(
                  value: selectedCategoryId,
                  hint: const Text("Pilih Kategori"),
                  items: filteredCats
                      .map(
                        (c) =>
                            DropdownMenuItem(value: c.id, child: Text(c.name)),
                      )
                      .toList(),
                  onChanged: (val) =>
                      setModalState(() => selectedCategoryId = val.toString()),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    if (titleController.text.isNotEmpty &&
                        amountController.text.isNotEmpty &&
                        selectedCategoryId != null) {
                      _addTransaction(
                        Transaction(
                          id: DateTime.now().toString(),
                          title: titleController.text,
                          amount: double.parse(amountController.text),
                          type: selectedType,
                          categoryId: selectedCategoryId!,
                          date: selectedDate,
                        ),
                      );
                      Navigator.pop(context);
                    }
                  },
                  child: const Text("Tambah"),
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      DashboardScreen(
        transactions: transactions,
        categories: categories,
        onDeleteTransaction: _deleteTransaction,
      ),
      // List Semua Transaksi
      ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: transactions.length,
        itemBuilder: (ctx, i) => TransactionItem(
          transaction: transactions[i],
          categories: categories,
          onDelete: _deleteTransaction,
        ),
      ),
      CategoryScreen(
        categories: categories,
        onAdd: _addCategory,
        onDelete: _deleteCategory,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Personal Finance Tracker",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue,
      ),
      body: screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: "Dashboard",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: "Transaksi",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.category_sharp),
            label: "Kategori",
          ),
        ],
        backgroundColor: Colors.white,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
      ),
      floatingActionButton: _currentIndex != 2
          ? FloatingActionButton(
              onPressed: _showAddTransactionForm,
              child: const Icon(Icons.add, color: Colors.white),
              backgroundColor: Colors.blue,
            )
          : null,
    );
  }
}
