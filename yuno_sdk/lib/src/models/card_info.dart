final class CardInfo {
  const CardInfo({
    this.iin,
    this.brand,
    this.scheme,
    this.type,
    this.category,
    this.issuerName,
    this.issuerCode,
    this.countryCode,
    this.countryName,
  });

  final String? iin;
  final String? brand;
  final String? scheme;
  final String? type;
  final String? category;
  final String? issuerName;
  final String? issuerCode;
  final String? countryCode;
  final String? countryName;

  Map<String, String?> toMap() => {
        'iin': iin,
        'brand': brand,
        'scheme': scheme,
        'type': type,
        'category': category,
        'issuer_name': issuerName,
        'issuer_code': issuerCode,
        'country_code': countryCode,
        'country_name': countryName,
      };
}
