import 'dart:ui';

import 'package:meta/meta.dart';

import '../messages.g.dart';
import '../models/appearance.dart';
import '../models/card_info.dart';
import '../models/installment_selected.dart';
import '../models/payment_method_selected.dart';
import '../models/payment_method_type.dart';
import '../models/shipping.dart';
import '../models/transaction_data.dart';
import '../models/transaction_status.dart';
import '../models/transaction_view_step.dart';
import '../transaction_config.dart';

@internal
int argb32(Color color) =>
    (_channel(color.a) << 24) |
    (_channel(color.r) << 16) |
    (_channel(color.g) << 8) |
    _channel(color.b);

int _channel(double value) => (value * 255).round().clamp(0, 255);

@internal
extension TransactionConfigPayloadMapper on TransactionConfig {
  TransactionConfigPayload toPayload() => TransactionConfigPayload(
        checkoutSession: checkoutSession,
        customerSession: customerSession,
        countryCode: countryCode,
        language: language,
        appearance: appearance?.toPayload(),
        showStatusScreen: showStatusScreen,
        autoContinuePayment: autoContinuePayment,
        saveCardEnabled: saveCardEnabled,
      );
}

@internal
extension AppearancePayloadMapper on Appearance {
  AppearancePayload toPayload() => AppearancePayload(
        fontFamily: fontFamily,
        accentColor: _argb(accentColor),
        buttonBackgroundColor: _argb(buttonBackgroundColor),
        buttonTitleColor: _argb(buttonTitleColor),
        buttonBorderColor: _argb(buttonBorderColor),
        secondaryButtonBackgroundColor: _argb(secondaryButtonBackgroundColor),
        secondaryButtonTitleColor: _argb(secondaryButtonTitleColor),
        secondaryButtonBorderColor: _argb(secondaryButtonBorderColor),
        disableButtonBackgroundColor: _argb(disableButtonBackgroundColor),
        disableButtonTitleColor: _argb(disableButtonTitleColor),
        checkboxColor: _argb(checkboxColor),
      );
}

int? _argb(Color? color) => color == null ? null : argb32(color);

@internal
extension PaymentMethodTypePayloadMapper on PaymentMethodType {
  PaymentMethodTypePayload toPayload() => switch (this) {
        PaymentMethodListType() => PaymentMethodTypePayload(
            kind: PaymentMethodKindPayload.paymentMethodList,
          ),
        GooglePayType(:final cta, :final theme, :final cornerRadius) =>
          PaymentMethodTypePayload(
            kind: PaymentMethodKindPayload.googlePay,
            googlePayCta: GooglePayButtonCtaPayload.values.byName(cta.name),
            googlePayTheme:
                GooglePayButtonThemePayload.values.byName(theme.name),
            googlePayCornerRadius: cornerRadius,
          ),
        ApplePayType(:final buttonType, :final buttonStyle) =>
          PaymentMethodTypePayload(
            kind: PaymentMethodKindPayload.applePay,
            applePayButtonType:
                ApplePayButtonTypePayload.values.byName(buttonType.name),
            applePayButtonStyle:
                ApplePayButtonStylePayload.values.byName(buttonStyle.name),
          ),
      };
}

@internal
extension PaymentMethodSelectedPayloadMapper on PaymentMethodSelected {
  PaymentMethodSelectedPayload toPayload() => PaymentMethodSelectedPayload(
        type: type,
        vaultedToken: vaultedToken,
        transactionData: transactionData?.toPayload(),
        selectionSource: selectionSource == null
            ? null
            : SelectionSourcePayload.values.byName(selectionSource!.name),
      );
}

@internal
extension PaymentMethodSelectedModelMapper on PaymentMethodSelectedPayload {
  PaymentMethodSelected toModel() => PaymentMethodSelected.fromNative(
        type: type,
        vaultedToken: vaultedToken,
        transactionData: transactionData?.toModel(),
        selectionSource: selectionSource == null
            ? null
            : SelectionSource.values.byName(selectionSource!.name),
      );
}

@internal
extension TransactionDataPayloadMapper on TransactionData {
  TransactionDataPayload toPayload() => TransactionDataPayload(
        issuerId: issuerId,
        vaultOnSuccess: vaultOnSuccess,
        card: card?.toPayload(),
        installment: installment?.toPayload(),
        threeDSecure: threeDSecure?.toPayload(),
        bankTransfer: bankTransfer?.toPayload(),
        wallet: wallet?.toPayload(),
        ticket: ticket?.toPayload(),
        customer: customer?.toPayload(),
        amount: amount?.toPayload(),
      );
}

