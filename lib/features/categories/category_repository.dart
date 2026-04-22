import 'package:isar/isar.dart';
import 'category.dart';

class CategoryRepository {
  final Isar isar;

  CategoryRepository(this.isar);

  // CREATE: Menyimpan kategori baru
  Future<void> addCategory(Category category) async {
    await isar.writeTxn(() async {
      await isar.categorys.put(category); // 'put' berfungsi ganda: Insert jika ID baru, Update jika ID sudah ada
    });
  }

  // READ: Mengambil semua kategori
  Future<List<Category>> getAllCategories() async {
    // Menarik semua data secara asinkron
    return await isar.categorys.where().findAll();
  }

  // READ: Mengambil kategori berdasarkan tipenya (Income / Expense)
  Future<List<Category>> getCategoriesByType(TransactionType type) async {
    return await isar.categorys.filter().typeEqualTo(type).findAll();
  }

  // DELETE: Menghapus kategori berdasarkan ID
  Future<void> deleteCategory(int id) async {
    await isar.writeTxn(() async {
      await isar.categorys.delete(id);
    });
  }
}