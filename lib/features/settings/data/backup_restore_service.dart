import 'dart:convert';
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/database/app_database.dart';
import '../../../core/services/preferences_service.dart';

class BackupRestoreService {
  BackupRestoreService(this._db, this._prefs);

  final AppDatabase _db;
  final PreferencesService _prefs;

  Future<File> exportBackupToFile() async {
    final batches = await _db.stockDao.getAllBatches();
    final usages = await _db.stockDao.getAllPersonalUsages();
    final sales = await _db.salesDao.getAllSales();
    final webOrders = await _db.salesDao.getAllWebOrders();
    final investors = await _db.investorDao.getAllInvestors();
    final investorPayouts = await _db.investorDao.getAllPayouts();
    final notifications = await _db.select(_db.appNotifications).get();
    final premiumProducts = await _db.premiumAppDao.getAllProducts();

    final payload = {
      'app': 'jufa_store',
      'schemaVersion': 4,
      'exportedAt': DateTime.now().toIso8601String(),
      'preferences': {
        'profileName': _prefs.profileName,
        'storeName': _prefs.storeName,
        'adminWhatsapp': _prefs.adminWhatsapp,
        'profileBio': _prefs.profileBio,
        'sellRate': _prefs.sellRate,
        'lowStockThreshold': _prefs.lowStockThreshold,
        'gamepassTax': _prefs.isGamepassTaxEnabled,
        'themeModeKey': _prefs.themeModeKey,
        'accentHex1': _prefs.accentHex1,
        'accentHex2': _prefs.accentHex2,
        'gradientEnabled': _prefs.isGradientEnabled,
      },
      'stockBatches':
          batches
              .map(
                (b) => {
                  'sourceName': b.sourceName,
                  'initialRobux': b.initialRobux,
                  'remainingRobux': b.remainingRobux,
                  'soldRobux': b.soldRobux,
                  'personalUsedRobux': b.personalUsedRobux,
                  'buyRate': b.buyRate,
                  'totalCost': b.totalCost,
                  'fundingSource': b.fundingSource,
                  'personalAmount': b.personalAmount,
                  'loanAmount': b.loanAmount,
                  'purchaseDate': b.purchaseDate.toIso8601String(),
                  'loanDate': b.loanDate?.toIso8601String(),
                  'dueDate': b.dueDate?.toIso8601String(),
                  'isLoanPaid': b.isLoanPaid,
                  'isRemainderInput': b.isRemainderInput,
                  'revenueGenerated': b.revenueGenerated,
                  'notes': b.notes,
                },
              )
              .toList(),
      'personalUsages':
          usages
              .map(
                (u) => {
                  'robuxAmount': u.robuxAmount,
                  'purpose': u.purpose,
                  'usageDate': u.usageDate.toIso8601String(),
                },
              )
              .toList(),
      'salesTransactions':
          sales
              .map(
                (s) => {
                  'saleType': s.saleType,
                  'productName': s.productName,
                  'robloxUsername': s.robloxUsername,
                  'robuxAmount': s.robuxAmount,
                  'durationLabel': s.durationLabel,
                  'sellRate': s.sellRate,
                  'totalPrice': s.totalPrice,
                  'costAmount': s.costAmount,
                  'profitAmount': s.profitAmount,
                  'saleDate': s.saleDate.toIso8601String(),
                  'notes': s.notes,
                  'customerWhatsapp': s.customerWhatsapp,
                  'expiryDate': s.expiryDate?.toIso8601String(),
                  'paymentStatus': s.paymentStatus,
                  'paidAmount': s.paidAmount,
                },
              )
              .toList(),
      'webOrders':
          webOrders
              .map(
                (w) => {
                  'orderCode': w.orderCode,
                  'customerName': w.customerName,
                  'whatsappNumber': w.whatsappNumber,
                  'orderType': w.orderType,
                  'productName': w.productName,
                  'robuxAmount': w.robuxAmount,
                  'totalPrice': w.totalPrice,
                  'status': w.status,
                  'orderedAt': w.orderedAt.toIso8601String(),
                  'notes': w.notes,
                },
              )
              .toList(),
      'investors':
          investors
              .map(
                (inv) => {
                  'legacyId': inv.id,
                  'name': inv.name,
                  'capitalAmount': inv.capitalAmount,
                  'profitShareScheme': inv.profitShareScheme,
                  'profitSharePercent': inv.profitSharePercent,
                  'joinDate': inv.joinDate.toIso8601String(),
                  'targetReturnDate': inv.targetReturnDate?.toIso8601String(),
                  'isReturned': inv.isReturned,
                  'notes': inv.notes,
                },
              )
              .toList(),
      'investorPayouts':
          investorPayouts
              .map(
                (p) => {
                  'investorLegacyId': p.investorId,
                  'amount': p.amount,
                  'payoutDate': p.payoutDate.toIso8601String(),
                  'notes': p.notes,
                },
              )
              .toList(),
      'appNotifications':
          notifications
              .map(
                (n) => {
                  'title': n.title,
                  'body': n.body,
                  'category': n.category,
                  'isRead': n.isRead,
                  'payload': n.payload,
                  'createdAt': n.createdAt.toIso8601String(),
                },
              )
              .toList(),
      'premiumAppProducts':
          premiumProducts
              .map(
                (prod) => {
                  'appName': prod.appName,
                  'durationLabel': prod.durationLabel,
                  'buyPrice': prod.buyPrice,
                  'sellPrice': prod.sellPrice,
                  'notes': prod.notes,
                },
              )
              .toList(),
    };

    final dir = await getTemporaryDirectory();
    final ts = DateTime.now().millisecondsSinceEpoch;
    final file = File(p.join(dir.path, 'jufa_store_backup_$ts.json'));
    await file.writeAsString(
      const JsonEncoder.withIndent('  ').convert(payload),
    );
    await _prefs.setLastBackupIso(DateTime.now().toIso8601String());

    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path)], subject: 'Backup Data Jufa Store'),
    );
    return file;
  }

  Future<bool> importBackupFromFile() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (files.isEmpty) return false;
    final path = files.first.path;
    if (path == null) return false;

    final raw = await File(path).readAsString();
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Format JSON backup tidak valid.');
    }
    final data = decoded;
    final hasValidSchema =
        data['schemaVersion'] is int &&
        (data['stockBatches'] is List || data['salesTransactions'] is List);
    if (!hasValidSchema) {
      throw const FormatException(
        'File JSON bukan merupakan file backup resmi Jufa Store.',
      );
    }

    await _db.transaction(() async {
      await _db.clearAllTables();

      final batches = (data['stockBatches'] as List<dynamic>?) ?? [];
      for (final item in batches.cast<Map<String, dynamic>>()) {
        await _db.stockDao.insertBatch(
          StockBatchesCompanion.insert(
            sourceName: item['sourceName'] as String,
            initialRobux: item['initialRobux'] as int,
            remainingRobux: item['remainingRobux'] as int,
            soldRobux: Value((item['soldRobux'] as int?) ?? 0),
            personalUsedRobux: Value((item['personalUsedRobux'] as int?) ?? 0),
            buyRate: (item['buyRate'] as num).toDouble(),
            totalCost: item['totalCost'] as int,
            fundingSource: item['fundingSource'] as String,
            personalAmount: Value((item['personalAmount'] as int?) ?? 0),
            loanAmount: Value((item['loanAmount'] as int?) ?? 0),
            purchaseDate: DateTime.parse(item['purchaseDate'] as String),
            loanDate: Value(
              item['loanDate'] != null
                  ? DateTime.parse(item['loanDate'] as String)
                  : null,
            ),
            dueDate: Value(
              item['dueDate'] != null
                  ? DateTime.parse(item['dueDate'] as String)
                  : null,
            ),
            isLoanPaid: Value((item['isLoanPaid'] as bool?) ?? true),
            isRemainderInput: Value(
              (item['isRemainderInput'] as bool?) ?? false,
            ),
            revenueGenerated: Value((item['revenueGenerated'] as int?) ?? 0),
            notes: Value(item['notes'] as String?),
          ),
        );
      }

      final usages = (data['personalUsages'] as List<dynamic>?) ?? [];
      for (final item in usages.cast<Map<String, dynamic>>()) {
        await _db.stockDao.insertPersonalUsage(
          PersonalUsagesCompanion.insert(
            robuxAmount: item['robuxAmount'] as int,
            purpose: item['purpose'] as String,
            usageDate: DateTime.parse(item['usageDate'] as String),
          ),
        );
      }

      final sales = (data['salesTransactions'] as List<dynamic>?) ?? [];
      for (final item in sales.cast<Map<String, dynamic>>()) {
        await _db.salesDao.insertSale(
          SalesTransactionsCompanion.insert(
            saleType: item['saleType'] as String,
            productName: item['productName'] as String,
            robloxUsername: Value(item['robloxUsername'] as String?),
            robuxAmount: Value(item['robuxAmount'] as int?),
            durationLabel: Value(item['durationLabel'] as String?),
            sellRate: Value((item['sellRate'] as num?)?.toDouble()),
            totalPrice: item['totalPrice'] as int,
            costAmount: Value((item['costAmount'] as int?) ?? 0),
            profitAmount: Value((item['profitAmount'] as int?) ?? 0),
            saleDate: DateTime.parse(item['saleDate'] as String),
            notes: Value(item['notes'] as String?),
            customerWhatsapp: Value(item['customerWhatsapp'] as String?),
            expiryDate: Value(
              item['expiryDate'] != null
                  ? DateTime.parse(item['expiryDate'] as String)
                  : null,
            ),
            paymentStatus: Value((item['paymentStatus'] as String?) ?? 'paid'),
            paidAmount: Value(
              (item['paidAmount'] as int?) ?? (item['totalPrice'] as int),
            ),
          ),
        );
      }

      final webOrders = (data['webOrders'] as List<dynamic>?) ?? [];
      for (final item in webOrders.cast<Map<String, dynamic>>()) {
        await _db.salesDao.insertWebOrder(
          WebOrdersCompanion.insert(
            orderCode: item['orderCode'] as String,
            customerName: item['customerName'] as String,
            whatsappNumber: item['whatsappNumber'] as String,
            orderType: item['orderType'] as String,
            productName: item['productName'] as String,
            robuxAmount: Value(item['robuxAmount'] as int?),
            totalPrice: item['totalPrice'] as int,
            status: Value((item['status'] as String?) ?? 'pending'),
            orderedAt: DateTime.parse(item['orderedAt'] as String),
            notes: Value(item['notes'] as String?),
          ),
        );
      }

      final investors = (data['investors'] as List<dynamic>?) ?? [];
      final investorIdMap = <int, int>{};
      for (final item in investors.cast<Map<String, dynamic>>()) {
        final newId = await _db.investorDao.insertInvestor(
          InvestorsCompanion.insert(
            name: item['name'] as String,
            capitalAmount: item['capitalAmount'] as int,
            profitShareScheme: item['profitShareScheme'] as String,
            profitSharePercent: Value(
              (item['profitSharePercent'] as num?)?.toDouble() ?? 0,
            ),
            joinDate: DateTime.parse(item['joinDate'] as String),
            targetReturnDate: Value(
              item['targetReturnDate'] != null
                  ? DateTime.parse(item['targetReturnDate'] as String)
                  : null,
            ),
            isReturned: Value((item['isReturned'] as bool?) ?? false),
            notes: Value(item['notes'] as String?),
          ),
        );
        final legacyId = item['legacyId'] as int?;
        if (legacyId != null) {
          investorIdMap[legacyId] = newId;
        }
      }

      final payouts = (data['investorPayouts'] as List<dynamic>?) ?? [];
      for (final item in payouts.cast<Map<String, dynamic>>()) {
        final legacyInvId = item['investorLegacyId'] as int?;
        final mappedId = legacyInvId != null ? investorIdMap[legacyInvId] : null;
        if (mappedId == null) continue;
        await _db.investorDao.insertPayout(
          InvestorPayoutsCompanion.insert(
            investorId: mappedId,
            amount: item['amount'] as int,
            payoutDate: DateTime.parse(item['payoutDate'] as String),
            notes: Value(item['notes'] as String?),
          ),
        );
      }

      final notifications = (data['appNotifications'] as List<dynamic>?) ?? [];
      for (final item in notifications.cast<Map<String, dynamic>>()) {
        await _db.notificationDao.insertNotification(
          AppNotificationsCompanion.insert(
            title: item['title'] as String,
            body: item['body'] as String,
            category: Value((item['category'] as String?) ?? 'system'),
            isRead: Value((item['isRead'] as bool?) ?? false),
            payload: Value(item['payload'] as String?),
            createdAt: Value(
              item['createdAt'] != null
                  ? DateTime.parse(item['createdAt'] as String)
                  : DateTime.now(),
            ),
          ),
        );
      }

      final premiumProducts =
          (data['premiumAppProducts'] as List<dynamic>?) ?? [];
      for (final item in premiumProducts.cast<Map<String, dynamic>>()) {
        await _db.premiumAppDao.insertProduct(
          PremiumAppProductsCompanion.insert(
            appName: item['appName'] as String,
            durationLabel: item['durationLabel'] as String,
            buyPrice: (item['buyPrice'] as int?) ?? 0,
            sellPrice: item['sellPrice'] as int,
            notes: Value(item['notes'] as String?),
          ),
        );
      }
    });

    final prefMap = data['preferences'] as Map<String, dynamic>?;
    if (prefMap != null) {
      if (prefMap['profileName'] is String &&
          (prefMap['profileName'] as String).trim().isNotEmpty) {
        await _prefs.setProfileName(prefMap['profileName'] as String);
      }
      if (prefMap['storeName'] is String &&
          (prefMap['storeName'] as String).trim().isNotEmpty) {
        await _prefs.setStoreName(prefMap['storeName'] as String);
      }
      if (prefMap['adminWhatsapp'] is String) {
        await _prefs.setAdminWhatsapp(prefMap['adminWhatsapp'] as String);
      }
      if (prefMap['profileBio'] is String) {
        await _prefs.setProfileBio(prefMap['profileBio'] as String);
      }
      if (prefMap['sellRate'] is num) {
        await _prefs.setSellRate((prefMap['sellRate'] as num).toDouble());
      }
      if (prefMap['lowStockThreshold'] is int) {
        await _prefs.setLowStockThreshold(prefMap['lowStockThreshold'] as int);
      }
      if (prefMap['gamepassTax'] is bool) {
        await _prefs.setGamepassTaxEnabled(prefMap['gamepassTax'] as bool);
      }
      if (prefMap['themeModeKey'] is String) {
        await _prefs.setThemeModeKey(prefMap['themeModeKey'] as String);
      }
      if (prefMap['accentHex1'] is String) {
        await _prefs.setAccentHex1(prefMap['accentHex1'] as String);
      }
      if (prefMap['accentHex2'] is String) {
        await _prefs.setAccentHex2(prefMap['accentHex2'] as String);
      }
      if (prefMap['gradientEnabled'] is bool) {
        await _prefs.setGradientEnabled(prefMap['gradientEnabled'] as bool);
      }
    }

    return true;
  }
}

final backupRestoreServiceProvider = Provider<BackupRestoreService>((ref) {
  return BackupRestoreService(
    ref.watch(appDatabaseProvider),
    ref.watch(preferencesServiceProvider),
  );
});
