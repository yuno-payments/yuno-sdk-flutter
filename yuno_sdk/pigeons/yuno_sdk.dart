@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/messages.g.dart',
    swiftOut: 'ios/yuno/Sources/yuno/Messages.g.swift',
    kotlinOut:
        'android/src/main/kotlin/com/yuno_flutter/yuno_sdk_android/Messages.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.yuno_flutter.yuno_sdk_android'),
    dartPackageName: 'yuno',
  ),
)
library;

import 'package:pigeon/pigeon.dart';

enum PaymentMethodKindPayload { paymentMethodList, googlePay, applePay }

enum GooglePayButtonCtaPayload {
  buy,
  book,
  checkout,
  donate,
  order,
  pay,
  subscribe,
  plain,
}

enum GooglePayButtonThemePayload { dark, light }

enum ApplePayButtonTypePayload {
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

enum ApplePayButtonStylePayload { automatic, white, whiteOutline, black }

enum TransactionViewStepPayload { form, action }

enum SelectionSourcePayload { auto, user }

enum CardTypePayload { credit, debit }

enum GenderPayload { male, female, noBinary }

class AppearancePayload {
  AppearancePayload({
    this.fontFamily,
    this.accentColor,
    this.buttonBackgroundColor,
    this.buttonTitleColor,
    this.buttonBorderColor,
    this.secondaryButtonBackgroundColor,
    this.secondaryButtonTitleColor,
    this.secondaryButtonBorderColor,
    this.disableButtonBackgroundColor,
    this.disableButtonTitleColor,
    this.checkboxColor,
  });

  final String? fontFamily;
  final int? accentColor;
  final int? buttonBackgroundColor;
  final int? buttonTitleColor;
  final int? buttonBorderColor;
  final int? secondaryButtonBackgroundColor;
  final int? secondaryButtonTitleColor;
  final int? secondaryButtonBorderColor;
  final int? disableButtonBackgroundColor;
  final int? disableButtonTitleColor;
  final int? checkboxColor;
}

class TransactionConfigPayload {
  TransactionConfigPayload({
    this.checkoutSession,
    this.customerSession,
    required this.countryCode,
    this.language,
    this.appearance,
    required this.showStatusScreen,
    required this.autoContinuePayment,
    required this.saveCardEnabled,
  });

  final String? checkoutSession;
  final String? customerSession;
  final String countryCode;
  final String? language;
  final AppearancePayload? appearance;
  final bool showStatusScreen;
  final bool autoContinuePayment;
  final bool saveCardEnabled;
}

class PaymentMethodTypePayload {
  PaymentMethodTypePayload({
    required this.kind,
    this.googlePayCta,
    this.googlePayTheme,
    this.googlePayCornerRadius,
    this.applePayButtonType,
    this.applePayButtonStyle,
  });

  final PaymentMethodKindPayload kind;
  final GooglePayButtonCtaPayload? googlePayCta;
  final GooglePayButtonThemePayload? googlePayTheme;
  final int? googlePayCornerRadius;
  final ApplePayButtonTypePayload? applePayButtonType;
  final ApplePayButtonStylePayload? applePayButtonStyle;
}

class PaymentAmountPayload {
  PaymentAmountPayload({required this.currency, required this.value});

  final String currency;
  final double value;
}

class CardDataPayload {
  CardDataPayload({
    this.number,
    this.securityCode,
    this.expirationMonth,
    this.expirationYear,
    this.holderName,
    this.type,
    this.brand,
  });

  final String? number;
  final String? securityCode;
  final int? expirationMonth;
  final int? expirationYear;
  final String? holderName;
  final CardTypePayload? type;
  final String? brand;
}

class InstallmentDataPayload {
  InstallmentDataPayload({required this.id, required this.value});

  final String id;
  final int value;
}

class ThreeDSecureDataPayload {
  ThreeDSecureDataPayload({required this.setupId});

