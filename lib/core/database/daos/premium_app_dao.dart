import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/premium_app_products_table.dart';

part 'premium_app_dao.g.dart';

@DriftAccessor(tables: [PremiumAppProducts])
class PremiumAppDao extends DatabaseAccessor<AppDatabase>
    with _$PremiumAppDaoMixin {
  PremiumAppDao(super.db);

  Stream<List<PremiumAppProduct>> watchAllProducts() {
    return (select(premiumAppProducts)..orderBy([
      (t) => OrderingTerm(expression: t.appName),
      (t) => OrderingTerm(expression: t.sellPrice),
    ])).watch();
  }

  Future<List<PremiumAppProduct>> getAllProducts() =>
      select(premiumAppProducts).get();

  Future<int> insertProduct(PremiumAppProductsCompanion entry) =>
      into(premiumAppProducts).insert(entry);

  Future<bool> updateProduct(PremiumAppProduct entry) =>
      update(premiumAppProducts).replace(entry);

  Future<int> deleteProductById(int id) =>
      (delete(premiumAppProducts)..where((t) => t.id.equals(id))).go();
}