@internal
extension TransactionDataModelMapper on TransactionDataPayload {
  TransactionData toModel() => TransactionData(
        issuerId: issuerId,
        vaultOnSuccess: vaultOnSuccess,
        card: card?.toModel(),
        installment: installment?.toModel(),
        threeDSecure: threeDSecure?.toModel(),
        bankTransfer: bankTransfer?.toModel(),
        wallet: wallet?.toModel(),
        ticket: ticket?.toModel(),
        customer: customer?.toModel(),
        amount: amount?.toModel(),
      );
}

@internal
extension CardDataPayloadMapper on CardData {
  CardDataPayload toPayload() => CardDataPayload(
        number: number,
        securityCode: securityCode,
        expirationMonth: expirationMonth,
        expirationYear: expirationYear,
        holderName: holderName,
        type: type == null ? null : CardTypePayload.values.byName(type!.name),
        brand: brand,
      );
}

@internal
extension CardDataModelMapper on CardDataPayload {
  CardData toModel() => CardData(
        number: number,
        securityCode: securityCode,
        expirationMonth: expirationMonth,
        expirationYear: expirationYear,
        holderName: holderName,
        type: type == null ? null : CardType.values.byName(type!.name),
        brand: brand,
      );
}

@internal
extension InstallmentDataPayloadMapper on InstallmentData {
  InstallmentDataPayload toPayload() =>
      InstallmentDataPayload(id: id, value: value);
}

@internal
extension InstallmentDataModelMapper on InstallmentDataPayload {
  InstallmentData toModel() => InstallmentData(id: id, value: value);
}

@internal
extension ThreeDSecureDataPayloadMapper on ThreeDSecureData {
  ThreeDSecureDataPayload toPayload() =>
      ThreeDSecureDataPayload(setupId: setupId);
}

@internal
extension ThreeDSecureDataModelMapper on ThreeDSecureDataPayload {
  ThreeDSecureData toModel() => ThreeDSecureData(setupId: setupId);
}

@internal
extension BankTransferDataPayloadMapper on BankTransferData {
  BankTransferDataPayload toPayload() => BankTransferDataPayload(
        beneficiaryName: beneficiaryName,
        accountNumber: accountNumber,
        routingId: routingId,
        accountType: accountType,
        accountHolderType: accountHolderType,
      );
}

@internal
extension BankTransferDataModelMapper on BankTransferDataPayload {
  BankTransferData toModel() => BankTransferData(
        beneficiaryName: beneficiaryName,
        accountNumber: accountNumber,
        routingId: routingId,
        accountType: accountType,
        accountHolderType: accountHolderType,
      );
}

@internal
extension WalletDataPayloadMapper on WalletData {
  WalletDataPayload toPayload() => WalletDataPayload(
        token: token,
        integrationCode: integrationCode,
        providerResponse: providerResponse,
        accountIntegrationCode: accountIntegrationCode,
        integrationType: integrationType,
        checkoutResponse: checkoutResponse,
        thirdPartyToken: thirdPartyToken,
        flowId: flowId,
        merchantTransactionId: merchantTransactionId,
      );
}

@internal
extension WalletDataModelMapper on WalletDataPayload {
  WalletData toModel() => WalletData(
        token: token,
        integrationCode: integrationCode,
        providerResponse: providerResponse,
        accountIntegrationCode: accountIntegrationCode,
        integrationType: integrationType,
        checkoutResponse: checkoutResponse,
        thirdPartyToken: thirdPartyToken,
        flowId: flowId,
        merchantTransactionId: merchantTransactionId,
      );
}

@internal
extension TicketDataPayloadMapper on TicketData {
  TicketDataPayload toPayload() => TicketDataPayload(benefitType: benefitType);
}

@internal
extension TicketDataModelMapper on TicketDataPayload {
  TicketData toModel() => TicketData(benefitType: benefitType);
}

@internal
extension CustomerDataPayloadMapper on CustomerData {
  CustomerDataPayload toPayload() => CustomerDataPayload(
        id: id,
        merchantCustomerId: merchantCustomerId,
        firstName: firstName,
        lastName: lastName,
        gender:
            gender == null ? null : GenderPayload.values.byName(gender!.name),
        dateOfBirth: dateOfBirth,
        email: email,
        nationality: nationality,
        country: country,
        document: document?.toPayload(),
        phone: phone?.toPayload(),
        billingAddress: billingAddress?.toPayload(),
        shippingAddress: shippingAddress?.toPayload(),
        neighborhood: neighborhood,
      );
}

@internal
extension CustomerDataModelMapper on CustomerDataPayload {
  CustomerData toModel() => CustomerData(
        id: id,
        merchantCustomerId: merchantCustomerId,
        firstName: firstName,
        lastName: lastName,
        gender: gender == null ? null : Gender.values.byName(gender!.name),
        dateOfBirth: dateOfBirth,
        email: email,
        nationality: nationality,
        country: country,
        document: document?.toModel(),
        phone: phone?.toModel(),
        billingAddress: billingAddress?.toModel(),
        shippingAddress: shippingAddress?.toModel(),
        neighborhood: neighborhood,
      );
}

