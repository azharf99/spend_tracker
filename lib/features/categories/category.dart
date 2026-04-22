import 'package:isar/isar.dart';

part 'category.g.dart'; // File ini akan di-generate otomatis oleh Isar

// Kita gunakan enum untuk memastikan tipe transaksi terstandarisasi
enum TransactionType { income, expense }

@collection
class Category {
  Id id = Isar.autoIncrement; // Primary Key

  @Enumerated(EnumType.name)
  late TransactionType type; // 'income' atau 'expense'

  late String name; // Contoh: "Gaji Utama", "Kebutuhan Rinjani", "Popok Naka", "Listrik"

  String? iconName; // Opsional: Untuk menyimpan nama icon UI, agar laporan visualnya lebih cantik
}