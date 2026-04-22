// lib/features/transactions/bloc/transaction_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import '../transaction.dart';
import '../transaction_repository.dart';

part 'transaction_event.dart';
part 'transaction_state.dart';

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  // BLoC membutuhkan Repository untuk mengakses database
  final TransactionRepository repository;

  TransactionBloc(this.repository) : super(TransactionInitial()) {
    // Daftarkan handler untuk setiap Event menggunakan 'on<Event>'
    on<LoadTransactions>(_onLoadTransactions);
    on<AddTransaction>(_onAddTransaction);
    on<DeleteTransaction>(_onDeleteTransaction);
  }

  // Handler: Ambil Data
  Future<void> _onLoadTransactions(LoadTransactions event, Emitter<TransactionState> emit) async {
    emit(TransactionLoading()); // 1. Beritahu UI untuk menampilkan Loading
    try {
      // 2. Minta data ke repository
      final transactions = await repository.getTransactionsForCurrentMonth();
      // 3. Beritahu UI bahwa data siap ditampilkan
      emit(TransactionLoaded(transactions)); 
    } catch (e) {
      emit(TransactionError("Gagal memuat transaksi: ${e.toString()}"));
    }
  }

  // Handler: Tambah Data
  Future<void> _onAddTransaction(AddTransaction event, Emitter<TransactionState> emit) async {
    try {
      // 1. Simpan ke database
      await repository.addTransaction(event.transaction);
      // 2. Refresh ulang daftar transaksi (panggil event LoadTransactions secara internal)
      add(LoadTransactions()); 
    } catch (e) {
      emit(TransactionError("Gagal menyimpan transaksi"));
    }
  }

  // Handler: Hapus Data
  Future<void> _onDeleteTransaction(DeleteTransaction event, Emitter<TransactionState> emit) async {
    try {
      await repository.deleteTransaction(event.id);
      add(LoadTransactions()); // Refresh setelah menghapus
    } catch (e) {
      emit(TransactionError("Gagal menghapus transaksi"));
    }
  }
}