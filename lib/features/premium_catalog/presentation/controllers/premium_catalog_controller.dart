import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/app_database.dart';
import '../../data/premium_catalog_repository.dart';

final premiumCatalogProvider = StreamProvider<List<PremiumAppProduct>>((ref) {
  return ref.watch(premiumCatalogRepositoryProvider).watchAll();
});
