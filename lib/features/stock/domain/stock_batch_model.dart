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

class BatchDeductionSlice {
  const BatchDeductionSlice({
    required this.batchId,
    required this.robuxDeducted,
    required this.revenueAllocated,
  });

  final int batchId;
  final int robuxDeducted;
  final int revenueAllocated;
}

class FifoDeductionResult {
  const FifoDeductionResult({
    required this.totalCost,
    required this.deductedRobux,
    required this.primaryBatchId,
    this.slices = const [],
  });

  final int totalCost;
  final int deductedRobux;
  final int? primaryBatchId;
  final List<BatchDeductionSlice> slices;
}
