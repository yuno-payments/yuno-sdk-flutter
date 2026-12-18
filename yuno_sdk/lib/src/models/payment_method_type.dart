enum GooglePayButtonCta {
  buy,
  book,
  checkout,
  donate,
  order,
  pay,
  subscribe,
  plain
}

enum GooglePayButtonTheme { dark, light }

enum ApplePayButtonType {
  plain,
  buy,
  setUp,
  inStore,
  donate,
  checkout,
  book,
  subscribe,
  reload,
  addMoney,
  topUp,
  order,
  rent,
  support,
  contribute,
  tip,
  continueAction,
}

enum ApplePayButtonStyle { automatic, white, whiteOutline, black }

sealed class PaymentMethodType {
  const PaymentMethodType._();

  const factory PaymentMethodType.paymentMethodList() = PaymentMethodListType._;

  const factory PaymentMethodType.googlePay({
    GooglePayButtonCta cta,
    GooglePayButtonTheme theme,
    int cornerRadius,
  }) = GooglePayType._;

  const factory PaymentMethodType.applePay({
    ApplePayButtonType buttonType,
    ApplePayButtonStyle buttonStyle,
  }) = ApplePayType._;
}

final class PaymentMethodListType extends PaymentMethodType {
  const PaymentMethodListType._() : super._();

  @override
  bool operator ==(Object other) => other is PaymentMethodListType;

  @override
  int get hashCode => (PaymentMethodListType).hashCode;
}

final class GooglePayType extends PaymentMethodType {
  const GooglePayType._({
    this.cta = GooglePayButtonCta.pay,
    this.theme = GooglePayButtonTheme.dark,
    this.cornerRadius = 30,
  }) : super._();

  final GooglePayButtonCta cta;
  final GooglePayButtonTheme theme;
  final int cornerRadius;

  @override
  bool operator ==(Object other) =>
      other is GooglePayType &&
      other.cta == cta &&
      other.theme == theme &&
      other.cornerRadius == cornerRadius;

  @override
  int get hashCode => Object.hash(GooglePayType, cta, theme, cornerRadius);
}

final class ApplePayType extends PaymentMethodType {
  const ApplePayType._({
    this.buttonType = ApplePayButtonType.plain,
    this.buttonStyle = ApplePayButtonStyle.automatic,
  }) : super._();

  final ApplePayButtonType buttonType;
  final ApplePayButtonStyle buttonStyle;

  @override
  bool operator ==(Object other) =>
      other is ApplePayType &&
      other.buttonType == buttonType &&
      other.buttonStyle == buttonStyle;

  @override
  int get hashCode => Object.hash(ApplePayType, buttonType, buttonStyle);
}
