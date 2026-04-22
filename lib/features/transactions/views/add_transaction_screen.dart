import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../categories/category.dart';
import '../../categories/category_repository.dart';
import '../transaction.dart';
import '../bloc/transaction_bloc.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  // GlobalKey untuk memvalidasi form (mirip dengan <form onsubmit="return validate()">)
  final _formKey = GlobalKey<FormState>();
  
  // Controller untuk membaca inputan teks
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  
  // State lokal untuk elemen form
  DateTime _selectedDate = DateTime.now();
  TransactionType _selectedType = TransactionType.expense;
  Category? _selectedCategory;
  List<Category> _availableCategories = [];

  @override
  void initState() {
    super.initState();
    _loadCategories(); // Panggil fungsi ambil kategori saat form dibuka
  }

  // Fungsi untuk mengambil kategori dari database berdasarkan tipenya (Income/Expense)
  Future<void> _loadCategories() async {
    final repo = context.read<CategoryRepository>();
    final categories = await repo.getCategoriesByType(_selectedType);
    setState(() {
      _availableCategories = categories;
      // Reset pilihan kategori jika tipe berubah
      _selectedCategory = categories.isNotEmpty ? categories.first : null;
    });
  }

  // Fungsi saat tombol "Simpan" ditekan
  void _saveTransaction() {
    if (_formKey.currentState!.validate() && _selectedCategory != null) {
      // 1. Rangkai objek transaksi baru
      final newTx = Transaction()
        ..amount = int.parse(_amountController.text.replaceAll(RegExp(r'[^0-9]'), ''))
        ..date = _selectedDate
        ..note = _noteController.text
        ..isRoutine = false;

      // 2. Pasangkan transaksinya dengan kategori yang dipilih
      newTx.category.value = _selectedCategory;

      // 3. Tembakkan Event ke BLoC agar disimpan ke database Isar
      context.read<TransactionBloc>().add(AddTransaction(newTx));

      // 4. Tutup halaman form ini, kembali ke halaman sebelumnya
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Catatan'),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            // --- 1. PEMILIHAN TIPE (INCOME / EXPENSE) ---
            SegmentedButton<TransactionType>(
              segments: const [
                ButtonSegment(value: TransactionType.expense, label: Text('Pengeluaran')),
                ButtonSegment(value: TransactionType.income, label: Text('Pemasukan')),
              ],
              selected: {_selectedType},
              onSelectionChanged: (Set<TransactionType> newSelection) {
                setState(() {
                  _selectedType = newSelection.first;
                  _loadCategories(); // Refresh kategori saat tipe diganti
                });
              },
            ),
            const SizedBox(height: 24),

            // --- 2. INPUT NOMINAL ---
            TextFormField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              // Batasi agar hanya bisa input angka
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Nominal (Rp)',
                prefixText: 'Rp ',
                border: OutlineInputBorder(),
              ),
              validator: (value) => value == null || value.isEmpty ? 'Nominal tidak boleh kosong' : null,
            ),
            const SizedBox(height: 16),

            // --- 3. DROPDOWN KATEGORI ---
            DropdownButtonFormField<Category>(
              value: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Kategori',
                border: OutlineInputBorder(),
              ),
              items: _availableCategories.map((cat) {
                return DropdownMenuItem(value: cat, child: Text(cat.name));
              }).toList(),
              onChanged: (Category? newValue) {
                setState(() { _selectedCategory = newValue; });
              },
            ),
            const SizedBox(height: 16),

            // --- 4. PEMILIHAN TANGGAL ---
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Tanggal Transaksi'),
              subtitle: Text("${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}"),
              trailing: const Icon(Icons.calendar_month),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2101),
                );
                if (picked != null) setState(() { _selectedDate = picked; });
              },
            ),
            const SizedBox(height: 16),

            // --- 5. INPUT CATATAN ---
            TextFormField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: 'Catatan (Opsional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 32),

            // --- 6. TOMBOL SIMPAN ---
            FilledButton(
              onPressed: _saveTransaction,
              style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
              child: const Text('SIMPAN TRANSAKSI', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    // Selalu bersihkan memory controller jika form ditutup
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }
}