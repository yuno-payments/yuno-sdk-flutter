final class ShippingAddress {
  const ShippingAddress({
    this.city,
    this.state,
    this.postalCode,
    this.countryCode,
  });

  final String? city;
  final String? state;
  final String? postalCode;
  final String? countryCode;
}

final class ShippingInfo {
  const ShippingInfo({required this.shippingAddress});

  final ShippingAddress shippingAddress;
}

final class SummaryAmount {
  const SummaryAmount({required this.currency, required this.value});

  final String currency;
  final double value;
}

final class SummaryItem {
  const SummaryItem({
    required this.id,
    required this.label,
    required this.amount,
  });

  final String id;
  final String label;
  final SummaryAmount amount;
}

final class DeliveryEstimate {
  const DeliveryEstimate({required this.from, required this.to});

  final String from;
  final String to;
}

final class ShippingMethod {
  const ShippingMethod({
    required this.id,
    required this.label,
    this.detail,
    required this.amount,
    this.deliveryEstimate,
    required this.summaryItems,
  });

  final String id;
  final String label;
  final String? detail;
  final SummaryAmount amount;
  final DeliveryEstimate? deliveryEstimate;
  final List<SummaryItem> summaryItems;
}

final class ShippingError {
  const ShippingError({required this.code, required this.message});

  final String code;
  final String message;
}

final class ShippingUpdate {
  const ShippingUpdate({this.errors, this.summaryItems, this.shippingMethods});

  final List<ShippingError>? errors;
  final List<SummaryItem>? summaryItems;
  final List<ShippingMethod>? shippingMethods;
}
