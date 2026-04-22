import 'package:isar/isar.dart';
import '../categories/category.dart';

part 'transaction.g.dart'; // File ini akan di-generate otomatis oleh Isar

@collection
class Transaction {
  Id id = Isar.autoIncrement; // Primary Key

  // Menggunakan 'int' untuk nominal Rupiah sangat disarankan untuk menghindari 
  // bug presisi desimal (floating-point error) saat kalkulasi persentase nanti.
  late int amount; 

  @Index() // Kita beri index pada tanggal karena kita akan sering melakukan filter by Date (bulanan/mingguan)
  late DateTime date;

  String? note; // Opsional: Catatan spesifik, misalnya "Beli di minimarket depan"

  bool isRoutine = false; // Flag untuk memenuhi spesifikasimu: menandai pengeluaran rutin

  // Relasi NoSQL: Menghubungkan Transaksi ke Kategori (Ekuivalen dengan Foreign Key)
  final category = IsarLink<Category>(); 
}