import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart'; // Tambahkan package intl di pubspec.yaml untuk format Rupiah
import '../bloc/transaction_bloc.dart';
import '../transaction.dart';
import '../../categories/category.dart';
import '../../analytics/views/analytics_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Fungsi pembantu untuk format mata uang
    final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ringkasan Keuangan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.pie_chart),
            tooltip: 'Analisis Pengeluaran',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AnalyticsScreen()),
              );
            },
          ),
        ],),
      body: BlocBuilder<TransactionBloc, TransactionState>(
        builder: (context, state) {
          if (state is TransactionLoading) {
            return const Center(child: CircularProgressIndicator());
          } 
          
          if (state is TransactionLoaded) {
            final transactions = state.transactions;

            if (transactions.isEmpty) {
              return const Center(child: Text('Belum ada transaksi bulan ini.'));
            }

            // Hitung Agregasi secara on-the-fly
            int totalIncome = 0;
            int totalExpense = 0;
            for (var tx in transactions) {
              if (tx.category.value?.type == TransactionType.income) {
                totalIncome += tx.amount;
              } else {
                totalExpense += tx.amount;
              }
            }

            return Column(
              children: [
                // --- SECTION 1: SUMMARY CARDS ---
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      _buildSummaryCard('Pemasukan', totalIncome, Colors.green, context),
                      const SizedBox(width: 16),
                      _buildSummaryCard('Pengeluaran', totalExpense, Colors.red, context),
                    ],
                  ),
                ),

                const Divider(),
                
                // --- SECTION 2: LIST TRANSAKSI ---
                Expanded(
                  child: ListView.builder(
                    itemCount: transactions.length,
                    itemBuilder: (context, index) {
                      final tx = transactions[index];
                      final isIncome = tx.category.value?.type == TransactionType.income;

                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isIncome ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                          child: Icon(
                            isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                            color: isIncome ? Colors.green : Colors.red,
                          ),
                        ),
                        title: Text(tx.category.value?.name ?? 'Tanpa Kategori'),
                        subtitle: Text(DateFormat('dd MMM yyyy').format(tx.date)),
                        trailing: Text(
                          currencyFormat.format(tx.amount),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isIncome ? Colors.green : Colors.red,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          }

          if (state is TransactionError) {
            return Center(child: Text(state.message));
          }

          return const SizedBox();
        },
      ),
    );
  }

  Widget _buildSummaryCard(String label, int amount, Color color, BuildContext context) {
    final format = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    return Expanded(
      child: Card(
        elevation: 0,
        color: color.withOpacity(0.1),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              FittedBox( // Agar teks panjang otomatis mengecil
                child: Text(format.format(amount), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}