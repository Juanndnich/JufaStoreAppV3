// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'premium_app_dao.dart';

// ignore_for_file: type=lint
mixin _$PremiumAppDaoMixin on DatabaseAccessor<AppDatabase> {
  $PremiumAppProductsTable get premiumAppProducts =>
      attachedDatabase.premiumAppProducts;
  PremiumAppDaoManager get managers => PremiumAppDaoManager(this);
}

class PremiumAppDaoManager {
  final _$PremiumAppDaoMixin _db;
  PremiumAppDaoManager(this._db);
  $$PremiumAppProductsTableTableManager get premiumAppProducts =>
      $$PremiumAppProductsTableTableManager(
        _db.attachedDatabase,
        _db.premiumAppProducts,
      );
}