@internal
extension DocumentPayloadMapper on Document {
  DocumentPayload toPayload() => DocumentPayload(
      documentType: documentType, documentNumber: documentNumber);
}

@internal
extension DocumentModelMapper on DocumentPayload {
  Document toModel() =>
      Document(documentType: documentType, documentNumber: documentNumber);
}

@internal
extension PhonePayloadMapper on Phone {
  PhonePayload toPayload() =>
      PhonePayload(countryCode: countryCode, number: number);
}

@internal
extension PhoneModelMapper on PhonePayload {
  Phone toModel() => Phone(countryCode: countryCode, number: number);
}

@internal
extension AddressPayloadMapper on Address {
  AddressPayload toPayload() => AddressPayload(
        addressLine1: addressLine1,
        addressLine2: addressLine2,
        city: city,
        country: country,
        state: state,
        zipCode: zipCode,
        neighborhood: neighborhood,
      );
}

@internal
extension AddressModelMapper on AddressPayload {
  Address toModel() => Address(
        addressLine1: addressLine1,
        addressLine2: addressLine2,
        city: city,
        country: country,
        state: state,
        zipCode: zipCode,
        neighborhood: neighborhood,
      );
}

@internal
extension PaymentAmountPayloadMapper on PaymentAmount {
  PaymentAmountPayload toPayload() =>
      PaymentAmountPayload(currency: currency, value: value);
}

@internal
extension PaymentAmountModelMapper on PaymentAmountPayload {
  PaymentAmount toModel() => PaymentAmount(currency: currency, value: value);
}

@internal
extension TransactionStatusModelMapper on TransactionStatusPayload {
  TransactionStatus toModel() => TransactionStatus(
        status: status,
        substatus: substatus,
        message: message?.toModel(),
      );
}

@internal
extension StatusMessageModelMapper on StatusMessagePayload {
  StatusMessage toModel() => StatusMessage(
        source: source,
        code: code,
        reason: reason,
        context: context,
        raw: raw,
      );
}

@internal
extension TransactionViewStepModelMapper on TransactionViewStepPayload {
  TransactionViewStep toModel() => switch (this) {
        TransactionViewStepPayload.form => TransactionViewStep.FORM,
        TransactionViewStepPayload.action => TransactionViewStep.ACTION,
      };
}

@internal
extension InstallmentSelectedModelMapper on InstallmentSelectedPayload {
  InstallmentSelected toModel() => InstallmentSelected(
        installment: installment,
        label: label,
        amount: amount == null
            ? null
            : InstallmentAmount(
                currency: amount!.currency,
                value: amount!.value,
                totalValue: amount!.totalValue,
              ),
        additionalData: additionalData,
        isMerchantInstallment: isMerchantInstallment,
      );
}

@internal
extension CardInfoModelMapper on CardInfoPayload {
  CardInfo toModel() => CardInfo(
        iin: iin,
        brand: brand,
        scheme: scheme,
        type: type,
        category: category,
        issuerName: issuerName,
        issuerCode: issuerCode,
        countryCode: countryCode,
        countryName: countryName,
      );
}

@internal
extension ShippingInfoModelMapper on ShippingInfoPayload {
  ShippingInfo toModel() => ShippingInfo(
        shippingAddress: ShippingAddress(
          city: shippingAddress.city,
          state: shippingAddress.state,
          postalCode: shippingAddress.postalCode,
          countryCode: shippingAddress.countryCode,
        ),
      );
}

@internal
extension ShippingUpdatePayloadMapper on ShippingUpdate {
  ShippingUpdatePayload toPayload() => ShippingUpdatePayload(
        errors: errors
            ?.map((e) => ShippingErrorPayload(code: e.code, message: e.message))
            .toList(),
        summaryItems: summaryItems?.map(_summaryItem).toList(),
        shippingMethods: shippingMethods
            ?.map(
              (method) => ShippingMethodPayload(
                id: method.id,
                label: method.label,
                detail: method.detail,
                amount: _summaryAmount(method.amount),
                deliveryEstimate: method.deliveryEstimate == null
                    ? null
                    : DeliveryEstimatePayload(
                        from: method.deliveryEstimate!.from,
                        to: method.deliveryEstimate!.to,
                      ),
                summaryItems: method.summaryItems.map(_summaryItem).toList(),
              ),
            )
            .toList(),
      );
}

SummaryItemPayload _summaryItem(SummaryItem item) => SummaryItemPayload(
      id: item.id,
      label: item.label,
      amount: _summaryAmount(item.amount),
    );

SummaryAmountPayload _summaryAmount(SummaryAmount amount) =>
    SummaryAmountPayload(currency: amount.currency, value: amount.value);