  final String setupId;
}

class BankTransferDataPayload {
  BankTransferDataPayload({
    this.beneficiaryName,
    this.accountNumber,
    this.routingId,
    this.accountType,
    this.accountHolderType,
  });

  final String? beneficiaryName;
  final String? accountNumber;
  final String? routingId;
  final String? accountType;
  final String? accountHolderType;
}

class WalletDataPayload {
  WalletDataPayload({
    this.token,
    this.integrationCode,
    this.providerResponse,
    this.accountIntegrationCode,
    this.integrationType,
    this.checkoutResponse,
    this.thirdPartyToken,
    this.flowId,
    this.merchantTransactionId,
  });

  final String? token;
  final String? integrationCode;
  final Map<String, Object?>? providerResponse;
  final String? accountIntegrationCode;
  final String? integrationType;
  final String? checkoutResponse;
  final String? thirdPartyToken;
  final String? flowId;
  final String? merchantTransactionId;
}

class TicketDataPayload {
  TicketDataPayload({this.benefitType});

  final String? benefitType;
}

class DocumentPayload {
  DocumentPayload({required this.documentType, required this.documentNumber});

  final String documentType;
  final String documentNumber;
}

class PhonePayload {
  PhonePayload({required this.countryCode, required this.number});

  final String countryCode;
  final String number;
}

class AddressPayload {
  AddressPayload({
    this.addressLine1,
    this.addressLine2,
    this.city,
    this.country,
    this.state,
    this.zipCode,
    this.neighborhood,
  });

  final String? addressLine1;
  final String? addressLine2;
  final String? city;
  final String? country;
  final String? state;
  final String? zipCode;
  final String? neighborhood;
}

class CustomerDataPayload {
  CustomerDataPayload({
    this.id,
    this.merchantCustomerId,
    this.firstName,
    this.lastName,
    this.gender,
    this.dateOfBirth,
    this.email,
    this.nationality,
    this.country,
    this.document,
    this.phone,
    this.billingAddress,
    this.shippingAddress,
    this.neighborhood,
  });

  final String? id;
  final String? merchantCustomerId;
  final String? firstName;
  final String? lastName;
  final GenderPayload? gender;
  final String? dateOfBirth;
  final String? email;
  final String? nationality;
  final String? country;
  final DocumentPayload? document;
  final PhonePayload? phone;
  final AddressPayload? billingAddress;
  final AddressPayload? shippingAddress;
  final String? neighborhood;
}

class TransactionDataPayload {
  TransactionDataPayload({
    this.issuerId,
    required this.vaultOnSuccess,
    this.card,
    this.installment,
    this.threeDSecure,
    this.bankTransfer,
    this.wallet,
    this.ticket,
    this.customer,
    this.amount,
  });

  final String? issuerId;
  final bool vaultOnSuccess;
  final CardDataPayload? card;
  final InstallmentDataPayload? installment;
  final ThreeDSecureDataPayload? threeDSecure;
  final BankTransferDataPayload? bankTransfer;
  final WalletDataPayload? wallet;
  final TicketDataPayload? ticket;
  final CustomerDataPayload? customer;
  final PaymentAmountPayload? amount;
}

class PaymentMethodSelectedPayload {
  PaymentMethodSelectedPayload({
    required this.type,
    this.vaultedToken,
    this.transactionData,
    this.selectionSource,
  });

  final String type;
  final String? vaultedToken;
  final TransactionDataPayload? transactionData;
  final SelectionSourcePayload? selectionSource;
}

class StatusMessagePayload {
  StatusMessagePayload({
    required this.source,
    this.code,
    this.reason,
    this.context,
    this.raw,
  });

  final String source;
  final String? code;
  final String? reason;
  final String? context;
  final String? raw;
}

class TransactionStatusPayload {
  TransactionStatusPayload(
      {required this.status, this.substatus, this.message});

