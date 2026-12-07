// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $StockBatchesTable extends StockBatches
    with TableInfo<$StockBatchesTable, StockBatche> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StockBatchesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sourceNameMeta = const VerificationMeta(
    'sourceName',
  );
  @override
  late final GeneratedColumn<String> sourceName = GeneratedColumn<String>(
    'source_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _initialRobuxMeta = const VerificationMeta(
    'initialRobux',
  );
  @override
  late final GeneratedColumn<int> initialRobux = GeneratedColumn<int>(
    'initial_robux',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _remainingRobuxMeta = const VerificationMeta(
    'remainingRobux',
  );
  @override
  late final GeneratedColumn<int> remainingRobux = GeneratedColumn<int>(
    'remaining_robux',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _soldRobuxMeta = const VerificationMeta(
    'soldRobux',
  );
  @override
  late final GeneratedColumn<int> soldRobux = GeneratedColumn<int>(
    'sold_robux',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _personalUsedRobuxMeta = const VerificationMeta(
    'personalUsedRobux',
  );
  @override
  late final GeneratedColumn<int> personalUsedRobux = GeneratedColumn<int>(
    'personal_used_robux',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _buyRateMeta = const VerificationMeta(
    'buyRate',
  );
  @override
  late final GeneratedColumn<double> buyRate = GeneratedColumn<double>(
    'buy_rate',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalCostMeta = const VerificationMeta(
    'totalCost',
  );
  @override
  late final GeneratedColumn<int> totalCost = GeneratedColumn<int>(
    'total_cost',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fundingSourceMeta = const VerificationMeta(
    'fundingSource',
  );
  @override
  late final GeneratedColumn<String> fundingSource = GeneratedColumn<String>(
    'funding_source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personalAmountMeta = const VerificationMeta(
    'personalAmount',
  );
  @override
  late final GeneratedColumn<int> personalAmount = GeneratedColumn<int>(
    'personal_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _loanAmountMeta = const VerificationMeta(
    'loanAmount',
  );
  @override
  late final GeneratedColumn<int> loanAmount = GeneratedColumn<int>(
    'loan_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _purchaseDateMeta = const VerificationMeta(
    'purchaseDate',
  );
  @override
  late final GeneratedColumn<DateTime> purchaseDate = GeneratedColumn<DateTime>(
    'purchase_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _loanDateMeta = const VerificationMeta(
    'loanDate',
  );
  @override
  late final GeneratedColumn<DateTime> loanDate = GeneratedColumn<DateTime>(
    'loan_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dueDateMeta = const VerificationMeta(
    'dueDate',
  );
  @override
  late final GeneratedColumn<DateTime> dueDate = GeneratedColumn<DateTime>(
    'due_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isLoanPaidMeta = const VerificationMeta(
    'isLoanPaid',
  );
  @override
  late final GeneratedColumn<bool> isLoanPaid = GeneratedColumn<bool>(
    'is_loan_paid',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_loan_paid" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isRemainderInputMeta = const VerificationMeta(
    'isRemainderInput',
  );
  @override
  late final GeneratedColumn<bool> isRemainderInput = GeneratedColumn<bool>(
    'is_remainder_input',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_remainder_input" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _revenueGeneratedMeta = const VerificationMeta(
    'revenueGenerated',
  );
  @override
  late final GeneratedColumn<int> revenueGenerated = GeneratedColumn<int>(
    'revenue_generated',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sourceName,
    initialRobux,
    remainingRobux,
    soldRobux,
    personalUsedRobux,
    buyRate,
    totalCost,
    fundingSource,
    personalAmount,
    loanAmount,
    purchaseDate,
    loanDate,
    dueDate,
    isLoanPaid,
    isRemainderInput,
    revenueGenerated,
    notes,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stock_batches';
  @override
  VerificationContext validateIntegrity(
    Insertable<StockBatche> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('source_name')) {
      context.handle(
        _sourceNameMeta,
        sourceName.isAcceptableOrUnknown(data['source_name']!, _sourceNameMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceNameMeta);
    }
    if (data.containsKey('initial_robux')) {
      context.handle(
        _initialRobuxMeta,
        initialRobux.isAcceptableOrUnknown(
          data['initial_robux']!,
          _initialRobuxMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_initialRobuxMeta);
    }
    if (data.containsKey('remaining_robux')) {
      context.handle(
        _remainingRobuxMeta,
        remainingRobux.isAcceptableOrUnknown(
          data['remaining_robux']!,
          _remainingRobuxMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_remainingRobuxMeta);
    }
    if (data.containsKey('sold_robux')) {
      context.handle(
        _soldRobuxMeta,
        soldRobux.isAcceptableOrUnknown(data['sold_robux']!, _soldRobuxMeta),
      );
    }
    if (data.containsKey('personal_used_robux')) {
      context.handle(
        _personalUsedRobuxMeta,
        personalUsedRobux.isAcceptableOrUnknown(
          data['personal_used_robux']!,
          _personalUsedRobuxMeta,
        ),
      );
    }
    if (data.containsKey('buy_rate')) {
      context.handle(
        _buyRateMeta,
        buyRate.isAcceptableOrUnknown(data['buy_rate']!, _buyRateMeta),
      );
    } else if (isInserting) {
      context.missing(_buyRateMeta);
    }
    if (data.containsKey('total_cost')) {
      context.handle(
        _totalCostMeta,
        totalCost.isAcceptableOrUnknown(data['total_cost']!, _totalCostMeta),
      );
    } else if (isInserting) {
      context.missing(_totalCostMeta);
    }
    if (data.containsKey('funding_source')) {
      context.handle(
        _fundingSourceMeta,
        fundingSource.isAcceptableOrUnknown(
          data['funding_source']!,
          _fundingSourceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fundingSourceMeta);
    }
    if (data.containsKey('personal_amount')) {
      context.handle(
        _personalAmountMeta,
        personalAmount.isAcceptableOrUnknown(
          data['personal_amount']!,
          _personalAmountMeta,
        ),
      );
    }
    if (data.containsKey('loan_amount')) {
      context.handle(
        _loanAmountMeta,
        loanAmount.isAcceptableOrUnknown(data['loan_amount']!, _loanAmountMeta),
      );
    }
    if (data.containsKey('purchase_date')) {
      context.handle(
        _purchaseDateMeta,
        purchaseDate.isAcceptableOrUnknown(
          data['purchase_date']!,
          _purchaseDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_purchaseDateMeta);
    }
    if (data.containsKey('loan_date')) {
      context.handle(
        _loanDateMeta,
        loanDate.isAcceptableOrUnknown(data['loan_date']!, _loanDateMeta),
      );
    }
    if (data.containsKey('due_date')) {
      context.handle(
        _dueDateMeta,
        dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta),
      );
    }
    if (data.containsKey('is_loan_paid')) {
      context.handle(
        _isLoanPaidMeta,
        isLoanPaid.isAcceptableOrUnknown(
          data['is_loan_paid']!,
          _isLoanPaidMeta,
        ),
      );
    }
    if (data.containsKey('is_remainder_input')) {
      context.handle(
        _isRemainderInputMeta,
        isRemainderInput.isAcceptableOrUnknown(
          data['is_remainder_input']!,
          _isRemainderInputMeta,
        ),
      );
    }
    if (data.containsKey('revenue_generated')) {
      context.handle(
        _revenueGeneratedMeta,
        revenueGenerated.isAcceptableOrUnknown(
          data['revenue_generated']!,
          _revenueGeneratedMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StockBatche map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StockBatche(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      sourceName:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}source_name'],
          )!,
      initialRobux:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}initial_robux'],
          )!,
      remainingRobux:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}remaining_robux'],
          )!,
      soldRobux:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}sold_robux'],
          )!,
      personalUsedRobux:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}personal_used_robux'],
          )!,
      buyRate:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}buy_rate'],
          )!,
      totalCost:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}total_cost'],
          )!,
      fundingSource:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}funding_source'],
          )!,
      personalAmount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}personal_amount'],
          )!,
      loanAmount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}loan_amount'],
          )!,
      purchaseDate:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}purchase_date'],
          )!,
      loanDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}loan_date'],
      ),
      dueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_date'],
      ),
      isLoanPaid:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}is_loan_paid'],
          )!,
      isRemainderInput:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}is_remainder_input'],
          )!,
      revenueGenerated:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}revenue_generated'],
          )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
    );
  }

  @override
  $StockBatchesTable createAlias(String alias) {
    return $StockBatchesTable(attachedDatabase, alias);
  }
}

class StockBatche extends DataClass implements Insertable<StockBatche> {
  final int id;
  final String sourceName;
  final int initialRobux;
  final int remainingRobux;
  final int soldRobux;
  final int personalUsedRobux;
  final double buyRate;
  final int totalCost;

