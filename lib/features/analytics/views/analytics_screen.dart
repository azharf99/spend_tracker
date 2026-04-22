import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../transactions/bloc/transaction_bloc.dart';
import '../../categories/category.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analisis Pengeluaran'),
        centerTitle: true,
      ),
      body: BlocBuilder<TransactionBloc, TransactionState>(
        builder: (context, state) {
          if (state is TransactionLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is TransactionLoaded) {
            final transactions = state.transactions;

            // 1. Logika Grouping (Sama seperti GROUP BY di SQL)
            Map<String, int> expenseByCategory = {};
            int totalExpense = 0;

            for (var tx in transactions) {
              if (tx.category.value?.type == TransactionType.expense) {
                final catName = tx.category.value?.name ?? 'Lainnya';
                expenseByCategory[catName] = (expenseByCategory[catName] ?? 0) + tx.amount;
                totalExpense += tx.amount;
              }
            }

            // Jika tidak ada pengeluaran sama sekali
            if (totalExpense == 0) {
              return const Center(child: Text('Belum ada data pengeluaran untuk dianalisis.'));
            }

            // 2. Persiapkan Data untuk Pie Chart
            List<PieChartSectionData> pieSections = [];
            List<Widget> legendWidgets = []; // Untuk daftar di bawah chart
            
            int colorIndex = 0;
            // Daftar warna cerah agar grafik tidak membosankan
            final colors = [Colors.red, Colors.blue, Colors.orange, Colors.purple, Colors.teal, Colors.amber];

            expenseByCategory.forEach((catName, amount) {
              final percentage = (amount / totalExpense) * 100;
              final color = colors[colorIndex % colors.length];

              // Potongan Pie Chart
              pieSections.add(
                PieChartSectionData(
                  color: color,
                  value: percentage,
                  title: '${percentage.toStringAsFixed(1)}%',
                  radius: 60,
                  titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              );

              // Item Legend untuk daftar di bawah
              legendWidgets.add(
                ListTile(
                  leading: CircleAvatar(backgroundColor: color, radius: 12),
                  title: Text(catName),
                  subtitle: Text('${percentage.toStringAsFixed(1)}% dari total'),
                  trailing: Text(currencyFormat.format(amount), style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              );

              colorIndex++;
            });

            // 3. Render UI (Grafik di atas, Daftar di bawah)
            return Column(
              children: [
                const SizedBox(height: 32),
                const Text('Distribusi Pengeluaran Bulan Ini', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 24),
                
                // --- WIDGET GRAFIK ---
                SizedBox(
                  height: 250,
                  child: PieChart(
                    PieChartData(
                      sections: pieSections,
                      centerSpaceRadius: 50, // Membuatnya menjadi Donut Chart (beri nilai 0 untuk Pie Chart penuh)
                      sectionsSpace: 2, // Jarak antar potongan
                    ),
                  ),
                ),
                
                const SizedBox(height: 32),
                const Divider(),
                
                // --- WIDGET DAFTAR KATEGORI ---
                Expanded(
                  child: ListView(
                    children: legendWidgets,
                  ),
                ),
              ],
            );
          }

          return const SizedBox();
        },
      ),
    );
  }
}