  final String status;
  final String? substatus;
  final StatusMessagePayload? message;
}

class InstallmentAmountPayload {
  InstallmentAmountPayload({
    required this.currency,
    required this.value,
    required this.totalValue,
  });

  final String currency;
  final String value;
  final String totalValue;
}

class InstallmentSelectedPayload {
  InstallmentSelectedPayload({
    required this.installment,
    required this.label,
    this.amount,
    this.additionalData,
    this.isMerchantInstallment,
  });

  final int installment;
  final String label;
  final InstallmentAmountPayload? amount;
  final Map<String, Object?>? additionalData;
  final bool? isMerchantInstallment;
}

class CardInfoPayload {
  CardInfoPayload({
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
}

class ShippingAddressPayload {
  ShippingAddressPayload({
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

class ShippingInfoPayload {
  ShippingInfoPayload({required this.shippingAddress});

  final ShippingAddressPayload shippingAddress;
}

class SummaryAmountPayload {
  SummaryAmountPayload({required this.currency, required this.value});

  final String currency;
  final double value;
}

class SummaryItemPayload {
  SummaryItemPayload({
    required this.id,
    required this.label,
    required this.amount,
  });

  final String id;
  final String label;
  final SummaryAmountPayload amount;
}

class DeliveryEstimatePayload {
  DeliveryEstimatePayload({required this.from, required this.to});

  final String from;
  final String to;
}

class ShippingMethodPayload {
  ShippingMethodPayload({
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
  final SummaryAmountPayload amount;
  final DeliveryEstimatePayload? deliveryEstimate;
  final List<SummaryItemPayload> summaryItems;
}

class ShippingErrorPayload {
  ShippingErrorPayload({required this.code, required this.message});

  final String code;
  final String message;
}

class ShippingUpdatePayload {
  ShippingUpdatePayload({this.errors, this.summaryItems, this.shippingMethods});

  final List<ShippingErrorPayload>? errors;
  final List<SummaryItemPayload>? summaryItems;
  final List<ShippingMethodPayload>? shippingMethods;
}

@HostApi()
abstract class YunoHostApi {
  @async
  void initialize(String apiKey);

  bool handleDeeplink(String url);

  void defaultShowLoading(bool isLoading);

  void createTransaction(String transactionId, TransactionConfigPayload config);

  @async
  void start(
      String transactionId, PaymentMethodSelectedPayload paymentSelected);

  @async
  void startSplit(
    String transactionId,
    List<PaymentMethodSelectedPayload> paymentsSelected,
  );

  bool transactionHandleDeeplink(String transactionId, String url);

  List<String?> getPaymentMethodsViews(
    String transactionId,
    List<PaymentMethodTypePayload> types,
  );

  void disposeTransaction(String transactionId);

  void submitProcess(String processId);

  void showDefaultView(String processId);

  @async
  void runDefaultCreatePayment(String requestId);

  void completeCreatePayment(String requestId, String? errorMessage);

  void completeShippingAddress(String requestId, ShippingUpdatePayload? update);
}

@FlutterApi()
abstract class YunoFlutterApi {
  void onStatus(String transactionId, TransactionStatusPayload status);

  void showView(
    String transactionId,
    String? viewId,
    String processId,
    TransactionViewStepPayload step,
  );

  void showLoading(String transactionId, bool isLoading);

  void createPayment(
    String transactionId,
    String requestId,
    Map<String, Object?> token,
  );

  void onInstallmentSelected(
    String transactionId,
    InstallmentSelectedPayload? installment,
  );

  void onCardInfoChanged(String transactionId, CardInfoPayload? cardInfo);

  void onShippingAddressChanged(
    String transactionId,
    String requestId,
    String paymentMethodType,
    ShippingInfoPayload shippingInfo,
  );

  void onPaymentSelected(
    String transactionId,
    PaymentMethodSelectedPayload paymentSelected,
  );

  void onHeightChange(String viewId, double newHeight);

  void onUnenroll(String transactionId, bool success);
}