  /// 'personal', 'loan', or 'combined'
  final String fundingSource;
  final int personalAmount;
  final int loanAmount;
  final DateTime purchaseDate;
  final DateTime? loanDate;
  final DateTime? dueDate;
  final bool isLoanPaid;
  final bool isRemainderInput;
  final int revenueGenerated;
  final String? notes;
  final DateTime createdAt;
  const StockBatche({
    required this.id,
    required this.sourceName,
    required this.initialRobux,
    required this.remainingRobux,
    required this.soldRobux,
    required this.personalUsedRobux,
    required this.buyRate,
    required this.totalCost,
    required this.fundingSource,
    required this.personalAmount,
    required this.loanAmount,
    required this.purchaseDate,
    this.loanDate,
    this.dueDate,
    required this.isLoanPaid,
    required this.isRemainderInput,
    required this.revenueGenerated,
    this.notes,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['source_name'] = Variable<String>(sourceName);
    map['initial_robux'] = Variable<int>(initialRobux);
    map['remaining_robux'] = Variable<int>(remainingRobux);
    map['sold_robux'] = Variable<int>(soldRobux);
    map['personal_used_robux'] = Variable<int>(personalUsedRobux);
    map['buy_rate'] = Variable<double>(buyRate);
    map['total_cost'] = Variable<int>(totalCost);
    map['funding_source'] = Variable<String>(fundingSource);
    map['personal_amount'] = Variable<int>(personalAmount);
    map['loan_amount'] = Variable<int>(loanAmount);
    map['purchase_date'] = Variable<DateTime>(purchaseDate);
    if (!nullToAbsent || loanDate != null) {
      map['loan_date'] = Variable<DateTime>(loanDate);
    }
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<DateTime>(dueDate);
    }
    map['is_loan_paid'] = Variable<bool>(isLoanPaid);
    map['is_remainder_input'] = Variable<bool>(isRemainderInput);
    map['revenue_generated'] = Variable<int>(revenueGenerated);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  StockBatchesCompanion toCompanion(bool nullToAbsent) {
    return StockBatchesCompanion(
      id: Value(id),
      sourceName: Value(sourceName),
      initialRobux: Value(initialRobux),
      remainingRobux: Value(remainingRobux),
      soldRobux: Value(soldRobux),
      personalUsedRobux: Value(personalUsedRobux),
      buyRate: Value(buyRate),
      totalCost: Value(totalCost),
      fundingSource: Value(fundingSource),
      personalAmount: Value(personalAmount),
      loanAmount: Value(loanAmount),
      purchaseDate: Value(purchaseDate),
      loanDate:
          loanDate == null && nullToAbsent
              ? const Value.absent()
              : Value(loanDate),
      dueDate:
          dueDate == null && nullToAbsent
              ? const Value.absent()
              : Value(dueDate),
      isLoanPaid: Value(isLoanPaid),
      isRemainderInput: Value(isRemainderInput),
      revenueGenerated: Value(revenueGenerated),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      createdAt: Value(createdAt),
    );
  }

  factory StockBatche.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StockBatche(
      id: serializer.fromJson<int>(json['id']),
      sourceName: serializer.fromJson<String>(json['sourceName']),
      initialRobux: serializer.fromJson<int>(json['initialRobux']),
      remainingRobux: serializer.fromJson<int>(json['remainingRobux']),
      soldRobux: serializer.fromJson<int>(json['soldRobux']),
      personalUsedRobux: serializer.fromJson<int>(json['personalUsedRobux']),
      buyRate: serializer.fromJson<double>(json['buyRate']),
      totalCost: serializer.fromJson<int>(json['totalCost']),
      fundingSource: serializer.fromJson<String>(json['fundingSource']),
      personalAmount: serializer.fromJson<int>(json['personalAmount']),
      loanAmount: serializer.fromJson<int>(json['loanAmount']),
      purchaseDate: serializer.fromJson<DateTime>(json['purchaseDate']),
      loanDate: serializer.fromJson<DateTime?>(json['loanDate']),
      dueDate: serializer.fromJson<DateTime?>(json['dueDate']),
      isLoanPaid: serializer.fromJson<bool>(json['isLoanPaid']),
      isRemainderInput: serializer.fromJson<bool>(json['isRemainderInput']),
      revenueGenerated: serializer.fromJson<int>(json['revenueGenerated']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sourceName': serializer.toJson<String>(sourceName),
      'initialRobux': serializer.toJson<int>(initialRobux),
      'remainingRobux': serializer.toJson<int>(remainingRobux),
      'soldRobux': serializer.toJson<int>(soldRobux),
      'personalUsedRobux': serializer.toJson<int>(personalUsedRobux),
      'buyRate': serializer.toJson<double>(buyRate),
      'totalCost': serializer.toJson<int>(totalCost),
      'fundingSource': serializer.toJson<String>(fundingSource),
      'personalAmount': serializer.toJson<int>(personalAmount),
      'loanAmount': serializer.toJson<int>(loanAmount),
      'purchaseDate': serializer.toJson<DateTime>(purchaseDate),
      'loanDate': serializer.toJson<DateTime?>(loanDate),
      'dueDate': serializer.toJson<DateTime?>(dueDate),
      'isLoanPaid': serializer.toJson<bool>(isLoanPaid),
      'isRemainderInput': serializer.toJson<bool>(isRemainderInput),
      'revenueGenerated': serializer.toJson<int>(revenueGenerated),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  StockBatche copyWith({
    int? id,
    String? sourceName,
    int? initialRobux,
    int? remainingRobux,
    int? soldRobux,
    int? personalUsedRobux,
    double? buyRate,
    int? totalCost,
    String? fundingSource,
    int? personalAmount,
    int? loanAmount,
    DateTime? purchaseDate,
    Value<DateTime?> loanDate = const Value.absent(),
    Value<DateTime?> dueDate = const Value.absent(),
    bool? isLoanPaid,
    bool? isRemainderInput,
    int? revenueGenerated,
    Value<String?> notes = const Value.absent(),
    DateTime? createdAt,
  }) => StockBatche(
    id: id ?? this.id,
    sourceName: sourceName ?? this.sourceName,
    initialRobux: initialRobux ?? this.initialRobux,
    remainingRobux: remainingRobux ?? this.remainingRobux,
    soldRobux: soldRobux ?? this.soldRobux,
    personalUsedRobux: personalUsedRobux ?? this.personalUsedRobux,
    buyRate: buyRate ?? this.buyRate,
    totalCost: totalCost ?? this.totalCost,
    fundingSource: fundingSource ?? this.fundingSource,
    personalAmount: personalAmount ?? this.personalAmount,
    loanAmount: loanAmount ?? this.loanAmount,
    purchaseDate: purchaseDate ?? this.purchaseDate,
    loanDate: loanDate.present ? loanDate.value : this.loanDate,
    dueDate: dueDate.present ? dueDate.value : this.dueDate,
    isLoanPaid: isLoanPaid ?? this.isLoanPaid,
    isRemainderInput: isRemainderInput ?? this.isRemainderInput,
    revenueGenerated: revenueGenerated ?? this.revenueGenerated,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
  );
  StockBatche copyWithCompanion(StockBatchesCompanion data) {
    return StockBatche(
      id: data.id.present ? data.id.value : this.id,
      sourceName:
          data.sourceName.present ? data.sourceName.value : this.sourceName,
      initialRobux:
          data.initialRobux.present
              ? data.initialRobux.value
              : this.initialRobux,
      remainingRobux:
          data.remainingRobux.present
              ? data.remainingRobux.value
              : this.remainingRobux,
      soldRobux: data.soldRobux.present ? data.soldRobux.value : this.soldRobux,
      personalUsedRobux:
          data.personalUsedRobux.present
              ? data.personalUsedRobux.value
              : this.personalUsedRobux,
      buyRate: data.buyRate.present ? data.buyRate.value : this.buyRate,
      totalCost: data.totalCost.present ? data.totalCost.value : this.totalCost,
      fundingSource:
          data.fundingSource.present
              ? data.fundingSource.value
              : this.fundingSource,
      personalAmount:
          data.personalAmount.present
              ? data.personalAmount.value
              : this.personalAmount,
      loanAmount:
          data.loanAmount.present ? data.loanAmount.value : this.loanAmount,
      purchaseDate:
          data.purchaseDate.present
              ? data.purchaseDate.value
              : this.purchaseDate,
      loanDate: data.loanDate.present ? data.loanDate.value : this.loanDate,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      isLoanPaid:
          data.isLoanPaid.present ? data.isLoanPaid.value : this.isLoanPaid,
      isRemainderInput:
          data.isRemainderInput.present
              ? data.isRemainderInput.value
              : this.isRemainderInput,
      revenueGenerated:
          data.revenueGenerated.present
              ? data.revenueGenerated.value
              : this.revenueGenerated,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StockBatche(')
          ..write('id: $id, ')
          ..write('sourceName: $sourceName, ')
          ..write('initialRobux: $initialRobux, ')
          ..write('remainingRobux: $remainingRobux, ')
          ..write('soldRobux: $soldRobux, ')
          ..write('personalUsedRobux: $personalUsedRobux, ')
          ..write('buyRate: $buyRate, ')
          ..write('totalCost: $totalCost, ')
          ..write('fundingSource: $fundingSource, ')
          ..write('personalAmount: $personalAmount, ')
          ..write('loanAmount: $loanAmount, ')
          ..write('purchaseDate: $purchaseDate, ')
          ..write('loanDate: $loanDate, ')
          ..write('dueDate: $dueDate, ')
          ..write('isLoanPaid: $isLoanPaid, ')
          ..write('isRemainderInput: $isRemainderInput, ')
          ..write('revenueGenerated: $revenueGenerated, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sourceName,
    initialRobux,
    remainingRobux,
    soldRobux,
    personalUsedRobux,
    buyRate,
    totalCost,
    fundingSource,
    personalAmount,
    loanAmount,
    purchaseDate,
    loanDate,
    dueDate,
    isLoanPaid,
    isRemainderInput,
    revenueGenerated,
    notes,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StockBatche &&
          other.id == this.id &&
          other.sourceName == this.sourceName &&
          other.initialRobux == this.initialRobux &&
          other.remainingRobux == this.remainingRobux &&
          other.soldRobux == this.soldRobux &&
          other.personalUsedRobux == this.personalUsedRobux &&
          other.buyRate == this.buyRate &&
          other.totalCost == this.totalCost &&
          other.fundingSource == this.fundingSource &&
          other.personalAmount == this.personalAmount &&
          other.loanAmount == this.loanAmount &&
          other.purchaseDate == this.purchaseDate &&
          other.loanDate == this.loanDate &&
          other.dueDate == this.dueDate &&
          other.isLoanPaid == this.isLoanPaid &&
          other.isRemainderInput == this.isRemainderInput &&
          other.revenueGenerated == this.revenueGenerated &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt);
}

class StockBatchesCompanion extends UpdateCompanion<StockBatche> {
  final Value<int> id;
  final Value<String> sourceName;
  final Value<int> initialRobux;
  final Value<int> remainingRobux;
  final Value<int> soldRobux;
  final Value<int> personalUsedRobux;
  final Value<double> buyRate;
  final Value<int> totalCost;
  final Value<String> fundingSource;
  final Value<int> personalAmount;
  final Value<int> loanAmount;
  final Value<DateTime> purchaseDate;
  final Value<DateTime?> loanDate;
  final Value<DateTime?> dueDate;
  final Value<bool> isLoanPaid;
  final Value<bool> isRemainderInput;
  final Value<int> revenueGenerated;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  const StockBatchesCompanion({
    this.id = const Value.absent(),
    this.sourceName = const Value.absent(),
    this.initialRobux = const Value.absent(),
    this.remainingRobux = const Value.absent(),
    this.soldRobux = const Value.absent(),
    this.personalUsedRobux = const Value.absent(),
    this.buyRate = const Value.absent(),
    this.totalCost = const Value.absent(),
    this.fundingSource = const Value.absent(),
    this.personalAmount = const Value.absent(),
    this.loanAmount = const Value.absent(),
    this.purchaseDate = const Value.absent(),
    this.loanDate = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.isLoanPaid = const Value.absent(),
    this.isRemainderInput = const Value.absent(),
    this.revenueGenerated = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  StockBatchesCompanion.insert({
    this.id = const Value.absent(),
    required String sourceName,
    required int initialRobux,
    required int remainingRobux,
    this.soldRobux = const Value.absent(),
    this.personalUsedRobux = const Value.absent(),
    required double buyRate,
    required int totalCost,
    required String fundingSource,
    this.personalAmount = const Value.absent(),
    this.loanAmount = const Value.absent(),
    required DateTime purchaseDate,
    this.loanDate = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.isLoanPaid = const Value.absent(),
    this.isRemainderInput = const Value.absent(),
    this.revenueGenerated = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : sourceName = Value(sourceName),
       initialRobux = Value(initialRobux),
       remainingRobux = Value(remainingRobux),
       buyRate = Value(buyRate),
       totalCost = Value(totalCost),
       fundingSource = Value(fundingSource),
       purchaseDate = Value(purchaseDate);
  static Insertable<StockBatche> custom({
    Expression<int>? id,
    Expression<String>? sourceName,
    Expression<int>? initialRobux,
    Expression<int>? remainingRobux,
    Expression<int>? soldRobux,
    Expression<int>? personalUsedRobux,
    Expression<double>? buyRate,
    Expression<int>? totalCost,
    Expression<String>? fundingSource,
    Expression<int>? personalAmount,
    Expression<int>? loanAmount,
    Expression<DateTime>? purchaseDate,
    Expression<DateTime>? loanDate,
    Expression<DateTime>? dueDate,
    Expression<bool>? isLoanPaid,
    Expression<bool>? isRemainderInput,
    Expression<int>? revenueGenerated,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sourceName != null) 'source_name': sourceName,
      if (initialRobux != null) 'initial_robux': initialRobux,
      if (remainingRobux != null) 'remaining_robux': remainingRobux,
      if (soldRobux != null) 'sold_robux': soldRobux,
      if (personalUsedRobux != null) 'personal_used_robux': personalUsedRobux,
      if (buyRate != null) 'buy_rate': buyRate,
      if (totalCost != null) 'total_cost': totalCost,
      if (fundingSource != null) 'funding_source': fundingSource,
      if (personalAmount != null) 'personal_amount': personalAmount,
      if (loanAmount != null) 'loan_amount': loanAmount,
      if (purchaseDate != null) 'purchase_date': purchaseDate,
      if (loanDate != null) 'loan_date': loanDate,
      if (dueDate != null) 'due_date': dueDate,
      if (isLoanPaid != null) 'is_loan_paid': isLoanPaid,
      if (isRemainderInput != null) 'is_remainder_input': isRemainderInput,
      if (revenueGenerated != null) 'revenue_generated': revenueGenerated,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  StockBatchesCompanion copyWith({
    Value<int>? id,
    Value<String>? sourceName,
    Value<int>? initialRobux,
    Value<int>? remainingRobux,
    Value<int>? soldRobux,
    Value<int>? personalUsedRobux,
    Value<double>? buyRate,
    Value<int>? totalCost,
    Value<String>? fundingSource,
    Value<int>? personalAmount,
    Value<int>? loanAmount,
    Value<DateTime>? purchaseDate,
    Value<DateTime?>? loanDate,
    Value<DateTime?>? dueDate,
    Value<bool>? isLoanPaid,
    Value<bool>? isRemainderInput,
    Value<int>? revenueGenerated,
    Value<String?>? notes,
    Value<DateTime>? createdAt,
  }) {
    return StockBatchesCompanion(
      id: id ?? this.id,
      sourceName: sourceName ?? this.sourceName,
      initialRobux: initialRobux ?? this.initialRobux,
      remainingRobux: remainingRobux ?? this.remainingRobux,
      soldRobux: soldRobux ?? this.soldRobux,
      personalUsedRobux: personalUsedRobux ?? this.personalUsedRobux,
      buyRate: buyRate ?? this.buyRate,
      totalCost: totalCost ?? this.totalCost,
      fundingSource: fundingSource ?? this.fundingSource,
      personalAmount: personalAmount ?? this.personalAmount,
      loanAmount: loanAmount ?? this.loanAmount,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      loanDate: loanDate ?? this.loanDate,
      dueDate: dueDate ?? this.dueDate,
      isLoanPaid: isLoanPaid ?? this.isLoanPaid,
      isRemainderInput: isRemainderInput ?? this.isRemainderInput,
      revenueGenerated: revenueGenerated ?? this.revenueGenerated,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sourceName.present) {
      map['source_name'] = Variable<String>(sourceName.value);
    }
    if (initialRobux.present) {
      map['initial_robux'] = Variable<int>(initialRobux.value);
    }
    if (remainingRobux.present) {
      map['remaining_robux'] = Variable<int>(remainingRobux.value);
    }
    if (soldRobux.present) {
      map['sold_robux'] = Variable<int>(soldRobux.value);
    }
    if (personalUsedRobux.present) {
      map['personal_used_robux'] = Variable<int>(personalUsedRobux.value);
    }
    if (buyRate.present) {
      map['buy_rate'] = Variable<double>(buyRate.value);
    }
    if (totalCost.present) {
      map['total_cost'] = Variable<int>(totalCost.value);
    }
    if (fundingSource.present) {
      map['funding_source'] = Variable<String>(fundingSource.value);
    }
    if (personalAmount.present) {
      map['personal_amount'] = Variable<int>(personalAmount.value);
    }
    if (loanAmount.present) {
      map['loan_amount'] = Variable<int>(loanAmount.value);
    }
    if (purchaseDate.present) {
      map['purchase_date'] = Variable<DateTime>(purchaseDate.value);
    }
    if (loanDate.present) {
      map['loan_date'] = Variable<DateTime>(loanDate.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<DateTime>(dueDate.value);
    }
    if (isLoanPaid.present) {
      map['is_loan_paid'] = Variable<bool>(isLoanPaid.value);
    }
    if (isRemainderInput.present) {
      map['is_remainder_input'] = Variable<bool>(isRemainderInput.value);
    }
    if (revenueGenerated.present) {
      map['revenue_generated'] = Variable<int>(revenueGenerated.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StockBatchesCompanion(')
          ..write('id: $id, ')
          ..write('sourceName: $sourceName, ')
          ..write('initialRobux: $initialRobux, ')
          ..write('remainingRobux: $remainingRobux, ')
          ..write('soldRobux: $soldRobux, ')
          ..write('personalUsedRobux: $personalUsedRobux, ')
          ..write('buyRate: $buyRate, ')
          ..write('totalCost: $totalCost, ')
          ..write('fundingSource: $fundingSource, ')
          ..write('personalAmount: $personalAmount, ')
          ..write('loanAmount: $loanAmount, ')
          ..write('purchaseDate: $purchaseDate, ')
          ..write('loanDate: $loanDate, ')
          ..write('dueDate: $dueDate, ')
          ..write('isLoanPaid: $isLoanPaid, ')
          ..write('isRemainderInput: $isRemainderInput, ')
          ..write('revenueGenerated: $revenueGenerated, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $PersonalUsagesTable extends PersonalUsages
    with TableInfo<$PersonalUsagesTable, PersonalUsage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PersonalUsagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _robuxAmountMeta = const VerificationMeta(
    'robuxAmount',
  );
  @override
  late final GeneratedColumn<int> robuxAmount = GeneratedColumn<int>(
    'robux_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _purposeMeta = const VerificationMeta(
    'purpose',
  );
  @override
  late final GeneratedColumn<String> purpose = GeneratedColumn<String>(
    'purpose',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usageDateMeta = const VerificationMeta(
    'usageDate',
  );
  @override
  late final GeneratedColumn<DateTime> usageDate = GeneratedColumn<DateTime>(
    'usage_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _batchIdMeta = const VerificationMeta(
    'batchId',
  );
  @override
  late final GeneratedColumn<int> batchId = GeneratedColumn<int>(
    'batch_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    robuxAmount,
    purpose,
    usageDate,
    batchId,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'personal_usages';
  @override
  VerificationContext validateIntegrity(
    Insertable<PersonalUsage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('robux_amount')) {
      context.handle(
        _robuxAmountMeta,
        robuxAmount.isAcceptableOrUnknown(
          data['robux_amount']!,
          _robuxAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_robuxAmountMeta);
    }
    if (data.containsKey('purpose')) {
      context.handle(
        _purposeMeta,
        purpose.isAcceptableOrUnknown(data['purpose']!, _purposeMeta),
      );
    } else if (isInserting) {
      context.missing(_purposeMeta);
    }
    if (data.containsKey('usage_date')) {
      context.handle(
        _usageDateMeta,
        usageDate.isAcceptableOrUnknown(data['usage_date']!, _usageDateMeta),
      );
    } else if (isInserting) {
      context.missing(_usageDateMeta);
    }
    if (data.containsKey('batch_id')) {
      context.handle(
        _batchIdMeta,
        batchId.isAcceptableOrUnknown(data['batch_id']!, _batchIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PersonalUsage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PersonalUsage(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      robuxAmount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}robux_amount'],
          )!,
      purpose:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}purpose'],
          )!,
      usageDate:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}usage_date'],
          )!,
      batchId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}batch_id'],
      ),
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
    );
  }

  @override
  $PersonalUsagesTable createAlias(String alias) {
    return $PersonalUsagesTable(attachedDatabase, alias);
  }
}

class PersonalUsage extends DataClass implements Insertable<PersonalUsage> {
  final int id;
  final int robuxAmount;
  final String purpose;
  final DateTime usageDate;
  final int? batchId;
  final DateTime createdAt;
  const PersonalUsage({
    required this.id,
    required this.robuxAmount,
    required this.purpose,
    required this.usageDate,
    this.batchId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['robux_amount'] = Variable<int>(robuxAmount);
    map['purpose'] = Variable<String>(purpose);
    map['usage_date'] = Variable<DateTime>(usageDate);
    if (!nullToAbsent || batchId != null) {
      map['batch_id'] = Variable<int>(batchId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PersonalUsagesCompanion toCompanion(bool nullToAbsent) {
    return PersonalUsagesCompanion(
      id: Value(id),
      robuxAmount: Value(robuxAmount),
      purpose: Value(purpose),
      usageDate: Value(usageDate),
      batchId:
          batchId == null && nullToAbsent
              ? const Value.absent()
              : Value(batchId),
      createdAt: Value(createdAt),
    );
  }

  factory PersonalUsage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PersonalUsage(
      id: serializer.fromJson<int>(json['id']),
      robuxAmount: serializer.fromJson<int>(json['robuxAmount']),
      purpose: serializer.fromJson<String>(json['purpose']),
      usageDate: serializer.fromJson<DateTime>(json['usageDate']),
      batchId: serializer.fromJson<int?>(json['batchId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'robuxAmount': serializer.toJson<int>(robuxAmount),
      'purpose': serializer.toJson<String>(purpose),
      'usageDate': serializer.toJson<DateTime>(usageDate),
      'batchId': serializer.toJson<int?>(batchId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PersonalUsage copyWith({
    int? id,
    int? robuxAmount,
    String? purpose,
    DateTime? usageDate,
    Value<int?> batchId = const Value.absent(),
    DateTime? createdAt,
  }) => PersonalUsage(
    id: id ?? this.id,
    robuxAmount: robuxAmount ?? this.robuxAmount,
    purpose: purpose ?? this.purpose,
    usageDate: usageDate ?? this.usageDate,
    batchId: batchId.present ? batchId.value : this.batchId,
    createdAt: createdAt ?? this.createdAt,
  );
  PersonalUsage copyWithCompanion(PersonalUsagesCompanion data) {
    return PersonalUsage(
      id: data.id.present ? data.id.value : this.id,
      robuxAmount:
          data.robuxAmount.present ? data.robuxAmount.value : this.robuxAmount,
      purpose: data.purpose.present ? data.purpose.value : this.purpose,
      usageDate: data.usageDate.present ? data.usageDate.value : this.usageDate,
      batchId: data.batchId.present ? data.batchId.value : this.batchId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PersonalUsage(')
          ..write('id: $id, ')
          ..write('robuxAmount: $robuxAmount, ')
          ..write('purpose: $purpose, ')
          ..write('usageDate: $usageDate, ')
          ..write('batchId: $batchId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, robuxAmount, purpose, usageDate, batchId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PersonalUsage &&
          other.id == this.id &&
          other.robuxAmount == this.robuxAmount &&
          other.purpose == this.purpose &&
          other.usageDate == this.usageDate &&
          other.batchId == this.batchId &&
          other.createdAt == this.createdAt);
}

class PersonalUsagesCompanion extends UpdateCompanion<PersonalUsage> {
  final Value<int> id;
  final Value<int> robuxAmount;
  final Value<String> purpose;
  final Value<DateTime> usageDate;
  final Value<int?> batchId;
  final Value<DateTime> createdAt;
  const PersonalUsagesCompanion({
    this.id = const Value.absent(),
    this.robuxAmount = const Value.absent(),
    this.purpose = const Value.absent(),
    this.usageDate = const Value.absent(),
    this.batchId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  PersonalUsagesCompanion.insert({
    this.id = const Value.absent(),
    required int robuxAmount,
    required String purpose,
    required DateTime usageDate,
    this.batchId = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : robuxAmount = Value(robuxAmount),
       purpose = Value(purpose),
       usageDate = Value(usageDate);
  static Insertable<PersonalUsage> custom({
    Expression<int>? id,
    Expression<int>? robuxAmount,
    Expression<String>? purpose,
    Expression<DateTime>? usageDate,
    Expression<int>? batchId,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (robuxAmount != null) 'robux_amount': robuxAmount,
      if (purpose != null) 'purpose': purpose,
      if (usageDate != null) 'usage_date': usageDate,
      if (batchId != null) 'batch_id': batchId,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  PersonalUsagesCompanion copyWith({
    Value<int>? id,
    Value<int>? robuxAmount,
    Value<String>? purpose,
    Value<DateTime>? usageDate,
    Value<int?>? batchId,
    Value<DateTime>? createdAt,
  }) {
    return PersonalUsagesCompanion(
      id: id ?? this.id,
      robuxAmount: robuxAmount ?? this.robuxAmount,
      purpose: purpose ?? this.purpose,
      usageDate: usageDate ?? this.usageDate,
      batchId: batchId ?? this.batchId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (robuxAmount.present) {
      map['robux_amount'] = Variable<int>(robuxAmount.value);
    }
    if (purpose.present) {
      map['purpose'] = Variable<String>(purpose.value);
    }
    if (usageDate.present) {
      map['usage_date'] = Variable<DateTime>(usageDate.value);
    }
    if (batchId.present) {
      map['batch_id'] = Variable<int>(batchId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PersonalUsagesCompanion(')
          ..write('id: $id, ')
          ..write('robuxAmount: $robuxAmount, ')
          ..write('purpose: $purpose, ')
          ..write('usageDate: $usageDate, ')
          ..write('batchId: $batchId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SalesTransactionsTable extends SalesTransactions
    with TableInfo<$SalesTransactionsTable, SalesTransaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SalesTransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _saleTypeMeta = const VerificationMeta(
    'saleType',
  );
  @override
  late final GeneratedColumn<String> saleType = GeneratedColumn<String>(
    'sale_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productNameMeta = const VerificationMeta(
    'productName',
  );
  @override
  late final GeneratedColumn<String> productName = GeneratedColumn<String>(
    'product_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _robloxUsernameMeta = const VerificationMeta(
    'robloxUsername',
  );
  @override
  late final GeneratedColumn<String> robloxUsername = GeneratedColumn<String>(
    'roblox_username',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _robuxAmountMeta = const VerificationMeta(
    'robuxAmount',
  );
  @override
  late final GeneratedColumn<int> robuxAmount = GeneratedColumn<int>(
    'robux_amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationLabelMeta = const VerificationMeta(
    'durationLabel',
  );
  @override
  late final GeneratedColumn<String> durationLabel = GeneratedColumn<String>(
    'duration_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sellRateMeta = const VerificationMeta(
    'sellRate',
  );
  @override
  late final GeneratedColumn<double> sellRate = GeneratedColumn<double>(
    'sell_rate',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalPriceMeta = const VerificationMeta(
    'totalPrice',
  );
  @override
  late final GeneratedColumn<int> totalPrice = GeneratedColumn<int>(
    'total_price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _costAmountMeta = const VerificationMeta(
    'costAmount',
  );
  @override
  late final GeneratedColumn<int> costAmount = GeneratedColumn<int>(
    'cost_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _profitAmountMeta = const VerificationMeta(
    'profitAmount',
  );
  @override
  late final GeneratedColumn<int> profitAmount = GeneratedColumn<int>(
    'profit_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _saleDateMeta = const VerificationMeta(
    'saleDate',
  );
  @override
  late final GeneratedColumn<DateTime> saleDate = GeneratedColumn<DateTime>(
    'sale_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _customerWhatsappMeta = const VerificationMeta(
    'customerWhatsapp',
  );
  @override
  late final GeneratedColumn<String> customerWhatsapp = GeneratedColumn<String>(
    'customer_whatsapp',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expiryDateMeta = const VerificationMeta(
    'expiryDate',
  );
  @override
  late final GeneratedColumn<DateTime> expiryDate = GeneratedColumn<DateTime>(
    'expiry_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _paymentStatusMeta = const VerificationMeta(
    'paymentStatus',
  );
  @override
  late final GeneratedColumn<String> paymentStatus = GeneratedColumn<String>(
    'payment_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('paid'),
  );
  static const VerificationMeta _paidAmountMeta = const VerificationMeta(
    'paidAmount',
  );
  @override
  late final GeneratedColumn<int> paidAmount = GeneratedColumn<int>(
    'paid_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    saleType,
    productName,
    robloxUsername,
    robuxAmount,
    durationLabel,
    sellRate,
    totalPrice,
    costAmount,
    profitAmount,
    saleDate,
    notes,
    customerWhatsapp,
    expiryDate,
    paymentStatus,
    paidAmount,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sales_transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<SalesTransaction> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('sale_type')) {
      context.handle(
        _saleTypeMeta,
        saleType.isAcceptableOrUnknown(data['sale_type']!, _saleTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_saleTypeMeta);
    }
    if (data.containsKey('product_name')) {
      context.handle(
        _productNameMeta,
        productName.isAcceptableOrUnknown(
          data['product_name']!,
          _productNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_productNameMeta);
    }
    if (data.containsKey('roblox_username')) {
      context.handle(
        _robloxUsernameMeta,
        robloxUsername.isAcceptableOrUnknown(
          data['roblox_username']!,
          _robloxUsernameMeta,
        ),
      );
    }
    if (data.containsKey('robux_amount')) {
      context.handle(
        _robuxAmountMeta,
        robuxAmount.isAcceptableOrUnknown(
          data['robux_amount']!,
          _robuxAmountMeta,
        ),
      );
    }
    if (data.containsKey('duration_label')) {
      context.handle(
        _durationLabelMeta,
        durationLabel.isAcceptableOrUnknown(
          data['duration_label']!,
          _durationLabelMeta,
        ),
      );
    }
    if (data.containsKey('sell_rate')) {
      context.handle(
        _sellRateMeta,
        sellRate.isAcceptableOrUnknown(data['sell_rate']!, _sellRateMeta),
      );
    }
    if (data.containsKey('total_price')) {
      context.handle(
        _totalPriceMeta,
        totalPrice.isAcceptableOrUnknown(data['total_price']!, _totalPriceMeta),
      );
    } else if (isInserting) {
      context.missing(_totalPriceMeta);
    }
    if (data.containsKey('cost_amount')) {
      context.handle(
        _costAmountMeta,
        costAmount.isAcceptableOrUnknown(data['cost_amount']!, _costAmountMeta),
      );
    }
    if (data.containsKey('profit_amount')) {
      context.handle(
        _profitAmountMeta,
        profitAmount.isAcceptableOrUnknown(
          data['profit_amount']!,
          _profitAmountMeta,
        ),
      );
    }
    if (data.containsKey('sale_date')) {
      context.handle(
        _saleDateMeta,
        saleDate.isAcceptableOrUnknown(data['sale_date']!, _saleDateMeta),
      );
    } else if (isInserting) {
      context.missing(_saleDateMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('customer_whatsapp')) {
      context.handle(
        _customerWhatsappMeta,
        customerWhatsapp.isAcceptableOrUnknown(
          data['customer_whatsapp']!,
          _customerWhatsappMeta,
        ),
      );
    }
    if (data.containsKey('expiry_date')) {
      context.handle(
        _expiryDateMeta,
        expiryDate.isAcceptableOrUnknown(data['expiry_date']!, _expiryDateMeta),
      );
    }
    if (data.containsKey('payment_status')) {
      context.handle(
        _paymentStatusMeta,
        paymentStatus.isAcceptableOrUnknown(
          data['payment_status']!,
          _paymentStatusMeta,
        ),
      );
    }
    if (data.containsKey('paid_amount')) {
      context.handle(
        _paidAmountMeta,
        paidAmount.isAcceptableOrUnknown(data['paid_amount']!, _paidAmountMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SalesTransaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SalesTransaction(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      saleType:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}sale_type'],
          )!,
      productName:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}product_name'],
          )!,
      robloxUsername: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}roblox_username'],
      ),
      robuxAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}robux_amount'],
      ),
      durationLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}duration_label'],
      ),
      sellRate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sell_rate'],
      ),
      totalPrice:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}total_price'],
          )!,
      costAmount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}cost_amount'],
          )!,
      profitAmount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}profit_amount'],
          )!,
      saleDate:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}sale_date'],
          )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      customerWhatsapp: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_whatsapp'],
      ),
      expiryDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expiry_date'],
      ),
      paymentStatus:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}payment_status'],
          )!,
      paidAmount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}paid_amount'],
          )!,
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
    );
  }

  @override
  $SalesTransactionsTable createAlias(String alias) {
    return $SalesTransactionsTable(attachedDatabase, alias);
  }
}

class SalesTransaction extends DataClass
    implements Insertable<SalesTransaction> {
  final int id;

  /// 'robux' or 'premium_app'
  final String saleType;
  final String productName;
  final String? robloxUsername;
  final int? robuxAmount;
  final String? durationLabel;
  final double? sellRate;
  final int totalPrice;
  final int costAmount;
  final int profitAmount;
  final DateTime saleDate;
  final String? notes;
  final String? customerWhatsapp;
  final DateTime? expiryDate;

  /// 'paid' or 'unpaid'
  final String paymentStatus;
  final int paidAmount;
  final DateTime createdAt;
  const SalesTransaction({
    required this.id,
    required this.saleType,
    required this.productName,
    this.robloxUsername,
    this.robuxAmount,
    this.durationLabel,
    this.sellRate,
    required this.totalPrice,
    required this.costAmount,
    required this.profitAmount,
    required this.saleDate,
    this.notes,
    this.customerWhatsapp,
    this.expiryDate,
    required this.paymentStatus,
    required this.paidAmount,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['sale_type'] = Variable<String>(saleType);
    map['product_name'] = Variable<String>(productName);
    if (!nullToAbsent || robloxUsername != null) {
      map['roblox_username'] = Variable<String>(robloxUsername);
    }
    if (!nullToAbsent || robuxAmount != null) {
      map['robux_amount'] = Variable<int>(robuxAmount);
    }
    if (!nullToAbsent || durationLabel != null) {
      map['duration_label'] = Variable<String>(durationLabel);
    }
    if (!nullToAbsent || sellRate != null) {
      map['sell_rate'] = Variable<double>(sellRate);
    }
    map['total_price'] = Variable<int>(totalPrice);
    map['cost_amount'] = Variable<int>(costAmount);
    map['profit_amount'] = Variable<int>(profitAmount);
    map['sale_date'] = Variable<DateTime>(saleDate);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || customerWhatsapp != null) {
      map['customer_whatsapp'] = Variable<String>(customerWhatsapp);
    }
    if (!nullToAbsent || expiryDate != null) {
      map['expiry_date'] = Variable<DateTime>(expiryDate);
    }
    map['payment_status'] = Variable<String>(paymentStatus);
    map['paid_amount'] = Variable<int>(paidAmount);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SalesTransactionsCompanion toCompanion(bool nullToAbsent) {
    return SalesTransactionsCompanion(
      id: Value(id),
      saleType: Value(saleType),
      productName: Value(productName),
      robloxUsername:
          robloxUsername == null && nullToAbsent
              ? const Value.absent()
              : Value(robloxUsername),
      robuxAmount:
          robuxAmount == null && nullToAbsent
              ? const Value.absent()
              : Value(robuxAmount),
      durationLabel:
          durationLabel == null && nullToAbsent
              ? const Value.absent()
              : Value(durationLabel),
      sellRate:
          sellRate == null && nullToAbsent
              ? const Value.absent()
              : Value(sellRate),
      totalPrice: Value(totalPrice),
      costAmount: Value(costAmount),
      profitAmount: Value(profitAmount),
      saleDate: Value(saleDate),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      customerWhatsapp:
          customerWhatsapp == null && nullToAbsent
              ? const Value.absent()
              : Value(customerWhatsapp),
      expiryDate:
          expiryDate == null && nullToAbsent
              ? const Value.absent()
              : Value(expiryDate),
      paymentStatus: Value(paymentStatus),
      paidAmount: Value(paidAmount),
      createdAt: Value(createdAt),
    );
  }

  factory SalesTransaction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SalesTransaction(
      id: serializer.fromJson<int>(json['id']),
      saleType: serializer.fromJson<String>(json['saleType']),
      productName: serializer.fromJson<String>(json['productName']),
      robloxUsername: serializer.fromJson<String?>(json['robloxUsername']),
      robuxAmount: serializer.fromJson<int?>(json['robuxAmount']),
      durationLabel: serializer.fromJson<String?>(json['durationLabel']),
      sellRate: serializer.fromJson<double?>(json['sellRate']),
      totalPrice: serializer.fromJson<int>(json['totalPrice']),
      costAmount: serializer.fromJson<int>(json['costAmount']),
      profitAmount: serializer.fromJson<int>(json['profitAmount']),
      saleDate: serializer.fromJson<DateTime>(json['saleDate']),
      notes: serializer.fromJson<String?>(json['notes']),
      customerWhatsapp: serializer.fromJson<String?>(json['customerWhatsapp']),
      expiryDate: serializer.fromJson<DateTime?>(json['expiryDate']),
      paymentStatus: serializer.fromJson<String>(json['paymentStatus']),
      paidAmount: serializer.fromJson<int>(json['paidAmount']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'saleType': serializer.toJson<String>(saleType),
      'productName': serializer.toJson<String>(productName),
      'robloxUsername': serializer.toJson<String?>(robloxUsername),
      'robuxAmount': serializer.toJson<int?>(robuxAmount),
      'durationLabel': serializer.toJson<String?>(durationLabel),
      'sellRate': serializer.toJson<double?>(sellRate),
      'totalPrice': serializer.toJson<int>(totalPrice),
      'costAmount': serializer.toJson<int>(costAmount),
      'profitAmount': serializer.toJson<int>(profitAmount),
      'saleDate': serializer.toJson<DateTime>(saleDate),
      'notes': serializer.toJson<String?>(notes),
      'customerWhatsapp': serializer.toJson<String?>(customerWhatsapp),
      'expiryDate': serializer.toJson<DateTime?>(expiryDate),
      'paymentStatus': serializer.toJson<String>(paymentStatus),
      'paidAmount': serializer.toJson<int>(paidAmount),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SalesTransaction copyWith({
    int? id,
    String? saleType,
    String? productName,
    Value<String?> robloxUsername = const Value.absent(),
    Value<int?> robuxAmount = const Value.absent(),
    Value<String?> durationLabel = const Value.absent(),
    Value<double?> sellRate = const Value.absent(),
    int? totalPrice,
    int? costAmount,
    int? profitAmount,
    DateTime? saleDate,
    Value<String?> notes = const Value.absent(),
    Value<String?> customerWhatsapp = const Value.absent(),
    Value<DateTime?> expiryDate = const Value.absent(),
    String? paymentStatus,
    int? paidAmount,
    DateTime? createdAt,
  }) => SalesTransaction(
    id: id ?? this.id,
    saleType: saleType ?? this.saleType,
    productName: productName ?? this.productName,
    robloxUsername:
        robloxUsername.present ? robloxUsername.value : this.robloxUsername,
    robuxAmount: robuxAmount.present ? robuxAmount.value : this.robuxAmount,
    durationLabel:
        durationLabel.present ? durationLabel.value : this.durationLabel,
    sellRate: sellRate.present ? sellRate.value : this.sellRate,
    totalPrice: totalPrice ?? this.totalPrice,
    costAmount: costAmount ?? this.costAmount,
    profitAmount: profitAmount ?? this.profitAmount,
    saleDate: saleDate ?? this.saleDate,
    notes: notes.present ? notes.value : this.notes,
    customerWhatsapp:
        customerWhatsapp.present
            ? customerWhatsapp.value
            : this.customerWhatsapp,
    expiryDate: expiryDate.present ? expiryDate.value : this.expiryDate,
    paymentStatus: paymentStatus ?? this.paymentStatus,
    paidAmount: paidAmount ?? this.paidAmount,
    createdAt: createdAt ?? this.createdAt,
  );
  SalesTransaction copyWithCompanion(SalesTransactionsCompanion data) {
    return SalesTransaction(
      id: data.id.present ? data.id.value : this.id,
      saleType: data.saleType.present ? data.saleType.value : this.saleType,
      productName:
          data.productName.present ? data.productName.value : this.productName,
      robloxUsername:
          data.robloxUsername.present
              ? data.robloxUsername.value
              : this.robloxUsername,
      robuxAmount:
          data.robuxAmount.present ? data.robuxAmount.value : this.robuxAmount,
      durationLabel:
          data.durationLabel.present
              ? data.durationLabel.value
              : this.durationLabel,
      sellRate: data.sellRate.present ? data.sellRate.value : this.sellRate,
      totalPrice:
          data.totalPrice.present ? data.totalPrice.value : this.totalPrice,
      costAmount:
          data.costAmount.present ? data.costAmount.value : this.costAmount,
      profitAmount:
          data.profitAmount.present
              ? data.profitAmount.value
              : this.profitAmount,
      saleDate: data.saleDate.present ? data.saleDate.value : this.saleDate,
      notes: data.notes.present ? data.notes.value : this.notes,
      customerWhatsapp:
          data.customerWhatsapp.present
              ? data.customerWhatsapp.value
              : this.customerWhatsapp,
      expiryDate:
          data.expiryDate.present ? data.expiryDate.value : this.expiryDate,
      paymentStatus:
          data.paymentStatus.present
              ? data.paymentStatus.value
              : this.paymentStatus,
      paidAmount:
          data.paidAmount.present ? data.paidAmount.value : this.paidAmount,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SalesTransaction(')
          ..write('id: $id, ')
          ..write('saleType: $saleType, ')
          ..write('productName: $productName, ')
          ..write('robloxUsername: $robloxUsername, ')
          ..write('robuxAmount: $robuxAmount, ')
          ..write('durationLabel: $durationLabel, ')
          ..write('sellRate: $sellRate, ')
          ..write('totalPrice: $totalPrice, ')
          ..write('costAmount: $costAmount, ')
          ..write('profitAmount: $profitAmount, ')
          ..write('saleDate: $saleDate, ')
          ..write('notes: $notes, ')
          ..write('customerWhatsapp: $customerWhatsapp, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('paymentStatus: $paymentStatus, ')
          ..write('paidAmount: $paidAmount, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    saleType,
    productName,
    robloxUsername,
    robuxAmount,
    durationLabel,
    sellRate,
    totalPrice,
    costAmount,
    profitAmount,
    saleDate,
    notes,
    customerWhatsapp,
    expiryDate,
    paymentStatus,
    paidAmount,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SalesTransaction &&
          other.id == this.id &&
          other.saleType == this.saleType &&
          other.productName == this.productName &&
          other.robloxUsername == this.robloxUsername &&
          other.robuxAmount == this.robuxAmount &&
          other.durationLabel == this.durationLabel &&
          other.sellRate == this.sellRate &&
          other.totalPrice == this.totalPrice &&
          other.costAmount == this.costAmount &&
          other.profitAmount == this.profitAmount &&
          other.saleDate == this.saleDate &&
          other.notes == this.notes &&
          other.customerWhatsapp == this.customerWhatsapp &&
          other.expiryDate == this.expiryDate &&
          other.paymentStatus == this.paymentStatus &&
          other.paidAmount == this.paidAmount &&
          other.createdAt == this.createdAt);
}

class SalesTransactionsCompanion extends UpdateCompanion<SalesTransaction> {
  final Value<int> id;
  final Value<String> saleType;
  final Value<String> productName;
  final Value<String?> robloxUsername;
  final Value<int?> robuxAmount;
  final Value<String?> durationLabel;
  final Value<double?> sellRate;
  final Value<int> totalPrice;
  final Value<int> costAmount;
  final Value<int> profitAmount;
  final Value<DateTime> saleDate;
  final Value<String?> notes;
  final Value<String?> customerWhatsapp;
  final Value<DateTime?> expiryDate;
  final Value<String> paymentStatus;
  final Value<int> paidAmount;
  final Value<DateTime> createdAt;
  const SalesTransactionsCompanion({
    this.id = const Value.absent(),
    this.saleType = const Value.absent(),
    this.productName = const Value.absent(),
    this.robloxUsername = const Value.absent(),
    this.robuxAmount = const Value.absent(),
    this.durationLabel = const Value.absent(),
    this.sellRate = const Value.absent(),
    this.totalPrice = const Value.absent(),
    this.costAmount = const Value.absent(),
    this.profitAmount = const Value.absent(),
    this.saleDate = const Value.absent(),
    this.notes = const Value.absent(),
    this.customerWhatsapp = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.paymentStatus = const Value.absent(),
    this.paidAmount = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  SalesTransactionsCompanion.insert({
    this.id = const Value.absent(),
    required String saleType,
    required String productName,
    this.robloxUsername = const Value.absent(),
    this.robuxAmount = const Value.absent(),
    this.durationLabel = const Value.absent(),
    this.sellRate = const Value.absent(),
    required int totalPrice,
    this.costAmount = const Value.absent(),
    this.profitAmount = const Value.absent(),
    required DateTime saleDate,
    this.notes = const Value.absent(),
    this.customerWhatsapp = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.paymentStatus = const Value.absent(),
    this.paidAmount = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : saleType = Value(saleType),
       productName = Value(productName),
       totalPrice = Value(totalPrice),
       saleDate = Value(saleDate);
  static Insertable<SalesTransaction> custom({
    Expression<int>? id,
    Expression<String>? saleType,
    Expression<String>? productName,
    Expression<String>? robloxUsername,
    Expression<int>? robuxAmount,
    Expression<String>? durationLabel,
    Expression<double>? sellRate,
    Expression<int>? totalPrice,
    Expression<int>? costAmount,
    Expression<int>? profitAmount,
    Expression<DateTime>? saleDate,
    Expression<String>? notes,
    Expression<String>? customerWhatsapp,
    Expression<DateTime>? expiryDate,
    Expression<String>? paymentStatus,
    Expression<int>? paidAmount,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (saleType != null) 'sale_type': saleType,
      if (productName != null) 'product_name': productName,
      if (robloxUsername != null) 'roblox_username': robloxUsername,
      if (robuxAmount != null) 'robux_amount': robuxAmount,
      if (durationLabel != null) 'duration_label': durationLabel,
      if (sellRate != null) 'sell_rate': sellRate,
      if (totalPrice != null) 'total_price': totalPrice,
      if (costAmount != null) 'cost_amount': costAmount,
      if (profitAmount != null) 'profit_amount': profitAmount,
      if (saleDate != null) 'sale_date': saleDate,
      if (notes != null) 'notes': notes,
      if (customerWhatsapp != null) 'customer_whatsapp': customerWhatsapp,
      if (expiryDate != null) 'expiry_date': expiryDate,
      if (paymentStatus != null) 'payment_status': paymentStatus,
      if (paidAmount != null) 'paid_amount': paidAmount,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  SalesTransactionsCompanion copyWith({
    Value<int>? id,
    Value<String>? saleType,
    Value<String>? productName,
    Value<String?>? robloxUsername,
    Value<int?>? robuxAmount,
    Value<String?>? durationLabel,
    Value<double?>? sellRate,
    Value<int>? totalPrice,
    Value<int>? costAmount,
    Value<int>? profitAmount,
    Value<DateTime>? saleDate,
    Value<String?>? notes,
    Value<String?>? customerWhatsapp,
    Value<DateTime?>? expiryDate,
    Value<String>? paymentStatus,
    Value<int>? paidAmount,
    Value<DateTime>? createdAt,
  }) {
    return SalesTransactionsCompanion(
      id: id ?? this.id,
      saleType: saleType ?? this.saleType,
      productName: productName ?? this.productName,
      robloxUsername: robloxUsername ?? this.robloxUsername,
      robuxAmount: robuxAmount ?? this.robuxAmount,
      durationLabel: durationLabel ?? this.durationLabel,
      sellRate: sellRate ?? this.sellRate,
      totalPrice: totalPrice ?? this.totalPrice,
      costAmount: costAmount ?? this.costAmount,
      profitAmount: profitAmount ?? this.profitAmount,
      saleDate: saleDate ?? this.saleDate,
      notes: notes ?? this.notes,
      customerWhatsapp: customerWhatsapp ?? this.customerWhatsapp,
      expiryDate: expiryDate ?? this.expiryDate,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paidAmount: paidAmount ?? this.paidAmount,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (saleType.present) {
      map['sale_type'] = Variable<String>(saleType.value);
    }
    if (productName.present) {
      map['product_name'] = Variable<String>(productName.value);
    }
    if (robloxUsername.present) {
      map['roblox_username'] = Variable<String>(robloxUsername.value);
    }
    if (robuxAmount.present) {
      map['robux_amount'] = Variable<int>(robuxAmount.value);
    }
    if (durationLabel.present) {
      map['duration_label'] = Variable<String>(durationLabel.value);
    }
    if (sellRate.present) {
      map['sell_rate'] = Variable<double>(sellRate.value);
    }
    if (totalPrice.present) {
      map['total_price'] = Variable<int>(totalPrice.value);
    }
    if (costAmount.present) {
      map['cost_amount'] = Variable<int>(costAmount.value);
    }
    if (profitAmount.present) {
      map['profit_amount'] = Variable<int>(profitAmount.value);
    }
    if (saleDate.present) {
      map['sale_date'] = Variable<DateTime>(saleDate.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (customerWhatsapp.present) {
      map['customer_whatsapp'] = Variable<String>(customerWhatsapp.value);
    }
    if (expiryDate.present) {
      map['expiry_date'] = Variable<DateTime>(expiryDate.value);
    }
    if (paymentStatus.present) {
      map['payment_status'] = Variable<String>(paymentStatus.value);
    }
    if (paidAmount.present) {
      map['paid_amount'] = Variable<int>(paidAmount.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SalesTransactionsCompanion(')
          ..write('id: $id, ')
          ..write('saleType: $saleType, ')
          ..write('productName: $productName, ')
          ..write('robloxUsername: $robloxUsername, ')
          ..write('robuxAmount: $robuxAmount, ')
          ..write('durationLabel: $durationLabel, ')
          ..write('sellRate: $sellRate, ')
          ..write('totalPrice: $totalPrice, ')
          ..write('costAmount: $costAmount, ')
          ..write('profitAmount: $profitAmount, ')
          ..write('saleDate: $saleDate, ')
          ..write('notes: $notes, ')
          ..write('customerWhatsapp: $customerWhatsapp, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('paymentStatus: $paymentStatus, ')
          ..write('paidAmount: $paidAmount, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $WebOrdersTable extends WebOrders
    with TableInfo<$WebOrdersTable, WebOrder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WebOrdersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _orderCodeMeta = const VerificationMeta(
    'orderCode',
  );
  @override
  late final GeneratedColumn<String> orderCode = GeneratedColumn<String>(
    'order_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerNameMeta = const VerificationMeta(
    'customerName',
  );
  @override
  late final GeneratedColumn<String> customerName = GeneratedColumn<String>(
    'customer_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _whatsappNumberMeta = const VerificationMeta(
    'whatsappNumber',
  );
  @override
  late final GeneratedColumn<String> whatsappNumber = GeneratedColumn<String>(
    'whatsapp_number',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderTypeMeta = const VerificationMeta(
    'orderType',
  );
  @override
  late final GeneratedColumn<String> orderType = GeneratedColumn<String>(
    'order_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productNameMeta = const VerificationMeta(
    'productName',
  );
  @override
  late final GeneratedColumn<String> productName = GeneratedColumn<String>(
    'product_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _robuxAmountMeta = const VerificationMeta(
    'robuxAmount',
  );
  @override
  late final GeneratedColumn<int> robuxAmount = GeneratedColumn<int>(
    'robux_amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalPriceMeta = const VerificationMeta(
    'totalPrice',
  );
  @override
  late final GeneratedColumn<int> totalPrice = GeneratedColumn<int>(
    'total_price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _orderedAtMeta = const VerificationMeta(
    'orderedAt',
  );
  @override
  late final GeneratedColumn<DateTime> orderedAt = GeneratedColumn<DateTime>(
    'ordered_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    orderCode,
    customerName,
    whatsappNumber,
    orderType,
    productName,
    robuxAmount,
    totalPrice,
    status,
    orderedAt,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'web_orders';
  @override
  VerificationContext validateIntegrity(
    Insertable<WebOrder> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('order_code')) {
      context.handle(
        _orderCodeMeta,
        orderCode.isAcceptableOrUnknown(data['order_code']!, _orderCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_orderCodeMeta);
    }
    if (data.containsKey('customer_name')) {
      context.handle(
        _customerNameMeta,
        customerName.isAcceptableOrUnknown(
          data['customer_name']!,
          _customerNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_customerNameMeta);
    }
    if (data.containsKey('whatsapp_number')) {
      context.handle(
        _whatsappNumberMeta,
        whatsappNumber.isAcceptableOrUnknown(
          data['whatsapp_number']!,
          _whatsappNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_whatsappNumberMeta);
    }
    if (data.containsKey('order_type')) {
      context.handle(
        _orderTypeMeta,
        orderType.isAcceptableOrUnknown(data['order_type']!, _orderTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_orderTypeMeta);
    }
    if (data.containsKey('product_name')) {
      context.handle(
        _productNameMeta,
        productName.isAcceptableOrUnknown(
          data['product_name']!,
          _productNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_productNameMeta);
    }
    if (data.containsKey('robux_amount')) {
      context.handle(
        _robuxAmountMeta,
        robuxAmount.isAcceptableOrUnknown(
          data['robux_amount']!,
          _robuxAmountMeta,
        ),
      );
    }
    if (data.containsKey('total_price')) {
      context.handle(
        _totalPriceMeta,
        totalPrice.isAcceptableOrUnknown(data['total_price']!, _totalPriceMeta),
      );
    } else if (isInserting) {
      context.missing(_totalPriceMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('ordered_at')) {
      context.handle(
        _orderedAtMeta,
        orderedAt.isAcceptableOrUnknown(data['ordered_at']!, _orderedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_orderedAtMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WebOrder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WebOrder(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      orderCode:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}order_code'],
          )!,
      customerName:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}customer_name'],
          )!,
      whatsappNumber:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}whatsapp_number'],
          )!,
      orderType:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}order_type'],
          )!,
      productName:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}product_name'],
          )!,
      robuxAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}robux_amount'],
      ),
      totalPrice:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}total_price'],
          )!,
      status:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}status'],
          )!,
      orderedAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}ordered_at'],
          )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $WebOrdersTable createAlias(String alias) {
    return $WebOrdersTable(attachedDatabase, alias);
  }
}

class WebOrder extends DataClass implements Insertable<WebOrder> {
  final int id;
  final String orderCode;
  final String customerName;
  final String whatsappNumber;

  /// 'robux' or 'premium_app'
  final String orderType;
  final String productName;
  final int? robuxAmount;
  final int totalPrice;

  /// 'pending', 'completed', or 'cancelled'
  final String status;
  final DateTime orderedAt;
  final String? notes;
  const WebOrder({
    required this.id,
    required this.orderCode,
    required this.customerName,
    required this.whatsappNumber,
    required this.orderType,
    required this.productName,
    this.robuxAmount,
    required this.totalPrice,
    required this.status,
    required this.orderedAt,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['order_code'] = Variable<String>(orderCode);
    map['customer_name'] = Variable<String>(customerName);
    map['whatsapp_number'] = Variable<String>(whatsappNumber);
    map['order_type'] = Variable<String>(orderType);
    map['product_name'] = Variable<String>(productName);
    if (!nullToAbsent || robuxAmount != null) {
      map['robux_amount'] = Variable<int>(robuxAmount);
    }
    map['total_price'] = Variable<int>(totalPrice);
    map['status'] = Variable<String>(status);
    map['ordered_at'] = Variable<DateTime>(orderedAt);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  WebOrdersCompanion toCompanion(bool nullToAbsent) {
    return WebOrdersCompanion(
      id: Value(id),
      orderCode: Value(orderCode),
      customerName: Value(customerName),
      whatsappNumber: Value(whatsappNumber),
      orderType: Value(orderType),
      productName: Value(productName),
      robuxAmount:
          robuxAmount == null && nullToAbsent
              ? const Value.absent()
              : Value(robuxAmount),
      totalPrice: Value(totalPrice),
      status: Value(status),
      orderedAt: Value(orderedAt),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
    );
  }

  factory WebOrder.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WebOrder(
      id: serializer.fromJson<int>(json['id']),
      orderCode: serializer.fromJson<String>(json['orderCode']),
      customerName: serializer.fromJson<String>(json['customerName']),
      whatsappNumber: serializer.fromJson<String>(json['whatsappNumber']),
      orderType: serializer.fromJson<String>(json['orderType']),
      productName: serializer.fromJson<String>(json['productName']),
      robuxAmount: serializer.fromJson<int?>(json['robuxAmount']),
      totalPrice: serializer.fromJson<int>(json['totalPrice']),
      status: serializer.fromJson<String>(json['status']),
      orderedAt: serializer.fromJson<DateTime>(json['orderedAt']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'orderCode': serializer.toJson<String>(orderCode),
      'customerName': serializer.toJson<String>(customerName),
      'whatsappNumber': serializer.toJson<String>(whatsappNumber),
      'orderType': serializer.toJson<String>(orderType),
      'productName': serializer.toJson<String>(productName),
      'robuxAmount': serializer.toJson<int?>(robuxAmount),
      'totalPrice': serializer.toJson<int>(totalPrice),
      'status': serializer.toJson<String>(status),
      'orderedAt': serializer.toJson<DateTime>(orderedAt),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  WebOrder copyWith({
    int? id,
    String? orderCode,
    String? customerName,
    String? whatsappNumber,
    String? orderType,
    String? productName,
    Value<int?> robuxAmount = const Value.absent(),
    int? totalPrice,
    String? status,
    DateTime? orderedAt,
    Value<String?> notes = const Value.absent(),
  }) => WebOrder(
    id: id ?? this.id,
    orderCode: orderCode ?? this.orderCode,
    customerName: customerName ?? this.customerName,
    whatsappNumber: whatsappNumber ?? this.whatsappNumber,
    orderType: orderType ?? this.orderType,
    productName: productName ?? this.productName,
    robuxAmount: robuxAmount.present ? robuxAmount.value : this.robuxAmount,
    totalPrice: totalPrice ?? this.totalPrice,
    status: status ?? this.status,
    orderedAt: orderedAt ?? this.orderedAt,
    notes: notes.present ? notes.value : this.notes,
  );
  WebOrder copyWithCompanion(WebOrdersCompanion data) {
    return WebOrder(
      id: data.id.present ? data.id.value : this.id,
      orderCode: data.orderCode.present ? data.orderCode.value : this.orderCode,
      customerName:
          data.customerName.present
              ? data.customerName.value
              : this.customerName,
      whatsappNumber:
          data.whatsappNumber.present
              ? data.whatsappNumber.value
              : this.whatsappNumber,
      orderType: data.orderType.present ? data.orderType.value : this.orderType,
      productName:
          data.productName.present ? data.productName.value : this.productName,
      robuxAmount:
          data.robuxAmount.present ? data.robuxAmount.value : this.robuxAmount,
      totalPrice:
          data.totalPrice.present ? data.totalPrice.value : this.totalPrice,
      status: data.status.present ? data.status.value : this.status,
      orderedAt: data.orderedAt.present ? data.orderedAt.value : this.orderedAt,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WebOrder(')
          ..write('id: $id, ')
          ..write('orderCode: $orderCode, ')
          ..write('customerName: $customerName, ')
          ..write('whatsappNumber: $whatsappNumber, ')
          ..write('orderType: $orderType, ')
          ..write('productName: $productName, ')
          ..write('robuxAmount: $robuxAmount, ')
          ..write('totalPrice: $totalPrice, ')
          ..write('status: $status, ')
          ..write('orderedAt: $orderedAt, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    orderCode,
    customerName,
    whatsappNumber,
    orderType,
    productName,
    robuxAmount,
    totalPrice,
    status,
    orderedAt,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WebOrder &&
          other.id == this.id &&
          other.orderCode == this.orderCode &&
          other.customerName == this.customerName &&
          other.whatsappNumber == this.whatsappNumber &&
          other.orderType == this.orderType &&
          other.productName == this.productName &&
          other.robuxAmount == this.robuxAmount &&
          other.totalPrice == this.totalPrice &&
          other.status == this.status &&
          other.orderedAt == this.orderedAt &&
          other.notes == this.notes);
}

class WebOrdersCompanion extends UpdateCompanion<WebOrder> {
  final Value<int> id;
  final Value<String> orderCode;
  final Value<String> customerName;
  final Value<String> whatsappNumber;
  final Value<String> orderType;
  final Value<String> productName;
  final Value<int?> robuxAmount;
  final Value<int> totalPrice;
  final Value<String> status;
  final Value<DateTime> orderedAt;
  final Value<String?> notes;
  const WebOrdersCompanion({
    this.id = const Value.absent(),
    this.orderCode = const Value.absent(),
    this.customerName = const Value.absent(),
    this.whatsappNumber = const Value.absent(),
    this.orderType = const Value.absent(),
    this.productName = const Value.absent(),
    this.robuxAmount = const Value.absent(),
    this.totalPrice = const Value.absent(),
    this.status = const Value.absent(),
    this.orderedAt = const Value.absent(),
    this.notes = const Value.absent(),
  });
  WebOrdersCompanion.insert({
    this.id = const Value.absent(),
    required String orderCode,
    required String customerName,
    required String whatsappNumber,
    required String orderType,
    required String productName,
    this.robuxAmount = const Value.absent(),
    required int totalPrice,
    this.status = const Value.absent(),
    required DateTime orderedAt,
    this.notes = const Value.absent(),
  }) : orderCode = Value(orderCode),
       customerName = Value(customerName),
       whatsappNumber = Value(whatsappNumber),
       orderType = Value(orderType),
       productName = Value(productName),
       totalPrice = Value(totalPrice),
       orderedAt = Value(orderedAt);
  static Insertable<WebOrder> custom({
    Expression<int>? id,
    Expression<String>? orderCode,
    Expression<String>? customerName,
    Expression<String>? whatsappNumber,
    Expression<String>? orderType,
    Expression<String>? productName,
    Expression<int>? robuxAmount,
    Expression<int>? totalPrice,
    Expression<String>? status,
    Expression<DateTime>? orderedAt,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (orderCode != null) 'order_code': orderCode,
      if (customerName != null) 'customer_name': customerName,
      if (whatsappNumber != null) 'whatsapp_number': whatsappNumber,
      if (orderType != null) 'order_type': orderType,
      if (productName != null) 'product_name': productName,
      if (robuxAmount != null) 'robux_amount': robuxAmount,
      if (totalPrice != null) 'total_price': totalPrice,
      if (status != null) 'status': status,
      if (orderedAt != null) 'ordered_at': orderedAt,
      if (notes != null) 'notes': notes,
    });
  }

  WebOrdersCompanion copyWith({
    Value<int>? id,
    Value<String>? orderCode,
    Value<String>? customerName,
    Value<String>? whatsappNumber,
    Value<String>? orderType,
    Value<String>? productName,
    Value<int?>? robuxAmount,
    Value<int>? totalPrice,
    Value<String>? status,
    Value<DateTime>? orderedAt,
    Value<String?>? notes,
  }) {
    return WebOrdersCompanion(
      id: id ?? this.id,
      orderCode: orderCode ?? this.orderCode,
      customerName: customerName ?? this.customerName,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      orderType: orderType ?? this.orderType,
      productName: productName ?? this.productName,
      robuxAmount: robuxAmount ?? this.robuxAmount,
      totalPrice: totalPrice ?? this.totalPrice,
      status: status ?? this.status,
      orderedAt: orderedAt ?? this.orderedAt,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (orderCode.present) {
      map['order_code'] = Variable<String>(orderCode.value);
    }
    if (customerName.present) {
      map['customer_name'] = Variable<String>(customerName.value);
    }
    if (whatsappNumber.present) {
      map['whatsapp_number'] = Variable<String>(whatsappNumber.value);
    }
    if (orderType.present) {
      map['order_type'] = Variable<String>(orderType.value);
    }
    if (productName.present) {
      map['product_name'] = Variable<String>(productName.value);
    }
    if (robuxAmount.present) {
      map['robux_amount'] = Variable<int>(robuxAmount.value);
    }
    if (totalPrice.present) {
      map['total_price'] = Variable<int>(totalPrice.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (orderedAt.present) {
      map['ordered_at'] = Variable<DateTime>(orderedAt.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WebOrdersCompanion(')
          ..write('id: $id, ')
          ..write('orderCode: $orderCode, ')
          ..write('customerName: $customerName, ')
          ..write('whatsappNumber: $whatsappNumber, ')
          ..write('orderType: $orderType, ')
          ..write('productName: $productName, ')
          ..write('robuxAmount: $robuxAmount, ')
          ..write('totalPrice: $totalPrice, ')
          ..write('status: $status, ')
          ..write('orderedAt: $orderedAt, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class $InvestorsTable extends Investors
    with TableInfo<$InvestorsTable, Investor> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvestorsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _capitalAmountMeta = const VerificationMeta(
    'capitalAmount',
  );
  @override
  late final GeneratedColumn<int> capitalAmount = GeneratedColumn<int>(
    'capital_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profitShareSchemeMeta = const VerificationMeta(
    'profitShareScheme',
  );
  @override
  late final GeneratedColumn<String> profitShareScheme =
      GeneratedColumn<String>(
        'profit_share_scheme',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _profitSharePercentMeta =
      const VerificationMeta('profitSharePercent');
  @override
  late final GeneratedColumn<double> profitSharePercent =
      GeneratedColumn<double>(
        'profit_share_percent',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _joinDateMeta = const VerificationMeta(
    'joinDate',
  );
  @override
  late final GeneratedColumn<DateTime> joinDate = GeneratedColumn<DateTime>(
    'join_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetReturnDateMeta = const VerificationMeta(
    'targetReturnDate',
  );
  @override
  late final GeneratedColumn<DateTime> targetReturnDate =
      GeneratedColumn<DateTime>(
        'target_return_date',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _isReturnedMeta = const VerificationMeta(
    'isReturned',
  );
  @override
  late final GeneratedColumn<bool> isReturned = GeneratedColumn<bool>(
    'is_returned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_returned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    capitalAmount,
    profitShareScheme,
    profitSharePercent,
    joinDate,
    targetReturnDate,
    isReturned,
    notes,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'investors';
  @override
  VerificationContext validateIntegrity(
    Insertable<Investor> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('capital_amount')) {
      context.handle(
        _capitalAmountMeta,
        capitalAmount.isAcceptableOrUnknown(
          data['capital_amount']!,
          _capitalAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_capitalAmountMeta);
    }
    if (data.containsKey('profit_share_scheme')) {
      context.handle(
        _profitShareSchemeMeta,
        profitShareScheme.isAcceptableOrUnknown(
          data['profit_share_scheme']!,
          _profitShareSchemeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_profitShareSchemeMeta);
    }
    if (data.containsKey('profit_share_percent')) {
      context.handle(
        _profitSharePercentMeta,
        profitSharePercent.isAcceptableOrUnknown(
          data['profit_share_percent']!,
          _profitSharePercentMeta,
        ),
      );
    }
    if (data.containsKey('join_date')) {
      context.handle(
        _joinDateMeta,
        joinDate.isAcceptableOrUnknown(data['join_date']!, _joinDateMeta),
      );
    } else if (isInserting) {
      context.missing(_joinDateMeta);
    }
    if (data.containsKey('target_return_date')) {
      context.handle(
        _targetReturnDateMeta,
        targetReturnDate.isAcceptableOrUnknown(
          data['target_return_date']!,
          _targetReturnDateMeta,
        ),
      );
    }
    if (data.containsKey('is_returned')) {
      context.handle(
        _isReturnedMeta,
        isReturned.isAcceptableOrUnknown(data['is_returned']!, _isReturnedMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Investor map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Investor(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      name:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}name'],
          )!,
      capitalAmount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}capital_amount'],
          )!,
      profitShareScheme:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}profit_share_scheme'],
          )!,
      profitSharePercent:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}profit_share_percent'],
          )!,
      joinDate:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}join_date'],
          )!,
      targetReturnDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}target_return_date'],
      ),
      isReturned:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}is_returned'],
          )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
    );
  }

  @override
  $InvestorsTable createAlias(String alias) {
    return $InvestorsTable(attachedDatabase, alias);
  }
}

class Investor extends DataClass implements Insertable<Investor> {
  final int id;
  final String name;
  final int capitalAmount;
  final String profitShareScheme;
  final double profitSharePercent;
  final DateTime joinDate;
  final DateTime? targetReturnDate;
  final bool isReturned;
  final String? notes;
  final DateTime createdAt;
  const Investor({
    required this.id,
    required this.name,
    required this.capitalAmount,
    required this.profitShareScheme,
    required this.profitSharePercent,
    required this.joinDate,
    this.targetReturnDate,
    required this.isReturned,
    this.notes,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['capital_amount'] = Variable<int>(capitalAmount);
    map['profit_share_scheme'] = Variable<String>(profitShareScheme);
    map['profit_share_percent'] = Variable<double>(profitSharePercent);
    map['join_date'] = Variable<DateTime>(joinDate);
    if (!nullToAbsent || targetReturnDate != null) {
      map['target_return_date'] = Variable<DateTime>(targetReturnDate);
    }
    map['is_returned'] = Variable<bool>(isReturned);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  InvestorsCompanion toCompanion(bool nullToAbsent) {
    return InvestorsCompanion(
      id: Value(id),
      name: Value(name),
      capitalAmount: Value(capitalAmount),
      profitShareScheme: Value(profitShareScheme),
      profitSharePercent: Value(profitSharePercent),
      joinDate: Value(joinDate),
      targetReturnDate:
          targetReturnDate == null && nullToAbsent
              ? const Value.absent()
              : Value(targetReturnDate),
      isReturned: Value(isReturned),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      createdAt: Value(createdAt),
    );
  }

  factory Investor.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Investor(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      capitalAmount: serializer.fromJson<int>(json['capitalAmount']),
      profitShareScheme: serializer.fromJson<String>(json['profitShareScheme']),
      profitSharePercent: serializer.fromJson<double>(
        json['profitSharePercent'],
      ),
      joinDate: serializer.fromJson<DateTime>(json['joinDate']),
      targetReturnDate: serializer.fromJson<DateTime?>(
        json['targetReturnDate'],
      ),
      isReturned: serializer.fromJson<bool>(json['isReturned']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'capitalAmount': serializer.toJson<int>(capitalAmount),
      'profitShareScheme': serializer.toJson<String>(profitShareScheme),
      'profitSharePercent': serializer.toJson<double>(profitSharePercent),
      'joinDate': serializer.toJson<DateTime>(joinDate),
      'targetReturnDate': serializer.toJson<DateTime?>(targetReturnDate),
      'isReturned': serializer.toJson<bool>(isReturned),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Investor copyWith({
    int? id,
    String? name,
    int? capitalAmount,
    String? profitShareScheme,
    double? profitSharePercent,
    DateTime? joinDate,
    Value<DateTime?> targetReturnDate = const Value.absent(),
    bool? isReturned,
    Value<String?> notes = const Value.absent(),
    DateTime? createdAt,
  }) => Investor(
    id: id ?? this.id,
    name: name ?? this.name,
    capitalAmount: capitalAmount ?? this.capitalAmount,
    profitShareScheme: profitShareScheme ?? this.profitShareScheme,
    profitSharePercent: profitSharePercent ?? this.profitSharePercent,
    joinDate: joinDate ?? this.joinDate,
    targetReturnDate:
        targetReturnDate.present
            ? targetReturnDate.value
            : this.targetReturnDate,
    isReturned: isReturned ?? this.isReturned,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
  );
  Investor copyWithCompanion(InvestorsCompanion data) {
    return Investor(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      capitalAmount:
          data.capitalAmount.present
              ? data.capitalAmount.value
              : this.capitalAmount,
      profitShareScheme:
          data.profitShareScheme.present
              ? data.profitShareScheme.value
              : this.profitShareScheme,
      profitSharePercent:
          data.profitSharePercent.present
              ? data.profitSharePercent.value
              : this.profitSharePercent,
      joinDate: data.joinDate.present ? data.joinDate.value : this.joinDate,
      targetReturnDate:
          data.targetReturnDate.present
              ? data.targetReturnDate.value
              : this.targetReturnDate,
      isReturned:
          data.isReturned.present ? data.isReturned.value : this.isReturned,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Investor(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('capitalAmount: $capitalAmount, ')
          ..write('profitShareScheme: $profitShareScheme, ')
          ..write('profitSharePercent: $profitSharePercent, ')
          ..write('joinDate: $joinDate, ')
          ..write('targetReturnDate: $targetReturnDate, ')
          ..write('isReturned: $isReturned, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    capitalAmount,
    profitShareScheme,
    profitSharePercent,
    joinDate,
    targetReturnDate,
    isReturned,
    notes,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Investor &&
          other.id == this.id &&
          other.name == this.name &&
          other.capitalAmount == this.capitalAmount &&
          other.profitShareScheme == this.profitShareScheme &&
          other.profitSharePercent == this.profitSharePercent &&
          other.joinDate == this.joinDate &&
          other.targetReturnDate == this.targetReturnDate &&
          other.isReturned == this.isReturned &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt);
}

class InvestorsCompanion extends UpdateCompanion<Investor> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> capitalAmount;
  final Value<String> profitShareScheme;
  final Value<double> profitSharePercent;
  final Value<DateTime> joinDate;
  final Value<DateTime?> targetReturnDate;
  final Value<bool> isReturned;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  const InvestorsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.capitalAmount = const Value.absent(),
    this.profitShareScheme = const Value.absent(),
    this.profitSharePercent = const Value.absent(),
    this.joinDate = const Value.absent(),
    this.targetReturnDate = const Value.absent(),
    this.isReturned = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  InvestorsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int capitalAmount,
    required String profitShareScheme,
    this.profitSharePercent = const Value.absent(),
    required DateTime joinDate,
    this.targetReturnDate = const Value.absent(),
    this.isReturned = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : name = Value(name),
       capitalAmount = Value(capitalAmount),
       profitShareScheme = Value(profitShareScheme),
       joinDate = Value(joinDate);
  static Insertable<Investor> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? capitalAmount,
    Expression<String>? profitShareScheme,
    Expression<double>? profitSharePercent,
    Expression<DateTime>? joinDate,
    Expression<DateTime>? targetReturnDate,
    Expression<bool>? isReturned,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (capitalAmount != null) 'capital_amount': capitalAmount,
      if (profitShareScheme != null) 'profit_share_scheme': profitShareScheme,
      if (profitSharePercent != null)
        'profit_share_percent': profitSharePercent,
      if (joinDate != null) 'join_date': joinDate,
      if (targetReturnDate != null) 'target_return_date': targetReturnDate,
      if (isReturned != null) 'is_returned': isReturned,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  InvestorsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? capitalAmount,
    Value<String>? profitShareScheme,
    Value<double>? profitSharePercent,
    Value<DateTime>? joinDate,
    Value<DateTime?>? targetReturnDate,
    Value<bool>? isReturned,
    Value<String?>? notes,
    Value<DateTime>? createdAt,
  }) {
    return InvestorsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      capitalAmount: capitalAmount ?? this.capitalAmount,
      profitShareScheme: profitShareScheme ?? this.profitShareScheme,
      profitSharePercent: profitSharePercent ?? this.profitSharePercent,
      joinDate: joinDate ?? this.joinDate,
      targetReturnDate: targetReturnDate ?? this.targetReturnDate,
      isReturned: isReturned ?? this.isReturned,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (capitalAmount.present) {
      map['capital_amount'] = Variable<int>(capitalAmount.value);
    }
    if (profitShareScheme.present) {
      map['profit_share_scheme'] = Variable<String>(profitShareScheme.value);
    }
    if (profitSharePercent.present) {
      map['profit_share_percent'] = Variable<double>(profitSharePercent.value);
    }
    if (joinDate.present) {
      map['join_date'] = Variable<DateTime>(joinDate.value);
    }
    if (targetReturnDate.present) {
      map['target_return_date'] = Variable<DateTime>(targetReturnDate.value);
    }
    if (isReturned.present) {
      map['is_returned'] = Variable<bool>(isReturned.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InvestorsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('capitalAmount: $capitalAmount, ')
          ..write('profitShareScheme: $profitShareScheme, ')
          ..write('profitSharePercent: $profitSharePercent, ')
          ..write('joinDate: $joinDate, ')
          ..write('targetReturnDate: $targetReturnDate, ')
          ..write('isReturned: $isReturned, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $InvestorPayoutsTable extends InvestorPayouts
    with TableInfo<$InvestorPayoutsTable, InvestorPayout> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvestorPayoutsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _investorIdMeta = const VerificationMeta(
    'investorId',
  );
  @override
  late final GeneratedColumn<int> investorId = GeneratedColumn<int>(
    'investor_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payoutDateMeta = const VerificationMeta(
    'payoutDate',
  );
  @override
  late final GeneratedColumn<DateTime> payoutDate = GeneratedColumn<DateTime>(
    'payout_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    investorId,
    amount,
    payoutDate,
    notes,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'investor_payouts';
  @override
  VerificationContext validateIntegrity(
    Insertable<InvestorPayout> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('investor_id')) {
      context.handle(
        _investorIdMeta,
        investorId.isAcceptableOrUnknown(data['investor_id']!, _investorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_investorIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('payout_date')) {
      context.handle(
        _payoutDateMeta,
        payoutDate.isAcceptableOrUnknown(data['payout_date']!, _payoutDateMeta),
      );
    } else if (isInserting) {
      context.missing(_payoutDateMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InvestorPayout map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InvestorPayout(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      investorId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}investor_id'],
          )!,
      amount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}amount'],
          )!,
      payoutDate:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}payout_date'],
          )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
    );
  }

  @override
  $InvestorPayoutsTable createAlias(String alias) {
    return $InvestorPayoutsTable(attachedDatabase, alias);
  }
}

class InvestorPayout extends DataClass implements Insertable<InvestorPayout> {
  final int id;
  final int investorId;
  final int amount;
  final DateTime payoutDate;
  final String? notes;
  final DateTime createdAt;
  const InvestorPayout({
    required this.id,
    required this.investorId,
    required this.amount,
    required this.payoutDate,
    this.notes,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['investor_id'] = Variable<int>(investorId);
    map['amount'] = Variable<int>(amount);
    map['payout_date'] = Variable<DateTime>(payoutDate);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  InvestorPayoutsCompanion toCompanion(bool nullToAbsent) {
    return InvestorPayoutsCompanion(
      id: Value(id),
      investorId: Value(investorId),
      amount: Value(amount),
      payoutDate: Value(payoutDate),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      createdAt: Value(createdAt),
    );
  }

  factory InvestorPayout.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InvestorPayout(
      id: serializer.fromJson<int>(json['id']),
      investorId: serializer.fromJson<int>(json['investorId']),
      amount: serializer.fromJson<int>(json['amount']),
      payoutDate: serializer.fromJson<DateTime>(json['payoutDate']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'investorId': serializer.toJson<int>(investorId),
      'amount': serializer.toJson<int>(amount),
      'payoutDate': serializer.toJson<DateTime>(payoutDate),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  InvestorPayout copyWith({
    int? id,
    int? investorId,
    int? amount,
    DateTime? payoutDate,
    Value<String?> notes = const Value.absent(),
    DateTime? createdAt,
  }) => InvestorPayout(
    id: id ?? this.id,
    investorId: investorId ?? this.investorId,
    amount: amount ?? this.amount,
    payoutDate: payoutDate ?? this.payoutDate,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
  );
  InvestorPayout copyWithCompanion(InvestorPayoutsCompanion data) {
    return InvestorPayout(
      id: data.id.present ? data.id.value : this.id,
      investorId:
          data.investorId.present ? data.investorId.value : this.investorId,
      amount: data.amount.present ? data.amount.value : this.amount,
      payoutDate:
          data.payoutDate.present ? data.payoutDate.value : this.payoutDate,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InvestorPayout(')
          ..write('id: $id, ')
          ..write('investorId: $investorId, ')
          ..write('amount: $amount, ')
          ..write('payoutDate: $payoutDate, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, investorId, amount, payoutDate, notes, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InvestorPayout &&
          other.id == this.id &&
          other.investorId == this.investorId &&
          other.amount == this.amount &&
          other.payoutDate == this.payoutDate &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt);
}

class InvestorPayoutsCompanion extends UpdateCompanion<InvestorPayout> {
  final Value<int> id;
  final Value<int> investorId;
  final Value<int> amount;
  final Value<DateTime> payoutDate;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  const InvestorPayoutsCompanion({
    this.id = const Value.absent(),
    this.investorId = const Value.absent(),
    this.amount = const Value.absent(),
    this.payoutDate = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  InvestorPayoutsCompanion.insert({
    this.id = const Value.absent(),
    required int investorId,
    required int amount,
    required DateTime payoutDate,
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : investorId = Value(investorId),
       amount = Value(amount),
       payoutDate = Value(payoutDate);
  static Insertable<InvestorPayout> custom({
    Expression<int>? id,
    Expression<int>? investorId,
    Expression<int>? amount,
    Expression<DateTime>? payoutDate,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (investorId != null) 'investor_id': investorId,
      if (amount != null) 'amount': amount,
      if (payoutDate != null) 'payout_date': payoutDate,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  InvestorPayoutsCompanion copyWith({
    Value<int>? id,
    Value<int>? investorId,
    Value<int>? amount,
    Value<DateTime>? payoutDate,
    Value<String?>? notes,
    Value<DateTime>? createdAt,
  }) {
    return InvestorPayoutsCompanion(
      id: id ?? this.id,
      investorId: investorId ?? this.investorId,
      amount: amount ?? this.amount,
      payoutDate: payoutDate ?? this.payoutDate,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (investorId.present) {
      map['investor_id'] = Variable<int>(investorId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (payoutDate.present) {
      map['payout_date'] = Variable<DateTime>(payoutDate.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InvestorPayoutsCompanion(')
          ..write('id: $id, ')
          ..write('investorId: $investorId, ')
          ..write('amount: $amount, ')
          ..write('payoutDate: $payoutDate, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $AppNotificationsTable extends AppNotifications
    with TableInfo<$AppNotificationsTable, AppNotification> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppNotificationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('system'),
  );
  static const VerificationMeta _isReadMeta = const VerificationMeta('isRead');
  @override
  late final GeneratedColumn<bool> isRead = GeneratedColumn<bool>(
    'is_read',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_read" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    body,
    category,
    isRead,
    payload,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_notifications';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppNotification> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('is_read')) {
      context.handle(
        _isReadMeta,
        isRead.isAcceptableOrUnknown(data['is_read']!, _isReadMeta),
      );
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppNotification map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppNotification(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      title:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}title'],
          )!,
      body:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}body'],
          )!,
      category:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}category'],
          )!,
      isRead:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}is_read'],
          )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      ),
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
    );
  }

  @override
  $AppNotificationsTable createAlias(String alias) {
    return $AppNotificationsTable(attachedDatabase, alias);
  }
}

class AppNotification extends DataClass implements Insertable<AppNotification> {
  final int id;
  final String title;
  final String body;

  /// 'update' | 'loan' | 'order' | 'system'
  final String category;
  final bool isRead;
  final String? payload;
  final DateTime createdAt;
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.isRead,
    this.payload,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    map['category'] = Variable<String>(category);
    map['is_read'] = Variable<bool>(isRead);
    if (!nullToAbsent || payload != null) {
      map['payload'] = Variable<String>(payload);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AppNotificationsCompanion toCompanion(bool nullToAbsent) {
    return AppNotificationsCompanion(
      id: Value(id),
      title: Value(title),
      body: Value(body),
      category: Value(category),
      isRead: Value(isRead),
      payload:
          payload == null && nullToAbsent
              ? const Value.absent()
              : Value(payload),
      createdAt: Value(createdAt),
    );
  }

  factory AppNotification.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppNotification(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      category: serializer.fromJson<String>(json['category']),
      isRead: serializer.fromJson<bool>(json['isRead']),
      payload: serializer.fromJson<String?>(json['payload']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'category': serializer.toJson<String>(category),
      'isRead': serializer.toJson<bool>(isRead),
      'payload': serializer.toJson<String?>(payload),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  AppNotification copyWith({
    int? id,
    String? title,
    String? body,
    String? category,
    bool? isRead,
    Value<String?> payload = const Value.absent(),
    DateTime? createdAt,
  }) => AppNotification(
    id: id ?? this.id,
    title: title ?? this.title,
    body: body ?? this.body,
    category: category ?? this.category,
    isRead: isRead ?? this.isRead,
    payload: payload.present ? payload.value : this.payload,
    createdAt: createdAt ?? this.createdAt,
  );
  AppNotification copyWithCompanion(AppNotificationsCompanion data) {
    return AppNotification(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      category: data.category.present ? data.category.value : this.category,
      isRead: data.isRead.present ? data.isRead.value : this.isRead,
      payload: data.payload.present ? data.payload.value : this.payload,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppNotification(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('category: $category, ')
          ..write('isRead: $isRead, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, title, body, category, isRead, payload, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppNotification &&
          other.id == this.id &&
          other.title == this.title &&
          other.body == this.body &&
          other.category == this.category &&
          other.isRead == this.isRead &&
          other.payload == this.payload &&
          other.createdAt == this.createdAt);
}

class AppNotificationsCompanion extends UpdateCompanion<AppNotification> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> body;
  final Value<String> category;
  final Value<bool> isRead;
  final Value<String?> payload;
  final Value<DateTime> createdAt;
  const AppNotificationsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.category = const Value.absent(),
    this.isRead = const Value.absent(),
    this.payload = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  AppNotificationsCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required String body,
    this.category = const Value.absent(),
    this.isRead = const Value.absent(),
    this.payload = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : title = Value(title),
       body = Value(body);
  static Insertable<AppNotification> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? body,
    Expression<String>? category,
    Expression<bool>? isRead,
    Expression<String>? payload,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (category != null) 'category': category,
      if (isRead != null) 'is_read': isRead,
      if (payload != null) 'payload': payload,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  AppNotificationsCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String>? body,
    Value<String>? category,
    Value<bool>? isRead,
    Value<String?>? payload,
    Value<DateTime>? createdAt,
  }) {
    return AppNotificationsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      category: category ?? this.category,
      isRead: isRead ?? this.isRead,
      payload: payload ?? this.payload,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (isRead.present) {
      map['is_read'] = Variable<bool>(isRead.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppNotificationsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('category: $category, ')
          ..write('isRead: $isRead, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $PremiumAppProductsTable extends PremiumAppProducts
    with TableInfo<$PremiumAppProductsTable, PremiumAppProduct> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PremiumAppProductsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _appNameMeta = const VerificationMeta(
    'appName',
  );
  @override
  late final GeneratedColumn<String> appName = GeneratedColumn<String>(
    'app_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationLabelMeta = const VerificationMeta(
    'durationLabel',
  );
  @override
  late final GeneratedColumn<String> durationLabel = GeneratedColumn<String>(
    'duration_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _buyPriceMeta = const VerificationMeta(
    'buyPrice',
  );
  @override
  late final GeneratedColumn<int> buyPrice = GeneratedColumn<int>(
    'buy_price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sellPriceMeta = const VerificationMeta(
    'sellPrice',
  );
  @override
  late final GeneratedColumn<int> sellPrice = GeneratedColumn<int>(
    'sell_price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    appName,
    durationLabel,
    buyPrice,
    sellPrice,
    notes,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'premium_app_products';
  @override
  VerificationContext validateIntegrity(
    Insertable<PremiumAppProduct> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('app_name')) {
      context.handle(
        _appNameMeta,
        appName.isAcceptableOrUnknown(data['app_name']!, _appNameMeta),
      );
    } else if (isInserting) {
      context.missing(_appNameMeta);
    }
    if (data.containsKey('duration_label')) {
      context.handle(
        _durationLabelMeta,
        durationLabel.isAcceptableOrUnknown(
          data['duration_label']!,
          _durationLabelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationLabelMeta);
    }
    if (data.containsKey('buy_price')) {
      context.handle(
        _buyPriceMeta,
        buyPrice.isAcceptableOrUnknown(data['buy_price']!, _buyPriceMeta),
      );
    } else if (isInserting) {
      context.missing(_buyPriceMeta);
    }
    if (data.containsKey('sell_price')) {
      context.handle(
        _sellPriceMeta,
        sellPrice.isAcceptableOrUnknown(data['sell_price']!, _sellPriceMeta),
      );
    } else if (isInserting) {
      context.missing(_sellPriceMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PremiumAppProduct map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PremiumAppProduct(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      appName:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}app_name'],
          )!,
      durationLabel:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}duration_label'],
          )!,
      buyPrice:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}buy_price'],
          )!,
      sellPrice:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}sell_price'],
          )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
    );
  }

  @override
  $PremiumAppProductsTable createAlias(String alias) {
    return $PremiumAppProductsTable(attachedDatabase, alias);
  }
}

class PremiumAppProduct extends DataClass
    implements Insertable<PremiumAppProduct> {
  final int id;
  final String appName;
  final String durationLabel;
  final int buyPrice;
  final int sellPrice;
  final String? notes;
  final DateTime createdAt;
  const PremiumAppProduct({
    required this.id,
    required this.appName,
    required this.durationLabel,
    required this.buyPrice,
    required this.sellPrice,
    this.notes,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['app_name'] = Variable<String>(appName);
    map['duration_label'] = Variable<String>(durationLabel);
    map['buy_price'] = Variable<int>(buyPrice);
    map['sell_price'] = Variable<int>(sellPrice);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PremiumAppProductsCompanion toCompanion(bool nullToAbsent) {
    return PremiumAppProductsCompanion(
      id: Value(id),
      appName: Value(appName),
      durationLabel: Value(durationLabel),
      buyPrice: Value(buyPrice),
      sellPrice: Value(sellPrice),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      createdAt: Value(createdAt),
    );
  }

  factory PremiumAppProduct.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PremiumAppProduct(
      id: serializer.fromJson<int>(json['id']),
      appName: serializer.fromJson<String>(json['appName']),
      durationLabel: serializer.fromJson<String>(json['durationLabel']),
      buyPrice: serializer.fromJson<int>(json['buyPrice']),
      sellPrice: serializer.fromJson<int>(json['sellPrice']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'appName': serializer.toJson<String>(appName),
      'durationLabel': serializer.toJson<String>(durationLabel),
      'buyPrice': serializer.toJson<int>(buyPrice),
      'sellPrice': serializer.toJson<int>(sellPrice),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PremiumAppProduct copyWith({
    int? id,
    String? appName,
    String? durationLabel,
    int? buyPrice,
    int? sellPrice,
    Value<String?> notes = const Value.absent(),
    DateTime? createdAt,
  }) => PremiumAppProduct(
    id: id ?? this.id,
    appName: appName ?? this.appName,
    durationLabel: durationLabel ?? this.durationLabel,
    buyPrice: buyPrice ?? this.buyPrice,
    sellPrice: sellPrice ?? this.sellPrice,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
  );
  PremiumAppProduct copyWithCompanion(PremiumAppProductsCompanion data) {
    return PremiumAppProduct(
      id: data.id.present ? data.id.value : this.id,
      appName: data.appName.present ? data.appName.value : this.appName,
      durationLabel:
          data.durationLabel.present
              ? data.durationLabel.value
              : this.durationLabel,
      buyPrice: data.buyPrice.present ? data.buyPrice.value : this.buyPrice,
      sellPrice: data.sellPrice.present ? data.sellPrice.value : this.sellPrice,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PremiumAppProduct(')
          ..write('id: $id, ')
          ..write('appName: $appName, ')
          ..write('durationLabel: $durationLabel, ')
          ..write('buyPrice: $buyPrice, ')
          ..write('sellPrice: $sellPrice, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    appName,
    durationLabel,
    buyPrice,
    sellPrice,
    notes,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PremiumAppProduct &&
          other.id == this.id &&
          other.appName == this.appName &&
          other.durationLabel == this.durationLabel &&
          other.buyPrice == this.buyPrice &&
          other.sellPrice == this.sellPrice &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt);
}

class PremiumAppProductsCompanion extends UpdateCompanion<PremiumAppProduct> {
  final Value<int> id;
  final Value<String> appName;
  final Value<String> durationLabel;
  final Value<int> buyPrice;
  final Value<int> sellPrice;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  const PremiumAppProductsCompanion({
    this.id = const Value.absent(),
    this.appName = const Value.absent(),
    this.durationLabel = const Value.absent(),
    this.buyPrice = const Value.absent(),
    this.sellPrice = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  PremiumAppProductsCompanion.insert({
    this.id = const Value.absent(),
    required String appName,
    required String durationLabel,
    required int buyPrice,
    required int sellPrice,
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : appName = Value(appName),
       durationLabel = Value(durationLabel),
       buyPrice = Value(buyPrice),
       sellPrice = Value(sellPrice);
  static Insertable<PremiumAppProduct> custom({
    Expression<int>? id,
    Expression<String>? appName,
    Expression<String>? durationLabel,
    Expression<int>? buyPrice,
    Expression<int>? sellPrice,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (appName != null) 'app_name': appName,
      if (durationLabel != null) 'duration_label': durationLabel,
      if (buyPrice != null) 'buy_price': buyPrice,
      if (sellPrice != null) 'sell_price': sellPrice,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  PremiumAppProductsCompanion copyWith({
    Value<int>? id,
    Value<String>? appName,
    Value<String>? durationLabel,
    Value<int>? buyPrice,
    Value<int>? sellPrice,
    Value<String?>? notes,
    Value<DateTime>? createdAt,
  }) {
    return PremiumAppProductsCompanion(
      id: id ?? this.id,
      appName: appName ?? this.appName,
      durationLabel: durationLabel ?? this.durationLabel,
      buyPrice: buyPrice ?? this.buyPrice,
      sellPrice: sellPrice ?? this.sellPrice,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (appName.present) {
      map['app_name'] = Variable<String>(appName.value);
    }
    if (durationLabel.present) {
      map['duration_label'] = Variable<String>(durationLabel.value);
    }
    if (buyPrice.present) {
      map['buy_price'] = Variable<int>(buyPrice.value);
    }
    if (sellPrice.present) {
      map['sell_price'] = Variable<int>(sellPrice.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PremiumAppProductsCompanion(')
          ..write('id: $id, ')
          ..write('appName: $appName, ')
          ..write('durationLabel: $durationLabel, ')
          ..write('buyPrice: $buyPrice, ')
          ..write('sellPrice: $sellPrice, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SaleBatchAllocationsTable extends SaleBatchAllocations
    with TableInfo<$SaleBatchAllocationsTable, SaleBatchAllocation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SaleBatchAllocationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _saleIdMeta = const VerificationMeta('saleId');
  @override
  late final GeneratedColumn<int> saleId = GeneratedColumn<int>(
    'sale_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _batchIdMeta = const VerificationMeta(
    'batchId',
  );
  @override
  late final GeneratedColumn<int> batchId = GeneratedColumn<int>(
    'batch_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _robuxDeductedMeta = const VerificationMeta(
    'robuxDeducted',
  );
  @override
  late final GeneratedColumn<int> robuxDeducted = GeneratedColumn<int>(
    'robux_deducted',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revenueAllocatedMeta = const VerificationMeta(
    'revenueAllocated',
  );
  @override
  late final GeneratedColumn<int> revenueAllocated = GeneratedColumn<int>(
    'revenue_allocated',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    saleId,
    batchId,
    robuxDeducted,
    revenueAllocated,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sale_batch_allocations';
  @override
  VerificationContext validateIntegrity(
    Insertable<SaleBatchAllocation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('sale_id')) {
      context.handle(
        _saleIdMeta,
        saleId.isAcceptableOrUnknown(data['sale_id']!, _saleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_saleIdMeta);
    }
    if (data.containsKey('batch_id')) {
      context.handle(
        _batchIdMeta,
        batchId.isAcceptableOrUnknown(data['batch_id']!, _batchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_batchIdMeta);
    }
    if (data.containsKey('robux_deducted')) {
      context.handle(
        _robuxDeductedMeta,
        robuxDeducted.isAcceptableOrUnknown(
          data['robux_deducted']!,
          _robuxDeductedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_robuxDeductedMeta);
    }
    if (data.containsKey('revenue_allocated')) {
      context.handle(
        _revenueAllocatedMeta,
        revenueAllocated.isAcceptableOrUnknown(
          data['revenue_allocated']!,
          _revenueAllocatedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SaleBatchAllocation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SaleBatchAllocation(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      saleId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}sale_id'],
          )!,
      batchId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}batch_id'],
          )!,
      robuxDeducted:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}robux_deducted'],
          )!,
      revenueAllocated:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}revenue_allocated'],
          )!,
    );
  }

  @override
  $SaleBatchAllocationsTable createAlias(String alias) {
    return $SaleBatchAllocationsTable(attachedDatabase, alias);
  }
}

class SaleBatchAllocation extends DataClass
    implements Insertable<SaleBatchAllocation> {
  final int id;
  final int saleId;
  final int batchId;
  final int robuxDeducted;
  final int revenueAllocated;
  const SaleBatchAllocation({
    required this.id,
    required this.saleId,
    required this.batchId,
    required this.robuxDeducted,
    required this.revenueAllocated,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['sale_id'] = Variable<int>(saleId);
    map['batch_id'] = Variable<int>(batchId);
    map['robux_deducted'] = Variable<int>(robuxDeducted);
    map['revenue_allocated'] = Variable<int>(revenueAllocated);
    return map;
  }

  SaleBatchAllocationsCompanion toCompanion(bool nullToAbsent) {
    return SaleBatchAllocationsCompanion(
      id: Value(id),
      saleId: Value(saleId),
      batchId: Value(batchId),
      robuxDeducted: Value(robuxDeducted),
      revenueAllocated: Value(revenueAllocated),
    );
  }

  factory SaleBatchAllocation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SaleBatchAllocation(
      id: serializer.fromJson<int>(json['id']),
      saleId: serializer.fromJson<int>(json['saleId']),
      batchId: serializer.fromJson<int>(json['batchId']),
      robuxDeducted: serializer.fromJson<int>(json['robuxDeducted']),
      revenueAllocated: serializer.fromJson<int>(json['revenueAllocated']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'saleId': serializer.toJson<int>(saleId),
      'batchId': serializer.toJson<int>(batchId),
      'robuxDeducted': serializer.toJson<int>(robuxDeducted),
      'revenueAllocated': serializer.toJson<int>(revenueAllocated),
    };
  }

  SaleBatchAllocation copyWith({
    int? id,
    int? saleId,
    int? batchId,
    int? robuxDeducted,
    int? revenueAllocated,
  }) => SaleBatchAllocation(
    id: id ?? this.id,
    saleId: saleId ?? this.saleId,
    batchId: batchId ?? this.batchId,
    robuxDeducted: robuxDeducted ?? this.robuxDeducted,
    revenueAllocated: revenueAllocated ?? this.revenueAllocated,
  );
  SaleBatchAllocation copyWithCompanion(SaleBatchAllocationsCompanion data) {
    return SaleBatchAllocation(
      id: data.id.present ? data.id.value : this.id,
      saleId: data.saleId.present ? data.saleId.value : this.saleId,
      batchId: data.batchId.present ? data.batchId.value : this.batchId,
      robuxDeducted:
          data.robuxDeducted.present
              ? data.robuxDeducted.value
              : this.robuxDeducted,
      revenueAllocated:
          data.revenueAllocated.present
              ? data.revenueAllocated.value
              : this.revenueAllocated,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SaleBatchAllocation(')
          ..write('id: $id, ')
          ..write('saleId: $saleId, ')
          ..write('batchId: $batchId, ')
          ..write('robuxDeducted: $robuxDeducted, ')
          ..write('revenueAllocated: $revenueAllocated')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, saleId, batchId, robuxDeducted, revenueAllocated);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SaleBatchAllocation &&
          other.id == this.id &&
          other.saleId == this.saleId &&
          other.batchId == this.batchId &&
          other.robuxDeducted == this.robuxDeducted &&
          other.revenueAllocated == this.revenueAllocated);
}

class SaleBatchAllocationsCompanion
    extends UpdateCompanion<SaleBatchAllocation> {
  final Value<int> id;
  final Value<int> saleId;
  final Value<int> batchId;
  final Value<int> robuxDeducted;
  final Value<int> revenueAllocated;
  const SaleBatchAllocationsCompanion({
    this.id = const Value.absent(),
    this.saleId = const Value.absent(),
    this.batchId = const Value.absent(),
    this.robuxDeducted = const Value.absent(),
    this.revenueAllocated = const Value.absent(),
  });
  SaleBatchAllocationsCompanion.insert({
    this.id = const Value.absent(),
    required int saleId,
    required int batchId,
    required int robuxDeducted,
    this.revenueAllocated = const Value.absent(),
  }) : saleId = Value(saleId),
       batchId = Value(batchId),
       robuxDeducted = Value(robuxDeducted);
  static Insertable<SaleBatchAllocation> custom({
    Expression<int>? id,
    Expression<int>? saleId,
    Expression<int>? batchId,
    Expression<int>? robuxDeducted,
    Expression<int>? revenueAllocated,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (saleId != null) 'sale_id': saleId,
      if (batchId != null) 'batch_id': batchId,
      if (robuxDeducted != null) 'robux_deducted': robuxDeducted,
      if (revenueAllocated != null) 'revenue_allocated': revenueAllocated,
    });
  }

  SaleBatchAllocationsCompanion copyWith({
    Value<int>? id,
    Value<int>? saleId,
    Value<int>? batchId,
    Value<int>? robuxDeducted,
    Value<int>? revenueAllocated,
  }) {
    return SaleBatchAllocationsCompanion(
      id: id ?? this.id,
      saleId: saleId ?? this.saleId,
      batchId: batchId ?? this.batchId,
      robuxDeducted: robuxDeducted ?? this.robuxDeducted,
      revenueAllocated: revenueAllocated ?? this.revenueAllocated,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (saleId.present) {
      map['sale_id'] = Variable<int>(saleId.value);
    }
    if (batchId.present) {
      map['batch_id'] = Variable<int>(batchId.value);
    }
    if (robuxDeducted.present) {
      map['robux_deducted'] = Variable<int>(robuxDeducted.value);
    }
    if (revenueAllocated.present) {
      map['revenue_allocated'] = Variable<int>(revenueAllocated.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SaleBatchAllocationsCompanion(')
          ..write('id: $id, ')
          ..write('saleId: $saleId, ')
          ..write('batchId: $batchId, ')
          ..write('robuxDeducted: $robuxDeducted, ')
          ..write('revenueAllocated: $revenueAllocated')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $StockBatchesTable stockBatches = $StockBatchesTable(this);
  late final $PersonalUsagesTable personalUsages = $PersonalUsagesTable(this);
  late final $SalesTransactionsTable salesTransactions =
      $SalesTransactionsTable(this);
  late final $WebOrdersTable webOrders = $WebOrdersTable(this);
  late final $InvestorsTable investors = $InvestorsTable(this);
  late final $InvestorPayoutsTable investorPayouts = $InvestorPayoutsTable(
    this,
  );
  late final $AppNotificationsTable appNotifications = $AppNotificationsTable(
    this,
  );
  late final $PremiumAppProductsTable premiumAppProducts =
      $PremiumAppProductsTable(this);
  late final $SaleBatchAllocationsTable saleBatchAllocations =
      $SaleBatchAllocationsTable(this);
  late final StockDao stockDao = StockDao(this as AppDatabase);
  late final SalesDao salesDao = SalesDao(this as AppDatabase);
  late final InvestorDao investorDao = InvestorDao(this as AppDatabase);
  late final NotificationDao notificationDao = NotificationDao(
    this as AppDatabase,
  );
  late final PremiumAppDao premiumAppDao = PremiumAppDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    stockBatches,
    personalUsages,
    salesTransactions,
    webOrders,
    investors,
    investorPayouts,
    appNotifications,
    premiumAppProducts,
    saleBatchAllocations,
  ];
}

typedef $$StockBatchesTableCreateCompanionBuilder =
    StockBatchesCompanion Function({
      Value<int> id,
      required String sourceName,
      required int initialRobux,
      required int remainingRobux,
      Value<int> soldRobux,
      Value<int> personalUsedRobux,
      required double buyRate,
      required int totalCost,
      required String fundingSource,
      Value<int> personalAmount,
      Value<int> loanAmount,
      required DateTime purchaseDate,
      Value<DateTime?> loanDate,
      Value<DateTime?> dueDate,
      Value<bool> isLoanPaid,
      Value<bool> isRemainderInput,
      Value<int> revenueGenerated,
      Value<String?> notes,
      Value<DateTime> createdAt,
    });
typedef $$StockBatchesTableUpdateCompanionBuilder =
    StockBatchesCompanion Function({
      Value<int> id,
      Value<String> sourceName,
      Value<int> initialRobux,
      Value<int> remainingRobux,
      Value<int> soldRobux,
      Value<int> personalUsedRobux,
      Value<double> buyRate,
      Value<int> totalCost,
      Value<String> fundingSource,
      Value<int> personalAmount,
      Value<int> loanAmount,
      Value<DateTime> purchaseDate,
      Value<DateTime?> loanDate,
      Value<DateTime?> dueDate,
      Value<bool> isLoanPaid,
      Value<bool> isRemainderInput,
      Value<int> revenueGenerated,
      Value<String?> notes,
      Value<DateTime> createdAt,
    });

class $$StockBatchesTableFilterComposer
    extends Composer<_$AppDatabase, $StockBatchesTable> {
  $$StockBatchesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get initialRobux => $composableBuilder(
    column: $table.initialRobux,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get remainingRobux => $composableBuilder(
    column: $table.remainingRobux,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get soldRobux => $composableBuilder(
    column: $table.soldRobux,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get personalUsedRobux => $composableBuilder(
    column: $table.personalUsedRobux,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get buyRate => $composableBuilder(
    column: $table.buyRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalCost => $composableBuilder(
    column: $table.totalCost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fundingSource => $composableBuilder(
    column: $table.fundingSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get personalAmount => $composableBuilder(
    column: $table.personalAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get loanAmount => $composableBuilder(
    column: $table.loanAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get purchaseDate => $composableBuilder(
    column: $table.purchaseDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get loanDate => $composableBuilder(
    column: $table.loanDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isLoanPaid => $composableBuilder(
    column: $table.isLoanPaid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRemainderInput => $composableBuilder(
    column: $table.isRemainderInput,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revenueGenerated => $composableBuilder(
    column: $table.revenueGenerated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StockBatchesTableOrderingComposer
    extends Composer<_$AppDatabase, $StockBatchesTable> {
  $$StockBatchesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get initialRobux => $composableBuilder(
    column: $table.initialRobux,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get remainingRobux => $composableBuilder(
    column: $table.remainingRobux,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get soldRobux => $composableBuilder(
    column: $table.soldRobux,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get personalUsedRobux => $composableBuilder(
    column: $table.personalUsedRobux,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get buyRate => $composableBuilder(
    column: $table.buyRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalCost => $composableBuilder(
    column: $table.totalCost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fundingSource => $composableBuilder(
    column: $table.fundingSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get personalAmount => $composableBuilder(
    column: $table.personalAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get loanAmount => $composableBuilder(
    column: $table.loanAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get purchaseDate => $composableBuilder(
    column: $table.purchaseDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get loanDate => $composableBuilder(
    column: $table.loanDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isLoanPaid => $composableBuilder(
    column: $table.isLoanPaid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRemainderInput => $composableBuilder(
    column: $table.isRemainderInput,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revenueGenerated => $composableBuilder(
    column: $table.revenueGenerated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StockBatchesTableAnnotationComposer
    extends Composer<_$AppDatabase, $StockBatchesTable> {
  $$StockBatchesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get initialRobux => $composableBuilder(
    column: $table.initialRobux,
    builder: (column) => column,
  );

  GeneratedColumn<int> get remainingRobux => $composableBuilder(
    column: $table.remainingRobux,
    builder: (column) => column,
  );

  GeneratedColumn<int> get soldRobux =>
      $composableBuilder(column: $table.soldRobux, builder: (column) => column);

  GeneratedColumn<int> get personalUsedRobux => $composableBuilder(
    column: $table.personalUsedRobux,
    builder: (column) => column,
  );

  GeneratedColumn<double> get buyRate =>
      $composableBuilder(column: $table.buyRate, builder: (column) => column);

  GeneratedColumn<int> get totalCost =>
      $composableBuilder(column: $table.totalCost, builder: (column) => column);

  GeneratedColumn<String> get fundingSource => $composableBuilder(
    column: $table.fundingSource,
    builder: (column) => column,
  );

  GeneratedColumn<int> get personalAmount => $composableBuilder(
    column: $table.personalAmount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get loanAmount => $composableBuilder(
    column: $table.loanAmount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get purchaseDate => $composableBuilder(
    column: $table.purchaseDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get loanDate =>
      $composableBuilder(column: $table.loanDate, builder: (column) => column);

  GeneratedColumn<DateTime> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<bool> get isLoanPaid => $composableBuilder(
    column: $table.isLoanPaid,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isRemainderInput => $composableBuilder(
    column: $table.isRemainderInput,
    builder: (column) => column,
  );

  GeneratedColumn<int> get revenueGenerated => $composableBuilder(
    column: $table.revenueGenerated,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$StockBatchesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StockBatchesTable,
          StockBatche,
          $$StockBatchesTableFilterComposer,
          $$StockBatchesTableOrderingComposer,
          $$StockBatchesTableAnnotationComposer,
          $$StockBatchesTableCreateCompanionBuilder,
          $$StockBatchesTableUpdateCompanionBuilder,
          (
            StockBatche,
            BaseReferences<_$AppDatabase, $StockBatchesTable, StockBatche>,
          ),
          StockBatche,
          PrefetchHooks Function()
        > {
  $$StockBatchesTableTableManager(_$AppDatabase db, $StockBatchesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$StockBatchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$StockBatchesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () =>
                  $$StockBatchesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> sourceName = const Value.absent(),
                Value<int> initialRobux = const Value.absent(),
                Value<int> remainingRobux = const Value.absent(),
                Value<int> soldRobux = const Value.absent(),
                Value<int> personalUsedRobux = const Value.absent(),
                Value<double> buyRate = const Value.absent(),
                Value<int> totalCost = const Value.absent(),
                Value<String> fundingSource = const Value.absent(),
                Value<int> personalAmount = const Value.absent(),
                Value<int> loanAmount = const Value.absent(),
                Value<DateTime> purchaseDate = const Value.absent(),
                Value<DateTime?> loanDate = const Value.absent(),
                Value<DateTime?> dueDate = const Value.absent(),
                Value<bool> isLoanPaid = const Value.absent(),
                Value<bool> isRemainderInput = const Value.absent(),
                Value<int> revenueGenerated = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => StockBatchesCompanion(
                id: id,
                sourceName: sourceName,
                initialRobux: initialRobux,
                remainingRobux: remainingRobux,
                soldRobux: soldRobux,
                personalUsedRobux: personalUsedRobux,
                buyRate: buyRate,
                totalCost: totalCost,
                fundingSource: fundingSource,
                personalAmount: personalAmount,
                loanAmount: loanAmount,
                purchaseDate: purchaseDate,
                loanDate: loanDate,
                dueDate: dueDate,
                isLoanPaid: isLoanPaid,
                isRemainderInput: isRemainderInput,
                revenueGenerated: revenueGenerated,
                notes: notes,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String sourceName,
                required int initialRobux,
                required int remainingRobux,
                Value<int> soldRobux = const Value.absent(),
                Value<int> personalUsedRobux = const Value.absent(),
                required double buyRate,
                required int totalCost,
                required String fundingSource,
                Value<int> personalAmount = const Value.absent(),
                Value<int> loanAmount = const Value.absent(),
                required DateTime purchaseDate,
                Value<DateTime?> loanDate = const Value.absent(),
                Value<DateTime?> dueDate = const Value.absent(),
                Value<bool> isLoanPaid = const Value.absent(),
                Value<bool> isRemainderInput = const Value.absent(),
                Value<int> revenueGenerated = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => StockBatchesCompanion.insert(
                id: id,
                sourceName: sourceName,
                initialRobux: initialRobux,
                remainingRobux: remainingRobux,
                soldRobux: soldRobux,
                personalUsedRobux: personalUsedRobux,
                buyRate: buyRate,
                totalCost: totalCost,
                fundingSource: fundingSource,
                personalAmount: personalAmount,
                loanAmount: loanAmount,
                purchaseDate: purchaseDate,
                loanDate: loanDate,
                dueDate: dueDate,
                isLoanPaid: isLoanPaid,
                isRemainderInput: isRemainderInput,
                revenueGenerated: revenueGenerated,
                notes: notes,
                createdAt: createdAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StockBatchesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StockBatchesTable,
      StockBatche,
      $$StockBatchesTableFilterComposer,
      $$StockBatchesTableOrderingComposer,
      $$StockBatchesTableAnnotationComposer,
      $$StockBatchesTableCreateCompanionBuilder,
      $$StockBatchesTableUpdateCompanionBuilder,
      (
        StockBatche,
        BaseReferences<_$AppDatabase, $StockBatchesTable, StockBatche>,
      ),
      StockBatche,
      PrefetchHooks Function()
    >;
typedef $$PersonalUsagesTableCreateCompanionBuilder =
    PersonalUsagesCompanion Function({
      Value<int> id,
      required int robuxAmount,
      required String purpose,
      required DateTime usageDate,
      Value<int?> batchId,
      Value<DateTime> createdAt,
    });
typedef $$PersonalUsagesTableUpdateCompanionBuilder =
    PersonalUsagesCompanion Function({
      Value<int> id,
      Value<int> robuxAmount,
      Value<String> purpose,
      Value<DateTime> usageDate,
      Value<int?> batchId,
      Value<DateTime> createdAt,
    });

class $$PersonalUsagesTableFilterComposer
    extends Composer<_$AppDatabase, $PersonalUsagesTable> {
  $$PersonalUsagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get robuxAmount => $composableBuilder(
    column: $table.robuxAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get purpose => $composableBuilder(
    column: $table.purpose,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get usageDate => $composableBuilder(
    column: $table.usageDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get batchId => $composableBuilder(
    column: $table.batchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PersonalUsagesTableOrderingComposer
    extends Composer<_$AppDatabase, $PersonalUsagesTable> {
  $$PersonalUsagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get robuxAmount => $composableBuilder(
    column: $table.robuxAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get purpose => $composableBuilder(
    column: $table.purpose,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get usageDate => $composableBuilder(
    column: $table.usageDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get batchId => $composableBuilder(
    column: $table.batchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PersonalUsagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PersonalUsagesTable> {
  $$PersonalUsagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get robuxAmount => $composableBuilder(
    column: $table.robuxAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get purpose =>
      $composableBuilder(column: $table.purpose, builder: (column) => column);

  GeneratedColumn<DateTime> get usageDate =>
      $composableBuilder(column: $table.usageDate, builder: (column) => column);

  GeneratedColumn<int> get batchId =>
      $composableBuilder(column: $table.batchId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PersonalUsagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PersonalUsagesTable,
          PersonalUsage,
          $$PersonalUsagesTableFilterComposer,
          $$PersonalUsagesTableOrderingComposer,
          $$PersonalUsagesTableAnnotationComposer,
          $$PersonalUsagesTableCreateCompanionBuilder,
          $$PersonalUsagesTableUpdateCompanionBuilder,
          (
            PersonalUsage,
            BaseReferences<_$AppDatabase, $PersonalUsagesTable, PersonalUsage>,
          ),
          PersonalUsage,
          PrefetchHooks Function()
        > {
  $$PersonalUsagesTableTableManager(
    _$AppDatabase db,
    $PersonalUsagesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$PersonalUsagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () =>
                  $$PersonalUsagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$PersonalUsagesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> robuxAmount = const Value.absent(),
                Value<String> purpose = const Value.absent(),
                Value<DateTime> usageDate = const Value.absent(),
                Value<int?> batchId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PersonalUsagesCompanion(
                id: id,
                robuxAmount: robuxAmount,
                purpose: purpose,
                usageDate: usageDate,
                batchId: batchId,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int robuxAmount,
                required String purpose,
                required DateTime usageDate,
                Value<int?> batchId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PersonalUsagesCompanion.insert(
                id: id,
                robuxAmount: robuxAmount,
                purpose: purpose,
                usageDate: usageDate,
                batchId: batchId,
                createdAt: createdAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PersonalUsagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PersonalUsagesTable,
      PersonalUsage,
      $$PersonalUsagesTableFilterComposer,
      $$PersonalUsagesTableOrderingComposer,
      $$PersonalUsagesTableAnnotationComposer,
      $$PersonalUsagesTableCreateCompanionBuilder,
      $$PersonalUsagesTableUpdateCompanionBuilder,
      (
        PersonalUsage,
        BaseReferences<_$AppDatabase, $PersonalUsagesTable, PersonalUsage>,
      ),
      PersonalUsage,
      PrefetchHooks Function()
    >;
typedef $$SalesTransactionsTableCreateCompanionBuilder =
    SalesTransactionsCompanion Function({
      Value<int> id,
      required String saleType,
      required String productName,
      Value<String?> robloxUsername,
      Value<int?> robuxAmount,
      Value<String?> durationLabel,
      Value<double?> sellRate,
      required int totalPrice,
      Value<int> costAmount,
      Value<int> profitAmount,
      required DateTime saleDate,
      Value<String?> notes,
      Value<String?> customerWhatsapp,
      Value<DateTime?> expiryDate,
      Value<String> paymentStatus,
      Value<int> paidAmount,
      Value<DateTime> createdAt,
    });
typedef $$SalesTransactionsTableUpdateCompanionBuilder =
    SalesTransactionsCompanion Function({
      Value<int> id,
      Value<String> saleType,
      Value<String> productName,
      Value<String?> robloxUsername,
      Value<int?> robuxAmount,
      Value<String?> durationLabel,
      Value<double?> sellRate,
      Value<int> totalPrice,
      Value<int> costAmount,
      Value<int> profitAmount,
      Value<DateTime> saleDate,
      Value<String?> notes,
      Value<String?> customerWhatsapp,
      Value<DateTime?> expiryDate,
      Value<String> paymentStatus,
      Value<int> paidAmount,
      Value<DateTime> createdAt,
    });

class $$SalesTransactionsTableFilterComposer
    extends Composer<_$AppDatabase, $SalesTransactionsTable> {
  $$SalesTransactionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get saleType => $composableBuilder(
    column: $table.saleType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get robloxUsername => $composableBuilder(
    column: $table.robloxUsername,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get robuxAmount => $composableBuilder(
    column: $table.robuxAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get durationLabel => $composableBuilder(
    column: $table.durationLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sellRate => $composableBuilder(
    column: $table.sellRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalPrice => $composableBuilder(
    column: $table.totalPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get costAmount => $composableBuilder(
    column: $table.costAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get profitAmount => $composableBuilder(
    column: $table.profitAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get saleDate => $composableBuilder(
    column: $table.saleDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerWhatsapp => $composableBuilder(
    column: $table.customerWhatsapp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentStatus => $composableBuilder(
    column: $table.paymentStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get paidAmount => $composableBuilder(
    column: $table.paidAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SalesTransactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SalesTransactionsTable> {
  $$SalesTransactionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get saleType => $composableBuilder(
    column: $table.saleType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get robloxUsername => $composableBuilder(
    column: $table.robloxUsername,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get robuxAmount => $composableBuilder(
    column: $table.robuxAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get durationLabel => $composableBuilder(
    column: $table.durationLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sellRate => $composableBuilder(
    column: $table.sellRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalPrice => $composableBuilder(
    column: $table.totalPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get costAmount => $composableBuilder(
    column: $table.costAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get profitAmount => $composableBuilder(
    column: $table.profitAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get saleDate => $composableBuilder(
    column: $table.saleDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerWhatsapp => $composableBuilder(
    column: $table.customerWhatsapp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentStatus => $composableBuilder(
    column: $table.paymentStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get paidAmount => $composableBuilder(
    column: $table.paidAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SalesTransactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SalesTransactionsTable> {
  $$SalesTransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get saleType =>
      $composableBuilder(column: $table.saleType, builder: (column) => column);

  GeneratedColumn<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get robloxUsername => $composableBuilder(
    column: $table.robloxUsername,
    builder: (column) => column,
  );

  GeneratedColumn<int> get robuxAmount => $composableBuilder(
    column: $table.robuxAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get durationLabel => $composableBuilder(
    column: $table.durationLabel,
    builder: (column) => column,
  );

  GeneratedColumn<double> get sellRate =>
      $composableBuilder(column: $table.sellRate, builder: (column) => column);

  GeneratedColumn<int> get totalPrice => $composableBuilder(
    column: $table.totalPrice,
    builder: (column) => column,
  );

  GeneratedColumn<int> get costAmount => $composableBuilder(
    column: $table.costAmount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get profitAmount => $composableBuilder(
    column: $table.profitAmount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get saleDate =>
      $composableBuilder(column: $table.saleDate, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get customerWhatsapp => $composableBuilder(
    column: $table.customerWhatsapp,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paymentStatus => $composableBuilder(
    column: $table.paymentStatus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get paidAmount => $composableBuilder(
    column: $table.paidAmount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SalesTransactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SalesTransactionsTable,
          SalesTransaction,
          $$SalesTransactionsTableFilterComposer,
          $$SalesTransactionsTableOrderingComposer,
          $$SalesTransactionsTableAnnotationComposer,
          $$SalesTransactionsTableCreateCompanionBuilder,
          $$SalesTransactionsTableUpdateCompanionBuilder,
          (
            SalesTransaction,
            BaseReferences<
              _$AppDatabase,
              $SalesTransactionsTable,
              SalesTransaction
            >,
          ),
          SalesTransaction,
          PrefetchHooks Function()
        > {
  $$SalesTransactionsTableTableManager(
    _$AppDatabase db,
    $SalesTransactionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$SalesTransactionsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer:
              () => $$SalesTransactionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer:
              () => $$SalesTransactionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> saleType = const Value.absent(),
                Value<String> productName = const Value.absent(),
                Value<String?> robloxUsername = const Value.absent(),
                Value<int?> robuxAmount = const Value.absent(),
                Value<String?> durationLabel = const Value.absent(),
                Value<double?> sellRate = const Value.absent(),
                Value<int> totalPrice = const Value.absent(),
                Value<int> costAmount = const Value.absent(),
                Value<int> profitAmount = const Value.absent(),
                Value<DateTime> saleDate = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> customerWhatsapp = const Value.absent(),
                Value<DateTime?> expiryDate = const Value.absent(),
                Value<String> paymentStatus = const Value.absent(),
                Value<int> paidAmount = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => SalesTransactionsCompanion(
                id: id,
                saleType: saleType,
                productName: productName,
                robloxUsername: robloxUsername,
                robuxAmount: robuxAmount,
                durationLabel: durationLabel,
                sellRate: sellRate,
                totalPrice: totalPrice,
                costAmount: costAmount,
                profitAmount: profitAmount,
                saleDate: saleDate,
                notes: notes,
                customerWhatsapp: customerWhatsapp,
                expiryDate: expiryDate,
                paymentStatus: paymentStatus,
                paidAmount: paidAmount,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String saleType,
                required String productName,
                Value<String?> robloxUsername = const Value.absent(),
                Value<int?> robuxAmount = const Value.absent(),
                Value<String?> durationLabel = const Value.absent(),
                Value<double?> sellRate = const Value.absent(),
                required int totalPrice,
                Value<int> costAmount = const Value.absent(),
                Value<int> profitAmount = const Value.absent(),
                required DateTime saleDate,
                Value<String?> notes = const Value.absent(),
                Value<String?> customerWhatsapp = const Value.absent(),
                Value<DateTime?> expiryDate = const Value.absent(),
                Value<String> paymentStatus = const Value.absent(),
                Value<int> paidAmount = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => SalesTransactionsCompanion.insert(
                id: id,
                saleType: saleType,
                productName: productName,
                robloxUsername: robloxUsername,
                robuxAmount: robuxAmount,
                durationLabel: durationLabel,
                sellRate: sellRate,
                totalPrice: totalPrice,
                costAmount: costAmount,
                profitAmount: profitAmount,
                saleDate: saleDate,
                notes: notes,
                customerWhatsapp: customerWhatsapp,
                expiryDate: expiryDate,
                paymentStatus: paymentStatus,
                paidAmount: paidAmount,
                createdAt: createdAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SalesTransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SalesTransactionsTable,
      SalesTransaction,
      $$SalesTransactionsTableFilterComposer,
      $$SalesTransactionsTableOrderingComposer,
      $$SalesTransactionsTableAnnotationComposer,
      $$SalesTransactionsTableCreateCompanionBuilder,
      $$SalesTransactionsTableUpdateCompanionBuilder,
      (
        SalesTransaction,
        BaseReferences<
          _$AppDatabase,
          $SalesTransactionsTable,
          SalesTransaction
        >,
      ),
      SalesTransaction,
      PrefetchHooks Function()
    >;
typedef $$WebOrdersTableCreateCompanionBuilder =
    WebOrdersCompanion Function({
      Value<int> id,
      required String orderCode,
      required String customerName,
      required String whatsappNumber,
      required String orderType,
      required String productName,
      Value<int?> robuxAmount,
      required int totalPrice,
      Value<String> status,
      required DateTime orderedAt,
      Value<String?> notes,
    });
typedef $$WebOrdersTableUpdateCompanionBuilder =
    WebOrdersCompanion Function({
      Value<int> id,
      Value<String> orderCode,
      Value<String> customerName,
      Value<String> whatsappNumber,
      Value<String> orderType,
      Value<String> productName,
      Value<int?> robuxAmount,
      Value<int> totalPrice,
      Value<String> status,
      Value<DateTime> orderedAt,
      Value<String?> notes,
    });

class $$WebOrdersTableFilterComposer
    extends Composer<_$AppDatabase, $WebOrdersTable> {
  $$WebOrdersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get orderCode => $composableBuilder(
    column: $table.orderCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get whatsappNumber => $composableBuilder(
    column: $table.whatsappNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get orderType => $composableBuilder(
    column: $table.orderType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get robuxAmount => $composableBuilder(
    column: $table.robuxAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalPrice => $composableBuilder(
    column: $table.totalPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get orderedAt => $composableBuilder(
    column: $table.orderedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WebOrdersTableOrderingComposer
    extends Composer<_$AppDatabase, $WebOrdersTable> {
  $$WebOrdersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get orderCode => $composableBuilder(
    column: $table.orderCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get whatsappNumber => $composableBuilder(
    column: $table.whatsappNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get orderType => $composableBuilder(
    column: $table.orderType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get robuxAmount => $composableBuilder(
    column: $table.robuxAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalPrice => $composableBuilder(
    column: $table.totalPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get orderedAt => $composableBuilder(
    column: $table.orderedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WebOrdersTableAnnotationComposer
    extends Composer<_$AppDatabase, $WebOrdersTable> {
  $$WebOrdersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get orderCode =>
      $composableBuilder(column: $table.orderCode, builder: (column) => column);

  GeneratedColumn<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get whatsappNumber => $composableBuilder(
    column: $table.whatsappNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get orderType =>
      $composableBuilder(column: $table.orderType, builder: (column) => column);

  GeneratedColumn<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get robuxAmount => $composableBuilder(
    column: $table.robuxAmount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalPrice => $composableBuilder(
    column: $table.totalPrice,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get orderedAt =>
      $composableBuilder(column: $table.orderedAt, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$WebOrdersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WebOrdersTable,
          WebOrder,
          $$WebOrdersTableFilterComposer,
          $$WebOrdersTableOrderingComposer,
          $$WebOrdersTableAnnotationComposer,
          $$WebOrdersTableCreateCompanionBuilder,
          $$WebOrdersTableUpdateCompanionBuilder,
          (WebOrder, BaseReferences<_$AppDatabase, $WebOrdersTable, WebOrder>),
          WebOrder,
          PrefetchHooks Function()
        > {
  $$WebOrdersTableTableManager(_$AppDatabase db, $WebOrdersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$WebOrdersTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$WebOrdersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$WebOrdersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> orderCode = const Value.absent(),
                Value<String> customerName = const Value.absent(),
                Value<String> whatsappNumber = const Value.absent(),
                Value<String> orderType = const Value.absent(),
                Value<String> productName = const Value.absent(),
                Value<int?> robuxAmount = const Value.absent(),
                Value<int> totalPrice = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> orderedAt = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => WebOrdersCompanion(
                id: id,
                orderCode: orderCode,
                customerName: customerName,
                whatsappNumber: whatsappNumber,
                orderType: orderType,
                productName: productName,
                robuxAmount: robuxAmount,
                totalPrice: totalPrice,
                status: status,
                orderedAt: orderedAt,
                notes: notes,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String orderCode,
                required String customerName,
                required String whatsappNumber,
                required String orderType,
                required String productName,
                Value<int?> robuxAmount = const Value.absent(),
                required int totalPrice,
                Value<String> status = const Value.absent(),
                required DateTime orderedAt,
                Value<String?> notes = const Value.absent(),
              }) => WebOrdersCompanion.insert(
                id: id,
                orderCode: orderCode,
                customerName: customerName,
                whatsappNumber: whatsappNumber,
                orderType: orderType,
                productName: productName,
                robuxAmount: robuxAmount,
                totalPrice: totalPrice,
                status: status,
                orderedAt: orderedAt,
                notes: notes,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WebOrdersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WebOrdersTable,
      WebOrder,
      $$WebOrdersTableFilterComposer,
      $$WebOrdersTableOrderingComposer,
      $$WebOrdersTableAnnotationComposer,
      $$WebOrdersTableCreateCompanionBuilder,
      $$WebOrdersTableUpdateCompanionBuilder,
      (WebOrder, BaseReferences<_$AppDatabase, $WebOrdersTable, WebOrder>),
      WebOrder,
      PrefetchHooks Function()
    >;
typedef $$InvestorsTableCreateCompanionBuilder =
    InvestorsCompanion Function({
      Value<int> id,
      required String name,
      required int capitalAmount,
      required String profitShareScheme,
      Value<double> profitSharePercent,
      required DateTime joinDate,
      Value<DateTime?> targetReturnDate,
      Value<bool> isReturned,
      Value<String?> notes,
      Value<DateTime> createdAt,
    });
typedef $$InvestorsTableUpdateCompanionBuilder =
    InvestorsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int> capitalAmount,
      Value<String> profitShareScheme,
      Value<double> profitSharePercent,
      Value<DateTime> joinDate,
      Value<DateTime?> targetReturnDate,
      Value<bool> isReturned,
      Value<String?> notes,
      Value<DateTime> createdAt,
    });

class $$InvestorsTableFilterComposer
    extends Composer<_$AppDatabase, $InvestorsTable> {
  $$InvestorsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get capitalAmount => $composableBuilder(
    column: $table.capitalAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get profitShareScheme => $composableBuilder(
    column: $table.profitShareScheme,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get profitSharePercent => $composableBuilder(
    column: $table.profitSharePercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get joinDate => $composableBuilder(
    column: $table.joinDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get targetReturnDate => $composableBuilder(
    column: $table.targetReturnDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isReturned => $composableBuilder(
    column: $table.isReturned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InvestorsTableOrderingComposer
    extends Composer<_$AppDatabase, $InvestorsTable> {
  $$InvestorsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get capitalAmount => $composableBuilder(
    column: $table.capitalAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get profitShareScheme => $composableBuilder(
    column: $table.profitShareScheme,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get profitSharePercent => $composableBuilder(
    column: $table.profitSharePercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get joinDate => $composableBuilder(
    column: $table.joinDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get targetReturnDate => $composableBuilder(
    column: $table.targetReturnDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isReturned => $composableBuilder(
    column: $table.isReturned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InvestorsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InvestorsTable> {
  $$InvestorsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get capitalAmount => $composableBuilder(
    column: $table.capitalAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get profitShareScheme => $composableBuilder(
    column: $table.profitShareScheme,
    builder: (column) => column,
  );

  GeneratedColumn<double> get profitSharePercent => $composableBuilder(
    column: $table.profitSharePercent,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get joinDate =>
      $composableBuilder(column: $table.joinDate, builder: (column) => column);

  GeneratedColumn<DateTime> get targetReturnDate => $composableBuilder(
    column: $table.targetReturnDate,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isReturned => $composableBuilder(
    column: $table.isReturned,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$InvestorsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InvestorsTable,
          Investor,
          $$InvestorsTableFilterComposer,
          $$InvestorsTableOrderingComposer,
          $$InvestorsTableAnnotationComposer,
          $$InvestorsTableCreateCompanionBuilder,
          $$InvestorsTableUpdateCompanionBuilder,
          (Investor, BaseReferences<_$AppDatabase, $InvestorsTable, Investor>),
          Investor,
          PrefetchHooks Function()
        > {
  $$InvestorsTableTableManager(_$AppDatabase db, $InvestorsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$InvestorsTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$InvestorsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$InvestorsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> capitalAmount = const Value.absent(),
                Value<String> profitShareScheme = const Value.absent(),
                Value<double> profitSharePercent = const Value.absent(),
                Value<DateTime> joinDate = const Value.absent(),
                Value<DateTime?> targetReturnDate = const Value.absent(),
                Value<bool> isReturned = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => InvestorsCompanion(
                id: id,
                name: name,
                capitalAmount: capitalAmount,
                profitShareScheme: profitShareScheme,
                profitSharePercent: profitSharePercent,
                joinDate: joinDate,
                targetReturnDate: targetReturnDate,
                isReturned: isReturned,
                notes: notes,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required int capitalAmount,
                required String profitShareScheme,
                Value<double> profitSharePercent = const Value.absent(),
                required DateTime joinDate,
                Value<DateTime?> targetReturnDate = const Value.absent(),
                Value<bool> isReturned = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => InvestorsCompanion.insert(
                id: id,
                name: name,
                capitalAmount: capitalAmount,
                profitShareScheme: profitShareScheme,
                profitSharePercent: profitSharePercent,
                joinDate: joinDate,
                targetReturnDate: targetReturnDate,
                isReturned: isReturned,
                notes: notes,
                createdAt: createdAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InvestorsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InvestorsTable,
      Investor,
      $$InvestorsTableFilterComposer,
      $$InvestorsTableOrderingComposer,
      $$InvestorsTableAnnotationComposer,
      $$InvestorsTableCreateCompanionBuilder,
      $$InvestorsTableUpdateCompanionBuilder,
      (Investor, BaseReferences<_$AppDatabase, $InvestorsTable, Investor>),
      Investor,
      PrefetchHooks Function()
    >;
typedef $$InvestorPayoutsTableCreateCompanionBuilder =
    InvestorPayoutsCompanion Function({
      Value<int> id,
      required int investorId,
      required int amount,
      required DateTime payoutDate,
      Value<String?> notes,
      Value<DateTime> createdAt,
    });
typedef $$InvestorPayoutsTableUpdateCompanionBuilder =
    InvestorPayoutsCompanion Function({
      Value<int> id,
      Value<int> investorId,
      Value<int> amount,
      Value<DateTime> payoutDate,
      Value<String?> notes,
      Value<DateTime> createdAt,
    });

class $$InvestorPayoutsTableFilterComposer
    extends Composer<_$AppDatabase, $InvestorPayoutsTable> {
  $$InvestorPayoutsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get investorId => $composableBuilder(
    column: $table.investorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get payoutDate => $composableBuilder(
    column: $table.payoutDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InvestorPayoutsTableOrderingComposer
    extends Composer<_$AppDatabase, $InvestorPayoutsTable> {
  $$InvestorPayoutsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get investorId => $composableBuilder(
    column: $table.investorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get payoutDate => $composableBuilder(
    column: $table.payoutDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InvestorPayoutsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InvestorPayoutsTable> {
  $$InvestorPayoutsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get investorId => $composableBuilder(
    column: $table.investorId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<DateTime> get payoutDate => $composableBuilder(
    column: $table.payoutDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$InvestorPayoutsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InvestorPayoutsTable,
          InvestorPayout,
          $$InvestorPayoutsTableFilterComposer,
          $$InvestorPayoutsTableOrderingComposer,
          $$InvestorPayoutsTableAnnotationComposer,
          $$InvestorPayoutsTableCreateCompanionBuilder,
          $$InvestorPayoutsTableUpdateCompanionBuilder,
          (
            InvestorPayout,
            BaseReferences<
              _$AppDatabase,
              $InvestorPayoutsTable,
              InvestorPayout
            >,
          ),
          InvestorPayout,
          PrefetchHooks Function()
        > {
  $$InvestorPayoutsTableTableManager(
    _$AppDatabase db,
    $InvestorPayoutsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () =>
                  $$InvestorPayoutsTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$InvestorPayoutsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer:
              () => $$InvestorPayoutsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> investorId = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<DateTime> payoutDate = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => InvestorPayoutsCompanion(
                id: id,
                investorId: investorId,
                amount: amount,
                payoutDate: payoutDate,
                notes: notes,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int investorId,
                required int amount,
                required DateTime payoutDate,
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => InvestorPayoutsCompanion.insert(
                id: id,
                investorId: investorId,
                amount: amount,
                payoutDate: payoutDate,
                notes: notes,
                createdAt: createdAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InvestorPayoutsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InvestorPayoutsTable,
      InvestorPayout,
      $$InvestorPayoutsTableFilterComposer,
      $$InvestorPayoutsTableOrderingComposer,
      $$InvestorPayoutsTableAnnotationComposer,
      $$InvestorPayoutsTableCreateCompanionBuilder,
      $$InvestorPayoutsTableUpdateCompanionBuilder,
      (
        InvestorPayout,
        BaseReferences<_$AppDatabase, $InvestorPayoutsTable, InvestorPayout>,
      ),
      InvestorPayout,
      PrefetchHooks Function()
    >;
typedef $$AppNotificationsTableCreateCompanionBuilder =
    AppNotificationsCompanion Function({
      Value<int> id,
      required String title,
      required String body,
      Value<String> category,
      Value<bool> isRead,
      Value<String?> payload,
      Value<DateTime> createdAt,
    });
typedef $$AppNotificationsTableUpdateCompanionBuilder =
    AppNotificationsCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<String> body,
      Value<String> category,
      Value<bool> isRead,
      Value<String?> payload,
      Value<DateTime> createdAt,
    });

class $$AppNotificationsTableFilterComposer
    extends Composer<_$AppDatabase, $AppNotificationsTable> {
  $$AppNotificationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRead => $composableBuilder(
    column: $table.isRead,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppNotificationsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppNotificationsTable> {
  $$AppNotificationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRead => $composableBuilder(
    column: $table.isRead,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppNotificationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppNotificationsTable> {
  $$AppNotificationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<bool> get isRead =>
      $composableBuilder(column: $table.isRead, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$AppNotificationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppNotificationsTable,
          AppNotification,
          $$AppNotificationsTableFilterComposer,
          $$AppNotificationsTableOrderingComposer,
          $$AppNotificationsTableAnnotationComposer,
          $$AppNotificationsTableCreateCompanionBuilder,
          $$AppNotificationsTableUpdateCompanionBuilder,
          (
            AppNotification,
            BaseReferences<
              _$AppDatabase,
              $AppNotificationsTable,
              AppNotification
            >,
          ),
          AppNotification,
          PrefetchHooks Function()
        > {
  $$AppNotificationsTableTableManager(
    _$AppDatabase db,
    $AppNotificationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () =>
                  $$AppNotificationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$AppNotificationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer:
              () => $$AppNotificationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<bool> isRead = const Value.absent(),
                Value<String?> payload = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => AppNotificationsCompanion(
                id: id,
                title: title,
                body: body,
                category: category,
                isRead: isRead,
                payload: payload,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required String body,
                Value<String> category = const Value.absent(),
                Value<bool> isRead = const Value.absent(),
                Value<String?> payload = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => AppNotificationsCompanion.insert(
                id: id,
                title: title,
                body: body,
                category: category,
                isRead: isRead,
                payload: payload,
                createdAt: createdAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppNotificationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppNotificationsTable,
      AppNotification,
      $$AppNotificationsTableFilterComposer,
      $$AppNotificationsTableOrderingComposer,
      $$AppNotificationsTableAnnotationComposer,
      $$AppNotificationsTableCreateCompanionBuilder,
      $$AppNotificationsTableUpdateCompanionBuilder,
      (
        AppNotification,
        BaseReferences<_$AppDatabase, $AppNotificationsTable, AppNotification>,
      ),
      AppNotification,
      PrefetchHooks Function()
    >;
typedef $$PremiumAppProductsTableCreateCompanionBuilder =
    PremiumAppProductsCompanion Function({
      Value<int> id,
      required String appName,
      required String durationLabel,
      required int buyPrice,
      required int sellPrice,
      Value<String?> notes,
      Value<DateTime> createdAt,
    });
typedef $$PremiumAppProductsTableUpdateCompanionBuilder =
    PremiumAppProductsCompanion Function({
      Value<int> id,
      Value<String> appName,
      Value<String> durationLabel,
      Value<int> buyPrice,
      Value<int> sellPrice,
      Value<String?> notes,
      Value<DateTime> createdAt,
    });

class $$PremiumAppProductsTableFilterComposer
    extends Composer<_$AppDatabase, $PremiumAppProductsTable> {
  $$PremiumAppProductsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appName => $composableBuilder(
    column: $table.appName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get durationLabel => $composableBuilder(
    column: $table.durationLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get buyPrice => $composableBuilder(
    column: $table.buyPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sellPrice => $composableBuilder(
    column: $table.sellPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PremiumAppProductsTableOrderingComposer
    extends Composer<_$AppDatabase, $PremiumAppProductsTable> {
  $$PremiumAppProductsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appName => $composableBuilder(
    column: $table.appName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get durationLabel => $composableBuilder(
    column: $table.durationLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get buyPrice => $composableBuilder(
    column: $table.buyPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sellPrice => $composableBuilder(
    column: $table.sellPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PremiumAppProductsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PremiumAppProductsTable> {
  $$PremiumAppProductsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get appName =>
      $composableBuilder(column: $table.appName, builder: (column) => column);

  GeneratedColumn<String> get durationLabel => $composableBuilder(
    column: $table.durationLabel,
    builder: (column) => column,
  );

  GeneratedColumn<int> get buyPrice =>
      $composableBuilder(column: $table.buyPrice, builder: (column) => column);

  GeneratedColumn<int> get sellPrice =>
      $composableBuilder(column: $table.sellPrice, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PremiumAppProductsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PremiumAppProductsTable,
          PremiumAppProduct,
          $$PremiumAppProductsTableFilterComposer,
          $$PremiumAppProductsTableOrderingComposer,
          $$PremiumAppProductsTableAnnotationComposer,
          $$PremiumAppProductsTableCreateCompanionBuilder,
          $$PremiumAppProductsTableUpdateCompanionBuilder,
          (
            PremiumAppProduct,
            BaseReferences<
              _$AppDatabase,
              $PremiumAppProductsTable,
              PremiumAppProduct
            >,
          ),
          PremiumAppProduct,
          PrefetchHooks Function()
        > {
  $$PremiumAppProductsTableTableManager(
    _$AppDatabase db,
    $PremiumAppProductsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$PremiumAppProductsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer:
              () => $$PremiumAppProductsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer:
              () => $$PremiumAppProductsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> appName = const Value.absent(),
                Value<String> durationLabel = const Value.absent(),
                Value<int> buyPrice = const Value.absent(),
                Value<int> sellPrice = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PremiumAppProductsCompanion(
                id: id,
                appName: appName,
                durationLabel: durationLabel,
                buyPrice: buyPrice,
                sellPrice: sellPrice,
                notes: notes,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String appName,
                required String durationLabel,
                required int buyPrice,
                required int sellPrice,
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PremiumAppProductsCompanion.insert(
                id: id,
                appName: appName,
                durationLabel: durationLabel,
                buyPrice: buyPrice,
                sellPrice: sellPrice,
                notes: notes,
                createdAt: createdAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PremiumAppProductsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PremiumAppProductsTable,
      PremiumAppProduct,
      $$PremiumAppProductsTableFilterComposer,
      $$PremiumAppProductsTableOrderingComposer,
      $$PremiumAppProductsTableAnnotationComposer,
      $$PremiumAppProductsTableCreateCompanionBuilder,
      $$PremiumAppProductsTableUpdateCompanionBuilder,
      (
        PremiumAppProduct,
        BaseReferences<
          _$AppDatabase,
          $PremiumAppProductsTable,
          PremiumAppProduct
        >,
      ),
      PremiumAppProduct,
      PrefetchHooks Function()
    >;
typedef $$SaleBatchAllocationsTableCreateCompanionBuilder =
    SaleBatchAllocationsCompanion Function({
      Value<int> id,
      required int saleId,
      required int batchId,
      required int robuxDeducted,
      Value<int> revenueAllocated,
    });
typedef $$SaleBatchAllocationsTableUpdateCompanionBuilder =
    SaleBatchAllocationsCompanion Function({
      Value<int> id,
      Value<int> saleId,
      Value<int> batchId,
      Value<int> robuxDeducted,
      Value<int> revenueAllocated,
    });

class $$SaleBatchAllocationsTableFilterComposer
    extends Composer<_$AppDatabase, $SaleBatchAllocationsTable> {
  $$SaleBatchAllocationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get saleId => $composableBuilder(
    column: $table.saleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get batchId => $composableBuilder(
    column: $table.batchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get robuxDeducted => $composableBuilder(
    column: $table.robuxDeducted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revenueAllocated => $composableBuilder(
    column: $table.revenueAllocated,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SaleBatchAllocationsTableOrderingComposer
    extends Composer<_$AppDatabase, $SaleBatchAllocationsTable> {
  $$SaleBatchAllocationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get saleId => $composableBuilder(
    column: $table.saleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get batchId => $composableBuilder(
    column: $table.batchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get robuxDeducted => $composableBuilder(
    column: $table.robuxDeducted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revenueAllocated => $composableBuilder(
    column: $table.revenueAllocated,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SaleBatchAllocationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SaleBatchAllocationsTable> {
  $$SaleBatchAllocationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get saleId =>
      $composableBuilder(column: $table.saleId, builder: (column) => column);

  GeneratedColumn<int> get batchId =>
      $composableBuilder(column: $table.batchId, builder: (column) => column);

  GeneratedColumn<int> get robuxDeducted => $composableBuilder(
    column: $table.robuxDeducted,
    builder: (column) => column,
  );

  GeneratedColumn<int> get revenueAllocated => $composableBuilder(
    column: $table.revenueAllocated,
    builder: (column) => column,
  );
}

class $$SaleBatchAllocationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SaleBatchAllocationsTable,
          SaleBatchAllocation,
          $$SaleBatchAllocationsTableFilterComposer,
          $$SaleBatchAllocationsTableOrderingComposer,
          $$SaleBatchAllocationsTableAnnotationComposer,
          $$SaleBatchAllocationsTableCreateCompanionBuilder,
          $$SaleBatchAllocationsTableUpdateCompanionBuilder,
          (
            SaleBatchAllocation,
            BaseReferences<
              _$AppDatabase,
              $SaleBatchAllocationsTable,
              SaleBatchAllocation
            >,
          ),
          SaleBatchAllocation,
          PrefetchHooks Function()
        > {
  $$SaleBatchAllocationsTableTableManager(
    _$AppDatabase db,
    $SaleBatchAllocationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$SaleBatchAllocationsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer:
              () => $$SaleBatchAllocationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer:
              () => $$SaleBatchAllocationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> saleId = const Value.absent(),
                Value<int> batchId = const Value.absent(),
                Value<int> robuxDeducted = const Value.absent(),
                Value<int> revenueAllocated = const Value.absent(),
              }) => SaleBatchAllocationsCompanion(
                id: id,
                saleId: saleId,
                batchId: batchId,
                robuxDeducted: robuxDeducted,
                revenueAllocated: revenueAllocated,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int saleId,
                required int batchId,
                required int robuxDeducted,
                Value<int> revenueAllocated = const Value.absent(),
              }) => SaleBatchAllocationsCompanion.insert(
                id: id,
                saleId: saleId,
                batchId: batchId,
                robuxDeducted: robuxDeducted,
                revenueAllocated: revenueAllocated,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SaleBatchAllocationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SaleBatchAllocationsTable,
      SaleBatchAllocation,
      $$SaleBatchAllocationsTableFilterComposer,
      $$SaleBatchAllocationsTableOrderingComposer,
      $$SaleBatchAllocationsTableAnnotationComposer,
      $$SaleBatchAllocationsTableCreateCompanionBuilder,
      $$SaleBatchAllocationsTableUpdateCompanionBuilder,
      (
        SaleBatchAllocation,
        BaseReferences<
          _$AppDatabase,
          $SaleBatchAllocationsTable,
          SaleBatchAllocation
        >,
      ),
      SaleBatchAllocation,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$StockBatchesTableTableManager get stockBatches =>
      $$StockBatchesTableTableManager(_db, _db.stockBatches);
  $$PersonalUsagesTableTableManager get personalUsages =>
      $$PersonalUsagesTableTableManager(_db, _db.personalUsages);
  $$SalesTransactionsTableTableManager get salesTransactions =>
      $$SalesTransactionsTableTableManager(_db, _db.salesTransactions);
  $$WebOrdersTableTableManager get webOrders =>
      $$WebOrdersTableTableManager(_db, _db.webOrders);
  $$InvestorsTableTableManager get investors =>
      $$InvestorsTableTableManager(_db, _db.investors);
  $$InvestorPayoutsTableTableManager get investorPayouts =>
      $$InvestorPayoutsTableTableManager(_db, _db.investorPayouts);
  $$AppNotificationsTableTableManager get appNotifications =>
      $$AppNotificationsTableTableManager(_db, _db.appNotifications);
  $$PremiumAppProductsTableTableManager get premiumAppProducts =>
      $$PremiumAppProductsTableTableManager(_db, _db.premiumAppProducts);
  $$SaleBatchAllocationsTableTableManager get saleBatchAllocations =>
      $$SaleBatchAllocationsTableTableManager(_db, _db.saleBatchAllocations);
}
