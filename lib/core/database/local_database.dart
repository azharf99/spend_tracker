import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
// Import file model dan schema (file .g.dart yang baru saja di-generate)
import '../../features/categories/category.dart';
import '../../features/transactions/transaction.dart';

class LocalDatabase {
  late final Isar isar;

  // Fungsi ini akan kita panggil satu kali saat aplikasi pertama kali dibuka (di main.dart)
  Future<void> initialize() async {
    final dir = await getApplicationDocumentsDirectory();
    isar = await Isar.open(
      [CategorySchema, TransactionSchema],
      directory: dir.path,
    );

    // --- LOGIKA SEEDING KATEGORI DEFAULT ---
    // Cek apakah tabel kategori masih kosong
    if (await isar.categorys.count() == 0) {
      await isar.writeTxn(() async {
        await isar.categorys.putAll([
          Category()..name = 'Gaji Utama'..type = TransactionType.income,
          Category()..name = 'Proyek Freelance'..type = TransactionType.income,
          Category()..name = 'Kebutuhan Rumah'..type = TransactionType.expense,
          Category()..name = 'Makan & Minum'..type = TransactionType.expense,
          Category()..name = 'Kebutuhan Anak'..type = TransactionType.expense,
        ]);
      });
    }
  }
}