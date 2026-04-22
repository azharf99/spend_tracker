import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/database/local_database.dart';
import 'features/transactions/transaction_repository.dart';
import 'features/transactions/bloc/transaction_bloc.dart';
import 'features/categories/category_repository.dart';
import 'features/transactions/views/add_transaction_screen.dart';
import 'features/transactions/views/dashboard_screen.dart';

void main() async {
  // Pastikan core Flutter sudah menyala sebelum menjalankan async code (Isar)
  WidgetsFlutterBinding.ensureInitialized();
  
  // 1. Inisialisasi Database Isar
  final db = LocalDatabase();
  await db.initialize();

  // 2. Inisialisasi Repository dengan Isar

  // 3. Jalankan aplikasi dengan menyuntikkan Repository ke dalamnya
  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (context) => TransactionRepository(db.isar)),
        RepositoryProvider(create: (context) => CategoryRepository(db.isar)),
      ],
      child: const SpendTrackerApp(),
    ),
  );
}

class SpendTrackerApp extends StatelessWidget {
  const SpendTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // 4. Menyediakan TransactionBloc ke seluruh Widget Tree
        // Kita juga otomatis memanggil event 'LoadTransactions' saat BLoC pertama kali dibuat
        BlocProvider<TransactionBloc>(
          create: (context) => TransactionBloc(
            context.read<TransactionRepository>(),
          )..add(LoadTransactions()), 
        ),
      ],
      child: MaterialApp(
        title: 'Spend Tracker',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          useMaterial3: true,
        ),
        home: Scaffold(
          appBar: AppBar(title: const Text('Spend Tracker')),
          body: const DashboardScreen(),
          // Tambahkan FloatingActionButton ini
          floatingActionButton: Builder(
            builder: (context) {
              return FloatingActionButton(
                onPressed: () {
                  // Navigasi ke halaman AddTransactionScreen
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const AddTransactionScreen()),
                  );
                },
                child: const Icon(Icons.add),
              );
            }
          ),
        ),
      ),
    );
  }
}