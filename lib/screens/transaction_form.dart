import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';

class TransactionForm extends StatefulWidget {
  final Transaction? existingTransaction;

  TransactionForm({this.existingTransaction});

  @override
  _TransactionFormState createState() => _TransactionFormState();
}

class _TransactionFormState extends State<TransactionForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();

  String _selectedType = 'expense';
  String _selectedCategory = 'Makanan';
  DateTime _selectedDate = DateTime.now();

  final List<String> _categories = [
    'Makanan',
    'Transportasi',
    'Hiburan',
    'Pendidikan',
    'Lainnya',
  ];

  @override
  void initState() {
    if (widget.existingTransaction != null) {
      _titleController.text = widget.existingTransaction!.title;
      _amountController.text = widget.existingTransaction!.amount.toString();
      _selectedType = widget.existingTransaction!.type;
      _selectedCategory = widget.existingTransaction!.category;
      _selectedDate = widget.existingTransaction!.date;
    }
    super.initState();
  }

  void _presentDatePicker() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (pickedDate != null) {
      setState(() => _selectedDate = pickedDate);
    }
  }

  void _submitData() {
    if (!_formKey.currentState!.validate()) return;

    final result = Transaction(
      id: widget.existingTransaction?.id ?? DateTime.now().toString(),
      title: _titleController.text,
      amount: double.parse(_amountController.text),
      type: _selectedType,
      category: _selectedCategory,
      date: _selectedDate,
    );

    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existingTransaction == null ? "Tambah Data" : "Edit Data",
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Judul Transaksi'),
                validator: (val) =>
                    val!.isEmpty ? 'Judul tidak boleh kosong' : null,
              ),
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(labelText: 'Jumlah (Rp)'),
                keyboardType: TextInputType.number,
                validator: (val) =>
                    double.tryParse(val!) == null ? 'Masukkan angka' : null,
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField(
                value: _selectedType,
                decoration: const InputDecoration(labelText: 'Tipe'),
                items: const [
                  DropdownMenuItem(
                    value: 'income',
                    child: Text("Income (Pemasukan)"),
                  ),
                  DropdownMenuItem(
                    value: 'expense',
                    child: Text("Expense (Pengeluaran)"),
                  ),
                ],
                onChanged: (val) =>
                    setState(() => _selectedType = val as String),
              ),
              DropdownButtonFormField(
                value: _selectedCategory,
                decoration: const InputDecoration(labelText: 'Kategori'),
                items: _categories
                    .map(
                      (cat) => DropdownMenuItem(value: cat, child: Text(cat)),
                    )
                    .toList(),
                onChanged: (val) =>
                    setState(() => _selectedCategory = val as String),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      "Tanggal: ${DateFormat('dd/MM/yyyy').format(_selectedDate)}",
                    ),
                  ),
                  TextButton(
                    onPressed: _presentDatePicker,
                    child: const Text("Pilih Tanggal"),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                onPressed: _submitData,
                child: const Text("SIMPAN"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
