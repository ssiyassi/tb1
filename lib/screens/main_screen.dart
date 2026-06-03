import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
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
    Category(id: '1', name: 'Gaji', type: 'income', icon: Icons.payments),
    Category(id: '2', name: 'Bonus', type: 'income', icon: Icons.redeem),
    Category(id: '3', name: 'Makanan', type: 'expense', icon: Icons.fastfood),
    Category(
      id: '4',
      name: 'Transportasi',
      type: 'expense',
      icon: Icons.directions_car,
    ),
    Category(
      id: '5',
      name: 'Hiburan',
      type: 'expense',
      icon: Icons.sports_esports,
    ),
    Category(id: '6', name: 'Pendidikan', type: 'expense', icon: Icons.school),
  ];

  List<Transaction> transactions = [];

  // LOGIC TRANSAKSI
  void _addTransaction(Transaction tx) =>
      setState(() => transactions.insert(0, tx));
  void _deleteTransaction(String id) =>
      setState(() => transactions.removeWhere((tx) => tx.id == id));
  void _updateTransaction(Transaction updatedTx) {
    setState(() {
      // Mencari index transaksi yang memiliki ID yang sama
      final index = transactions.indexWhere((tx) => tx.id == updatedTx.id);
      if (index != -1) {
        transactions[index] = updatedTx;
      }
    });
  }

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
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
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
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Tambah Transaksi",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  DropdownButtonFormField(
                    initialValue: selectedType,
                    decoration: const InputDecoration(
                      labelText: "Tipe",
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'income', child: Text("Income")),
                      DropdownMenuItem(
                        value: 'expense',
                        child: Text("Expense"),
                      ),
                    ],
                    onChanged: (val) {
                      setModalState(() {
                        selectedType = val.toString();
                        selectedCategoryId =
                            null; // Reset category saat tipe berubah
                      });
                    },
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
                    initialValue: selectedCategoryId,
                    hint: const Text("Pilih Kategori"),
                    items: filteredCats
                        .map(
                          (c) => DropdownMenuItem(
                            value: c.id,
                            child: Text(c.name),
                          ),
                        )
                        .toList(),
                    onChanged: (val) => setModalState(
                      () => selectedCategoryId = val.toString(),
                    ),
                  ),
                  const SizedBox(height: 15),
                  // FITUR TAMBAHAN: Edit Tanggal
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Tanggal: ${DateFormat('dd/MM/yyyy').format(selectedDate)}",
                      ),
                      TextButton(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: selectedDate,
                            firstDate: DateTime(2000),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null)
                            setModalState(() => selectedDate = picked);
                        },
                        child: const Text("Ubah Tanggal"),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      if (titleController.text.isNotEmpty &&
                          amountController.text.isNotEmpty &&
                          selectedCategoryId != null) {
                        final newTx = Transaction(
                          id: DateTime.now().toString(),
                          title: titleController.text,
                          amount: double.parse(amountController.text),
                          type: selectedType,
                          categoryId: selectedCategoryId!,
                          date: selectedDate,
                        );

                        _addTransaction(newTx);
                        Navigator.pop(context);
                      }
                    },
                    child: const Text("SIMPAN"),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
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
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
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
