// lib/features/transactions/bloc/transaction_event.dart
part of 'transaction_bloc.dart'; // Menandakan ini bagian dari file bloc utama

abstract class TransactionEvent {}

// Event saat aplikasi pertama kali dibuka (Minta data bulan ini)
class LoadTransactions extends TransactionEvent {}

// Event saat user menekan tombol "Simpan" di form pengeluaran/pemasukan
class AddTransaction extends TransactionEvent {
  final Transaction transaction; // Membawa payload berupa data transaksi baru

  AddTransaction(this.transaction);
}

// Event saat user menggeser (swipe) daftar transaksi untuk menghapus
class DeleteTransaction extends TransactionEvent {
  final int id;

  DeleteTransaction(this.id);
}