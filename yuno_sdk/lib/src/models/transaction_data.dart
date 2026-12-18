enum CardType { credit, debit }

enum Gender { male, female, noBinary }

final class PaymentAmount {
  const PaymentAmount({required this.currency, required this.value});

  final String currency;
  final double value;
}

final class CardData {
  const CardData({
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
  final CardType? type;
  final String? brand;
}

final class InstallmentData {
  const InstallmentData({required this.id, required this.value});

  final String id;
  final int value;
}

final class ThreeDSecureData {
  const ThreeDSecureData({required this.setupId});

  final String setupId;
}

final class BankTransferData {
  const BankTransferData({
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

final class WalletData {
  const WalletData({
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

final class TicketData {
  const TicketData({this.benefitType});

  final String? benefitType;
}

final class Document {
  const Document({required this.documentType, required this.documentNumber});

  final String documentType;
  final String documentNumber;
}

final class Phone {
  const Phone({required this.countryCode, required this.number});

  final String countryCode;
  final String number;
}

final class Address {
  const Address({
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

final class CustomerData {
  const CustomerData({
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
  final Gender? gender;
  final String? dateOfBirth;
  final String? email;
  final String? nationality;
  final String? country;
  final Document? document;
  final Phone? phone;
  final Address? billingAddress;
  final Address? shippingAddress;
  final String? neighborhood;
}

final class TransactionData {
  const TransactionData({
    this.issuerId,
    this.vaultOnSuccess = false,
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
  final CardData? card;
  final InstallmentData? installment;
  final ThreeDSecureData? threeDSecure;
  final BankTransferData? bankTransfer;
  final WalletData? wallet;
  final TicketData? ticket;
  final CustomerData? customer;
  final PaymentAmount? amount;
}
