enum FundingSource {
  personal('personal', 'Dana Pribadi'),
  loan('loan', 'Pinjaman'),
  combined('combined', 'Dana Gabungan');

  const FundingSource(this.key, this.label);

  final String key;
  final String label;

  static FundingSource fromKey(String key) {
    return FundingSource.values.firstWhere(
      (e) => e.key == key,
      orElse: () => FundingSource.personal,
    );
  }
}

class FifoDeductionResult {
  const FifoDeductionResult({
    required this.totalCost,
    required this.deductedRobux,
    required this.primaryBatchId,
  });

  final int totalCost;
  final int deductedRobux;
  final int? primaryBatchId;
}
