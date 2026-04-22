// lib/features/transactions/bloc/transaction_state.dart
part of 'transaction_bloc.dart';

abstract class TransactionState {}

// State awal sebelum apa pun terjadi
class TransactionInitial extends TransactionState {}

// State saat sedang mengambil data dari database lokal
class TransactionLoading extends TransactionState {}

// State sukses memuat data. Membawa payload berupa List data yang siap dirender UI
class TransactionLoaded extends TransactionState {
  final List<Transaction> transactions;

  TransactionLoaded(this.transactions);
}

// State jika terjadi error (misal database korup)
class TransactionError extends TransactionState {
  final String message;

  TransactionError(this.message);
}