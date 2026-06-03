import 'package:flutter/material.dart';
import '../models/category.dart';

class CategoryScreen extends StatefulWidget {
  final List<Category> categories;
  final Function(Category) onAdd;
  final Function(String) onDelete;

  const CategoryScreen({
    super.key,
    required this.categories,
    required this.onAdd,
    required this.onDelete,
  });

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  final _nameController = TextEditingController();
  String _selectedType = 'expense';

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Tambah Kategori"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: "Nama Kategori"),
            ),
            DropdownButtonFormField(
              value: _selectedType,
              items: const [
                DropdownMenuItem(value: 'income', child: Text("Income")),
                DropdownMenuItem(value: 'expense', child: Text("Expense")),
              ],
              onChanged: (val) =>
                  setState(() => _selectedType = val.toString()),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () {
              if (_nameController.text.isNotEmpty) {
                widget.onAdd(
                  Category(
                    id: DateTime.now().toString(),
                    name: _nameController.text,
                    type: _selectedType,
                  ),
                );
                _nameController.clear();
                Navigator.pop(ctx);
              }
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: widget.categories.length,
        itemBuilder: (ctx, i) {
          final cat = widget.categories[i];
          return Card(
            child: ListTile(
              leading: Icon(
                cat.type == 'income'
                    ? Icons.arrow_downward
                    : Icons.arrow_upward,
                color: cat.type == 'income' ? Colors.green : Colors.red,
              ),
              title: Text(cat.name),
              subtitle: Text(cat.type.toUpperCase()),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.grey),
                onPressed: () => widget.onDelete(cat.id),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        child: const Icon(Icons.add, color: Colors.white),
        backgroundColor: Colors.blue,
      ),
    );
  }
}
