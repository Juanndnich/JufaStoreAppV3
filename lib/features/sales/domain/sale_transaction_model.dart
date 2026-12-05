enum SaleType {
  robux('robux', 'Robux'),
  premiumApp('premium_app', 'App Premium');

  const SaleType(this.key, this.label);

  final String key;
  final String label;

  static SaleType fromKey(String key) {
    return SaleType.values.firstWhere(
      (e) => e.key == key,
      orElse: () => SaleType.robux,
    );
  }
}
