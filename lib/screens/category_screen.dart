import 'package:flutter/material.dart';
import '../models/category.dart';

class CategoryScreen extends StatefulWidget {
  final List<Category> categories;
  // Daftar ikon yang tersedia untuk dipilih
  static const List<IconData> availableIcons = [
    Icons.fastfood,
    Icons.directions_car,
    Icons.sports_esports,
    Icons.school,
    Icons.shopping_bag,
    Icons.health_and_safety,
    Icons.home,
    Icons.flight,
    Icons.payments,
    Icons.redeem,
    Icons.trending_up,
    Icons.work,
    Icons.fitness_center,
    Icons.electrical_services,
    Icons.water_drop,
    Icons.theaters,
  ];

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
  // Di dalam dialog tambah kategori, tambahkan bagian pemilihan ikon:
  final IconData _selectedIcon = Icons.category; // default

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
              initialValue: _selectedType,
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
                    icon: _selectedIcon, // Simpan ikon yang dipilih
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
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(8),
        itemCount: widget.categories.length,
        itemBuilder: (ctx, i) {
          final cat = widget.categories[i];
          return Card(
            child: ListTile(
              leading: Icon(
                cat.icon, // Tampilkan ikon kategori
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
