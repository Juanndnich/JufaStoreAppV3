import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';

class PremiumCatalogRepository {
  PremiumCatalogRepository(this._db);

  final AppDatabase _db;

  Stream<List<PremiumAppProduct>> watchAll() =>
      _db.premiumAppDao.watchAllProducts();

  Future<List<PremiumAppProduct>> getAll() =>
      _db.premiumAppDao.getAllProducts();

  Future<int> addProduct({
    required String appName,
    required String durationLabel,
    required int buyPrice,
    required int sellPrice,
    String? notes,
  }) {
    return _db.premiumAppDao.insertProduct(
      PremiumAppProductsCompanion.insert(
        appName: appName.trim(),
        durationLabel: durationLabel.trim(),
        buyPrice: buyPrice,
        sellPrice: sellPrice,
        notes: Value(notes?.trim().isEmpty == true ? null : notes?.trim()),
      ),
    );
  }

  Future<bool> updateProduct(PremiumAppProduct updated) =>
      _db.premiumAppDao.updateProduct(updated);

  Future<int> deleteProduct(int id) => _db.premiumAppDao.deleteProductById(id);
}

final premiumCatalogRepositoryProvider = Provider<PremiumCatalogRepository>((
  ref,
) {
  return PremiumCatalogRepository(ref.watch(appDatabaseProvider));
});
