import 'package:isar/isar.dart';
import 'transaction.dart';

class TransactionRepository {
  final Isar isar;

  TransactionRepository(this.isar);

  // CREATE: Menyimpan transaksi baru (pemasukan / pengeluaran)
  Future<void> addTransaction(Transaction transaction) async {
    await isar.writeTxn(() async {
      await isar.transactions.put(transaction);
      
      // Penting di NoSQL: Simpan relasi (Link) ke Category secara eksplisit
      await transaction.category.save(); 
    });
  }

  // READ: Mengambil riwayat transaksi bulan ini untuk di dashboard
  Future<List<Transaction>> getTransactionsForCurrentMonth() async {
    final now = DateTime.now();
    // Set ke hari pertama bulan ini jam 00:00
    final startOfMonth = DateTime(now.year, now.month, 1);
    // Set ke hari pertama bulan depan jam 00:00
    final endOfMonth = DateTime(now.year, now.month + 1, 1);

    return await isar.transactions
        .filter()
        .dateBetween(startOfMonth, endOfMonth) // Mencari berdasarkan Index tanggal yang kita buat sebelumnya
        .sortByDateDesc() // Urutkan dari yang paling baru
        .findAll();
  }

  // DELETE: Menghapus transaksi jika salah input
  Future<void> deleteTransaction(int id) async {
    await isar.writeTxn(() async {
      await isar.transactions.delete(id);
    });
  }
}