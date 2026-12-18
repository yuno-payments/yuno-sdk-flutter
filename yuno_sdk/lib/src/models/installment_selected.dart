final class InstallmentAmount {
  const InstallmentAmount({
    required this.currency,
    required this.value,
    required this.totalValue,
  });

  final String currency;
  final String value;
  final String totalValue;
}

final class InstallmentSelected {
  const InstallmentSelected({
    required this.installment,
    required this.label,
    this.amount,
    this.additionalData,
    this.isMerchantInstallment,
  });

  final int installment;
  final String label;
  final InstallmentAmount? amount;
  final Map<String, Object?>? additionalData;
  final bool? isMerchantInstallment;
}
