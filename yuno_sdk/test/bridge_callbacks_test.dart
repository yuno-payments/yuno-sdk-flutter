import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yuno/src/internal/yuno_bridge.dart';
import 'package:yuno/src/messages.g.dart';
import 'package:yuno/yuno.dart';

import 'helpers/test_bridge.dart';

void main() {
  late MockYunoHostApi host;
  late YunoBridge bridge;

  setUpAll(registerPayloadFallbacks);
  setUp(() {
    host = installMockHost();
    bridge = YunoBridge.instance;
  });
  tearDown(() => YunoBridge.instance.resetForTesting());

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  group('onStatus', () {
    test('delivers the mapped status to the controller', () async {
      final controller = TestController();
      final transaction = Transaction(paymentConfig(controller));
      final id = await startedTransactionId(host, transaction);

      bridge.onStatus(
        id,
        TransactionStatusPayload(
          status: 'DECLINED',
          substatus: 'CLOSED_BY_USER',
          message: StatusMessagePayload(
            source: 'backend',
            code: 'DO_NOT_HONOR',
            reason: 'Issuer declined',
          ),
        ),
      );

      final status = controller.statuses.single;
      expect(status.status, TransactionStatuses.declined);
      expect(status.substatus, TransactionSubstatuses.closedByUser);
      expect(status.message?.source, StatusMessage.sourceBackend);
      expect(status.message?.code, 'DO_NOT_HONOR');
      expect(status.message?.reason, 'Issuer declined');
    });

    test('ignores a transaction that was disposed', () async {
      final controller = TestController();
      final transaction = Transaction(paymentConfig(controller));
      final id = await startedTransactionId(host, transaction);
      await transaction.dispose();

      bridge.onStatus(id, TransactionStatusPayload(status: 'SUCCEEDED'));

      expect(controller.statuses, isEmpty);
    });
  });

  group('showView', () {
    test('default implementation hands the process back to native', () async {
      final controller = TestController();
      final id = await startedTransactionId(
          host, Transaction(paymentConfig(controller)));

      bridge.showView(
          id, 'view_form', 'process_1', TransactionViewStepPayload.form);
      await settle();

      verify(() => host.showDefaultView('process_1')).called(1);
    });

    test('custom implementation receives the handle, process and step',
        () async {
      YunoViewHandle? receivedView;
      TransactionProcess? receivedProcess;
      TransactionViewStep? receivedStep;
      final controller = TestController(
        showViewHandler: (view, process, step) {
          receivedView = view;
          receivedProcess = process;
          receivedStep = step;
        },
      );
      final id = await startedTransactionId(
          host, Transaction(paymentConfig(controller)));

      bridge.showView(
          id, 'view_form', 'process_1', TransactionViewStepPayload.action);
      receivedProcess?.onSubmit();
      await settle();

      expect(receivedView?.viewId, 'view_form');
      expect(receivedStep, TransactionViewStep.ACTION);
      verify(() => host.submitProcess('process_1')).called(1);
      verifyNever(() => host.showDefaultView(any()));
    });

    test('passes a null view when native shows the step itself', () async {
      var called = false;
      YunoViewHandle? receivedView;
      final controller = TestController(
        showViewHandler: (view, process, step) {
          called = true;
          receivedView = view;
        },
      );
      final id = await startedTransactionId(
          host, Transaction(paymentConfig(controller)));

      bridge.showView(id, null, 'process_2', TransactionViewStepPayload.action);

      expect(called, isTrue);
      expect(receivedView, isNull);
    });

    test('submitting a process after dispose reports instead of throwing',
        () async {
      when(() => host.submitProcess(any())).thenAnswer(
        (_) async => throw PlatformException(
          code: YunoErrorCodes.transactionDisposed,
        ),
      );
      TransactionProcess? receivedProcess;
      final controller = TestController(
        showViewHandler: (view, process, step) => receivedProcess = process,
      );
      final transaction = Transaction(paymentConfig(controller));
      final id = await startedTransactionId(host, transaction);
      bridge.showView(id, null, 'process_3', TransactionViewStepPayload.form);
      await transaction.dispose();

      final reported = await captureReportedErrors(() async {
        receivedProcess?.onSubmit();
        await settle();
      });

      expect(reported.single.exception, isA<PlatformException>());
    });
  });

  group('showLoading', () {
    test('default implementation forwards to the native loader', () async {
      final id = await startedTransactionId(
          host, Transaction(paymentConfig(TestController())));

      bridge.showLoading(id, true);
      await settle();

      verify(() => host.defaultShowLoading(true)).called(1);
    });

    test('custom implementation keeps the flag in Dart', () async {
      bool? loading;
      final controller = TestController(
          showLoadingHandler: (isLoading) => loading = isLoading);
      final id = await startedTransactionId(
          host, Transaction(paymentConfig(controller)));

      bridge.showLoading(id, false);
      await settle();

      expect(loading, isFalse);
      verifyNever(() => host.defaultShowLoading(any()));
    });
  });

  group('createPayment', () {
    final token = <String, Object?>{
      'token': 'ott_1',
      'card_data': {'brand': 'VISA'},
    };

    test('completes the request when the merchant resolves', () async {
      OneTimeToken? received;
      final controller = TestController(
        createPaymentHandler: (token) async => received = token,
      );
      final id = await startedTransactionId(
          host, Transaction(paymentConfig(controller)));

      bridge.createPayment(id, 'request_1', token);
      await settle();

      expect(received, token);
      verify(() => host.completeCreatePayment('request_1', null)).called(1);
      verifyNever(() => host.runDefaultCreatePayment(any()));
    });

    test('completes the request with the error when the merchant throws',
        () async {
      final controller = TestController(
        createPaymentHandler: (_) async => throw StateError('backend down'),
      );
      final id = await startedTransactionId(
          host, Transaction(paymentConfig(controller)));

      bridge.createPayment(id, 'request_1', token);
      await settle();

      verify(
        () => host.completeCreatePayment(
          'request_1',
          any(that: contains('backend down')),
        ),
      ).called(1);
    });

    test('default implementation runs the native default once', () async {
      final id = await startedTransactionId(
          host, Transaction(paymentConfig(TestController())));

      bridge.createPayment(id, 'request_1', token);
      await settle();

      verify(() => host.runDefaultCreatePayment('request_1')).called(1);
      verifyNever(() => host.completeCreatePayment(any(), any()));
    });

    test('the merchant can defer to the default with the same token', () async {
      final controller = TestController(
        createPaymentHandler: (token) async {
          await Future<void>.delayed(Duration.zero);
          await SdkPayments.defaultCreatePayment(token);
        },
      );
      final id = await startedTransactionId(
          host, Transaction(paymentConfig(controller)));

      bridge.createPayment(id, 'request_1', token);
      await settle();
      await settle();

      verify(() => host.runDefaultCreatePayment('request_1')).called(1);
      verifyNever(() => host.completeCreatePayment(any(), any()));
    });

    test('a request for an unknown transaction is failed right away', () async {
      bridge.createPayment('tx_missing', 'request_9', token);
      await settle();

      verify(() =>
              host.completeCreatePayment('request_9', 'TRANSACTION_DISPOSED'))
          .called(1);
    });
  });

  group('onShippingAddressChanged', () {
    final info = ShippingInfoPayload(
      shippingAddress: ShippingAddressPayload(
        city: 'Bogotá',
        countryCode: 'CO',
        postalCode: '110111',
      ),
    );

    test('returns the merchant update to native', () async {
      String? receivedType;
      final controller = TestController(
        shippingHandler: (paymentMethodType, shippingInfo) async {
          receivedType = paymentMethodType;
          return const ShippingUpdate(
            summaryItems: [
              SummaryItem(
                id: 'total',
                label: 'Total',
                amount: SummaryAmount(currency: 'COP', value: 1000),
              ),
            ],
            shippingMethods: [
              ShippingMethod(
                id: 'express',
                label: 'Express',
                amount: SummaryAmount(currency: 'COP', value: 200),
                deliveryEstimate: DeliveryEstimate(from: '1', to: '2'),
                summaryItems: [],
              ),
            ],
          );
        },
      );
      final id = await startedTransactionId(
          host, Transaction(paymentConfig(controller)));

      bridge.onShippingAddressChanged(id, 'request_2', 'APPLE_PAY', info);
      await settle();

      expect(receivedType, 'APPLE_PAY');
      final update =
          verify(() => host.completeShippingAddress('request_2', captureAny()))
              .captured
              .single as ShippingUpdatePayload;
      expect(update.summaryItems?.single.amount.value, 1000);
      expect(update.shippingMethods?.single.deliveryEstimate?.to, '2');
      expect(update.shippingMethods?.single.summaryItems, isEmpty);
      expect(update.errors, isNull);
    });

    test('default implementation answers with no update', () async {
      final id = await startedTransactionId(
          host, Transaction(paymentConfig(TestController())));

      bridge.onShippingAddressChanged(id, 'request_2', 'GOOGLE_PAY', info);
      await settle();

      verify(() => host.completeShippingAddress('request_2', null)).called(1);
    });

    test('a throwing handler still answers native and reports the error',
        () async {
      final controller = TestController(
        shippingHandler: (_, __) async => throw StateError('no rates'),
      );
      final id = await startedTransactionId(
          host, Transaction(paymentConfig(controller)));

      final reported = await captureReportedErrors(() async {
        bridge.onShippingAddressChanged(id, 'request_2', 'APPLE_PAY', info);
        await settle();
      });

      verify(() => host.completeShippingAddress('request_2', null)).called(1);
      expect(reported.single.exception, isA<StateError>());
    });

    test('serializes error entries of the update', () async {
      final controller = TestController(
        shippingHandler: (_, __) async => const ShippingUpdate(
          errors: [
            ShippingError(code: 'UNSERVICEABLE', message: 'No delivery'),
          ],
        ),
      );
      final id = await startedTransactionId(
          host, Transaction(paymentConfig(controller)));

      bridge.onShippingAddressChanged(id, 'request_2', 'APPLE_PAY', info);
      await settle();

      final update =
          verify(() => host.completeShippingAddress('request_2', captureAny()))
              .captured
              .single as ShippingUpdatePayload;
      expect(update.errors?.single.code, 'UNSERVICEABLE');
      expect(update.summaryItems, isNull);
    });
  });

  group('payment list callbacks', () {
    test('selection, height and unenroll reach the list controller', () async {
      when(() => host.getPaymentMethodsViews(any(), any()))
          .thenAnswer((_) async => ['view_list']);
      final transaction = Transaction(paymentConfig(TestController()));
      final listController = TestListController();
      final views = await transaction.getPaymentMethodsViews(
        [const PaymentMethodType.paymentMethodList()],
        listController,
      );
      final id = verify(() => host.createTransaction(captureAny(), any()))
          .captured
          .single as String;
      final handle = views.values.single!;

      bridge.onPaymentSelected(
        id,
        PaymentMethodSelectedPayload(
          type: 'CARD',
          vaultedToken: 'vault_1',
          selectionSource: SelectionSourcePayload.user,
        ),
      );
      bridge.onHeightChange('view_list', 320);
      bridge.onUnenroll(id, true);

      expect(listController.selected.single.type, 'CARD');
      expect(listController.selected.single.vaultedToken, 'vault_1');
      expect(
          listController.selected.single.selectionSource, SelectionSource.user);
      expect(handle.height.value, 320);
      expect(listController.heights, [320]);
      expect(listController.unenrolls, [true]);
    });

    test('callbacks after dispose reach neither handle nor controller',
        () async {
      when(() => host.getPaymentMethodsViews(any(), any()))
          .thenAnswer((_) async => ['view_list']);
      final transaction = Transaction(paymentConfig(TestController()));
      final listController = TestListController();
      final views = await transaction.getPaymentMethodsViews(
        [const PaymentMethodType.paymentMethodList()],
        listController,
      );
      final id = verify(() => host.createTransaction(captureAny(), any()))
          .captured
          .single as String;
      final handle = views.values.single!;
      await transaction.dispose();

      bridge.onHeightChange('view_list', 999);
      bridge.onPaymentSelected(id, PaymentMethodSelectedPayload(type: 'CARD'));
      bridge.onUnenroll(id, true);

      expect(handle.height.value, 1);
      expect(listController.selected, isEmpty);
      expect(listController.unenrolls, isEmpty);
    });

    test('a second getPaymentMethodsViews call replaces the list controller',
        () async {
      when(() => host.getPaymentMethodsViews(any(), any()))
          .thenAnswer((_) async => ['view_list']);
      final transaction = Transaction(paymentConfig(TestController()));
      final first = TestListController();
      final second = TestListController();
      await transaction.getPaymentMethodsViews(
          [const PaymentMethodType.paymentMethodList()], first);
      await transaction.getPaymentMethodsViews(
          [const PaymentMethodType.paymentMethodList()], second);
      final id = verify(() => host.createTransaction(captureAny(), any()))
          .captured
          .single as String;

      bridge.onPaymentSelected(id, PaymentMethodSelectedPayload(type: 'PIX'));

      expect(first.selected, isEmpty);
      expect(second.selected.single.type, 'PIX');
    });

    test('height of a form view does not reach the list controller', () async {
      YunoViewHandle? formView;
      final controller =
          TestController(showViewHandler: (view, _, __) => formView = view);
      final transaction = Transaction(paymentConfig(controller));
      final listController = TestListController();
      await transaction.getPaymentMethodsViews(const [], listController);
      final id = verify(() => host.createTransaction(captureAny(), any()))
          .captured
          .single as String;

      bridge.showView(
          id, 'view_form', 'process_1', TransactionViewStepPayload.form);
      bridge.onHeightChange('view_form', 480);

      expect(formView?.height.value, 480);
      expect(listController.heights, isEmpty);
    });
  });

  group('installments and card info', () {
    test('are mapped to the public models', () async {
      final controller = TestController();
      final id = await startedTransactionId(
          host, Transaction(paymentConfig(controller)));

      bridge.onInstallmentSelected(
        id,
        InstallmentSelectedPayload(
          installment: 3,
          label: '3 x 100',
          amount: InstallmentAmountPayload(
            currency: 'BRL',
            value: '100',
            totalValue: '300',
          ),
          isMerchantInstallment: true,
        ),
      );
      bridge.onInstallmentSelected(id, null);
      bridge.onCardInfoChanged(
        id,
        CardInfoPayload(iin: '41111111', brand: 'VISA', countryCode: 'CO'),
      );
      bridge.onCardInfoChanged(id, null);

      expect(controller.installments.first?.installment, 3);
      expect(controller.installments.first?.amount?.totalValue, '300');
      expect(controller.installments.first?.isMerchantInstallment, isTrue);
      expect(controller.installments.last, isNull);
      expect(controller.cardInfos.first?.toMap(), {
        'iin': '41111111',
        'brand': 'VISA',
        'scheme': null,
        'type': null,
        'category': null,
        'issuer_name': null,
        'issuer_code': null,
        'country_code': 'CO',
        'country_name': null,
      });
      expect(controller.cardInfos.last, isNull);
    });
  });
}
