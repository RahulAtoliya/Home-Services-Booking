enum PricingType {
  flat('flat', 'Flat price'),
  area('area', 'Per sq.ft');

  const PricingType(this.value, this.label);

  final String value;
  final String label;

  static PricingType fromValue(String value) {
    return PricingType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => PricingType.flat,
    );
  }
}
