import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yuno/src/internal/yuno_bridge.dart';
import 'package:yuno/src/messages.g.dart';
import 'package:yuno/yuno.dart';

import 'helpers/test_bridge.dart';

void main() {
  late MockYunoHostApi host;
  late TestController controller;

  setUpAll(registerPayloadFallbacks);
  setUp(() {
    host = installMockHost();
    controller = TestController();
  });
  tearDown(() => YunoBridge.instance.resetForTesting());

  test('start creates the transaction on native once and forwards the payment',
      () async {
    final transaction = Transaction(
      TransactionConfig.payment(
        checkoutSession: 'checkout_1',
        countryCode: 'BR',
        language: 'pt',
        appearance: const Appearance(accentColor: Color(0xFF112233)),
        controller: controller,
        showStatusScreen: true,
        autoContinuePayment: false,
        saveCardEnabled: true,
      ),
    );

    await transaction.start(cardSelected);
    await transaction.start(
      const PaymentMethodSelected(type: 'PIX', vaultedToken: 'vault_1'),
    );

    final config = verify(() => host.createTransaction(any(), captureAny()))
        .captured
        .single as TransactionConfigPayload;
    expect(config.checkoutSession, 'checkout_1');
    expect(config.customerSession, isNull);
    expect(config.countryCode, 'BR');
    expect(config.language, 'pt');
    expect(config.appearance?.accentColor, 0xFF112233);
    expect(config.showStatusScreen, isTrue);
    expect(config.autoContinuePayment, isFalse);
    expect(config.saveCardEnabled, isTrue);

    final started = verify(() => host.start(any(), captureAny())).captured;
    expect(started, hasLength(2));
    final first = started.first as PaymentMethodSelectedPayload;
    expect(first.type, 'CARD');
    expect(first.transactionData?.card?.holderName, 'JOHN DOE');
    expect(first.selectionSource, isNull);
    final second = started.last as PaymentMethodSelectedPayload;
    expect(second.type, 'PIX');
    expect(second.vaultedToken, 'vault_1');
  });

  test('enrollment config sends the customer session with payment defaults',
      () async {
    final transaction = Transaction(
      TransactionConfig.enrollment(
        customerSession: 'customer_1',
        countryCode: 'MX',
        controller: controller,
      ),
    );

    await transaction.start(const PaymentMethodSelected(type: 'CARD'));

    final config = verify(() => host.createTransaction(any(), captureAny()))
        .captured
        .single as TransactionConfigPayload;
    expect(config.customerSession, 'customer_1');
    expect(config.checkoutSession, isNull);
    expect(config.autoContinuePayment, isTrue);
    expect(config.saveCardEnabled, isFalse);
    expect(config.showStatusScreen, isFalse);
  });

  test('startSplit forwards every selection in order', () async {
    final transaction = Transaction(paymentConfig(controller));
    const first = PaymentMethodSelected(
      type: 'CARD',
      transactionData: TransactionData(
        amount: PaymentAmount(currency: 'BRL', value: 60.5),
      ),
    );
    const second = PaymentMethodSelected(
      type: 'CARD',
      vaultedToken: 'vault_2',
      transactionData: TransactionData(
        amount: PaymentAmount(currency: 'BRL', value: 39.5),
      ),
    );

    await transaction.startSplit([first, second]);

    final payloads = verify(() => host.startSplit(any(), captureAny()))
        .captured
        .single as List<PaymentMethodSelectedPayload>;
    expect(payloads.map((p) => p.transactionData?.amount?.value), [60.5, 39.5]);
    expect(payloads.last.vaultedToken, 'vault_2');
  });

  test('handleDeeplink forwards the uri to the transaction on native',
      () async {
    when(() => host.transactionHandleDeeplink(any(), any()))
        .thenAnswer((_) async => true);
    final transaction = Transaction(paymentConfig(controller));

    final handled =
        await transaction.handleDeeplink(Uri.parse('myapp://yuno?ott=abc'));

    expect(handled, isTrue);
    verify(() => host.transactionHandleDeeplink(any(), 'myapp://yuno?ott=abc'))
        .called(1);
  });

  test('getPaymentMethodsViews keys the handles by type and keeps nulls',
      () async {
    when(() => host.getPaymentMethodsViews(any(), any()))
        .thenAnswer((_) async => ['view_list', null]);
    final transaction = Transaction(paymentConfig(controller));
    final types = [
      const PaymentMethodType.paymentMethodList(),
      const PaymentMethodType.googlePay(cta: GooglePayButtonCta.buy),
    ];

    final views =
        await transaction.getPaymentMethodsViews(types, TestListController());

    expect(views, hasLength(2));
    expect(views[const PaymentMethodType.paymentMethodList()]?.viewId,
        'view_list');
    expect(views.containsKey(types.last), isTrue);
    expect(views[types.last], isNull);
    final sent = verify(() => host.getPaymentMethodsViews(any(), captureAny()))
        .captured
        .single as List<PaymentMethodTypePayload>;
    expect(sent.first.kind, PaymentMethodKindPayload.paymentMethodList);
    expect(sent.last.kind, PaymentMethodKindPayload.googlePay);
    expect(sent.last.googlePayCta, GooglePayButtonCtaPayload.buy);
    expect(sent.last.googlePayCornerRadius, 30);
  });

  test('dispose releases the native transaction only if it was created',
      () async {
    final untouched = Transaction(paymentConfig(controller));
    await untouched.dispose();
    verifyNever(() => host.disposeTransaction(any()));

    final started = Transaction(paymentConfig(controller));
    final id = await startedTransactionId(host, started);
    await started.dispose();
    await started.dispose();

    verify(() => host.disposeTransaction(id)).called(1);
    expect(() => started.start(cardSelected), throwsStateError);
  });

  test('creating a second Transaction before disposing the first asserts',
      () async {
    final first = Transaction(paymentConfig(controller));

    expect(() => Transaction(paymentConfig(controller)), throwsAssertionError);

    await first.dispose();
    expect(() => Transaction(paymentConfig(controller)), returnsNormally);
  });

  test('a failed native creation is retried on the next call', () async {
    var attempts = 0;
    when(() => host.createTransaction(any(), any())).thenAnswer((_) async {
      attempts++;
      if (attempts == 1) {
        throw PlatformException(code: YunoErrorCodes.notInitialized);
      }
    });
    final transaction = Transaction(paymentConfig(controller));

    await expectLater(
      transaction.start(cardSelected),
      throwsA(isA<PlatformException>()),
    );
    await transaction.start(cardSelected);

    expect(attempts, 2);
    verify(() => host.start(any(), any())).called(1);
  });
}
