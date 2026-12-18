import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:yuno/src/internal/payload_mappers.dart';
import 'package:yuno/src/messages.g.dart';
import 'package:yuno/yuno.dart';

void main() {
  group('colors', () {
    test('argb32 keeps the full 32-bit value', () {
      expect(argb32(const Color(0x80112233)), 0x80112233);
      expect(argb32(const Color(0xFF00FF00)), 0xFF00FF00);
      expect(argb32(const Color(0x00000000)), 0);
    });

    test('Appearance maps every color and the font family', () {
      const appearance = Appearance(
        fontFamily: 'Inter',
        accentColor: Color(0xFF000001),
        buttonBackgroundColor: Color(0xFF000002),
        buttonTitleColor: Color(0xFF000003),
        buttonBorderColor: Color(0xFF000004),
        secondaryButtonBackgroundColor: Color(0xFF000005),
        secondaryButtonTitleColor: Color(0xFF000006),
        secondaryButtonBorderColor: Color(0xFF000007),
        disableButtonBackgroundColor: Color(0xFF000008),
        disableButtonTitleColor: Color(0xFF000009),
        checkboxColor: Color(0xFF00000A),
      );

      final payload = appearance.toPayload();

      expect(payload.fontFamily, 'Inter');
      expect(
        [
          payload.accentColor,
          payload.buttonBackgroundColor,
          payload.buttonTitleColor,
          payload.buttonBorderColor,
          payload.secondaryButtonBackgroundColor,
          payload.secondaryButtonTitleColor,
          payload.secondaryButtonBorderColor,
          payload.disableButtonBackgroundColor,
          payload.disableButtonTitleColor,
          payload.checkboxColor,
        ],
        [for (var i = 1; i <= 10; i++) 0xFF000000 + i],
      );
      expect(const Appearance().toPayload().accentColor, isNull);
    });
  });

  group('PaymentMethodType', () {
    test('variants compare by value so they work as map keys', () {
      expect(
        const PaymentMethodType.paymentMethodList(),
        const PaymentMethodType.paymentMethodList(),
      );
      expect(
        const PaymentMethodType.googlePay(),
        const PaymentMethodType.googlePay(cta: GooglePayButtonCta.pay),
      );
      expect(
        const PaymentMethodType.googlePay(),
        isNot(const PaymentMethodType.googlePay(cornerRadius: 8)),
      );
      expect(
        const PaymentMethodType.applePay(),
        isNot(const PaymentMethodType.applePay(
          buttonStyle: ApplePayButtonStyle.black,
        )),
      );
      expect(
        const PaymentMethodType.applePay().hashCode,
        const PaymentMethodType.applePay().hashCode,
      );
    });

    test('maps each variant with its options', () {
      final list = const PaymentMethodType.paymentMethodList().toPayload();
      final google = const PaymentMethodType.googlePay(
        cta: GooglePayButtonCta.checkout,
        theme: GooglePayButtonTheme.light,
        cornerRadius: 4,
      ).toPayload();
      final apple = const PaymentMethodType.applePay(
        buttonType: ApplePayButtonType.continueAction,
        buttonStyle: ApplePayButtonStyle.whiteOutline,
      ).toPayload();

      expect(list.kind, PaymentMethodKindPayload.paymentMethodList);
      expect(list.googlePayCta, isNull);
      expect(google.kind, PaymentMethodKindPayload.googlePay);
      expect(google.googlePayCta, GooglePayButtonCtaPayload.checkout);
      expect(google.googlePayTheme, GooglePayButtonThemePayload.light);
      expect(google.googlePayCornerRadius, 4);
      expect(apple.kind, PaymentMethodKindPayload.applePay);
      expect(
          apple.applePayButtonType, ApplePayButtonTypePayload.continueAction);
      expect(
          apple.applePayButtonStyle, ApplePayButtonStylePayload.whiteOutline);
    });

    test('every public enum value has a payload counterpart', () {
      for (final value in ApplePayButtonType.values) {
        expect(ApplePayButtonTypePayload.values.byName(value.name).name,
            value.name);
      }
      for (final value in ApplePayButtonStyle.values) {
        expect(ApplePayButtonStylePayload.values.byName(value.name).name,
            value.name);
      }
      for (final value in GooglePayButtonCta.values) {
        expect(GooglePayButtonCtaPayload.values.byName(value.name).name,
            value.name);
      }
      for (final value in GooglePayButtonTheme.values) {
        expect(GooglePayButtonThemePayload.values.byName(value.name).name,
            value.name);
      }
      for (final value in CardType.values) {
        expect(CardTypePayload.values.byName(value.name).name, value.name);
      }
      for (final value in Gender.values) {
        expect(GenderPayload.values.byName(value.name).name, value.name);
      }
      for (final value in SelectionSource.values) {
        expect(
            SelectionSourcePayload.values.byName(value.name).name, value.name);
      }
    });
  });

  group('TransactionData', () {
    test('round-trips through the payload', () {
      const data = TransactionData(
        issuerId: 'issuer_1',
        vaultOnSuccess: true,
        card: CardData(
          number: '4111111111111111',
          securityCode: '123',
          expirationMonth: 12,
          expirationYear: 30,
          holderName: 'JOHN DOE',
          type: CardType.credit,
          brand: 'VISA',
        ),
        installment: InstallmentData(id: 'inst_1', value: 3),
        threeDSecure: ThreeDSecureData(setupId: 'setup_1'),
        bankTransfer: BankTransferData(accountNumber: '123', routingId: '001'),
        wallet: WalletData(
          thirdPartyToken: 'tpt',
          providerResponse: {'status': 'ok'},
        ),
        ticket: TicketData(benefitType: 'MEAL'),
        customer: CustomerData(
          firstName: 'John',
          gender: Gender.female,
          document: Document(documentType: 'CC', documentNumber: '1'),
          phone: Phone(countryCode: '57', number: '3000000000'),
          billingAddress: Address(city: 'Bogotá', zipCode: '110111'),
        ),
        amount: PaymentAmount(currency: 'COP', value: 10.5),
      );

      final payload = data.toPayload();
      final restored = payload.toModel();

      expect(payload.card?.type, CardTypePayload.credit);
      expect(payload.customer?.gender, GenderPayload.female);
      expect(restored.issuerId, 'issuer_1');
      expect(restored.vaultOnSuccess, isTrue);
      expect(restored.card?.expirationYear, 30);
      expect(restored.card?.type, CardType.credit);
      expect(restored.installment?.value, 3);
      expect(restored.threeDSecure?.setupId, 'setup_1');
      expect(restored.bankTransfer?.routingId, '001');
      expect(restored.wallet?.thirdPartyToken, 'tpt');
      expect(restored.wallet?.providerResponse, {'status': 'ok'});
      expect(restored.ticket?.benefitType, 'MEAL');
      expect(restored.customer?.gender, Gender.female);
      expect(restored.customer?.document?.documentNumber, '1');
      expect(restored.customer?.phone?.number, '3000000000');
      expect(restored.customer?.billingAddress?.city, 'Bogotá');
      expect(restored.amount?.value, 10.5);
    });

    test('defaults keep vaultOnSuccess false and nested objects null', () {
      final payload = const TransactionData().toPayload();

      expect(payload.vaultOnSuccess, isFalse);
      expect(payload.card, isNull);
      expect(payload.amount, isNull);
    });
  });

  test('TransactionViewStep maps the native casing', () {
    expect(TransactionViewStepPayload.form.toModel(), TransactionViewStep.FORM);
    expect(TransactionViewStepPayload.action.toModel(),
        TransactionViewStep.ACTION);
  });

  test('PaymentMethodSelected from native keeps the selection source', () {
    final selected = PaymentMethodSelectedPayload(
      type: 'CARD',
      selectionSource: SelectionSourcePayload.auto,
    ).toModel();

    expect(selected.selectionSource, SelectionSource.auto);
    expect(selected.toPayload().selectionSource, SelectionSourcePayload.auto);
    expect(const PaymentMethodSelected(type: 'CARD').selectionSource, isNull);
    expect(
      const PaymentMethodSelected(type: 'CARD').toPayload().selectionSource,
      isNull,
    );
  });
}
