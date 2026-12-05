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

    final payload = {
      'schemaVersion': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'preferences': {
        'profileName': _prefs.profileName,
        'sellRate': _prefs.sellRate,
        'gamepassTax': _prefs.isGamepassTaxEnabled,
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
    };

    final dir = await getApplicationDocumentsDirectory();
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
    final data = jsonDecode(raw) as Map<String, dynamic>;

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
    });

    final prefMap = data['preferences'] as Map<String, dynamic>?;
    if (prefMap != null) {
      if (prefMap['sellRate'] is num) {
        await _prefs.setSellRate((prefMap['sellRate'] as num).toDouble());
      }
      if (prefMap['gamepassTax'] is bool) {
        await _prefs.setGamepassTaxEnabled(prefMap['gamepassTax'] as bool);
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
