import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yuno/src/internal/yuno_bridge.dart';
import 'package:yuno/src/messages.g.dart';
import 'package:yuno/yuno.dart';

class MockYunoHostApi extends Mock implements YunoHostApi {}

class TestController extends TransactionController {
  TestController({
    this.showViewHandler,
    this.showLoadingHandler,
    this.createPaymentHandler,
    this.shippingHandler,
  });

  final statuses = <TransactionStatus>[];
  final installments = <InstallmentSelected?>[];
  final cardInfos = <CardInfo?>[];
  final void Function(
    YunoViewHandle? view,
    TransactionProcess process,
    TransactionViewStep step,
  )? showViewHandler;
  final void Function(bool isLoading)? showLoadingHandler;
  final Future<void> Function(OneTimeToken token)? createPaymentHandler;
  final Future<ShippingUpdate?> Function(
    String paymentMethodType,
    ShippingInfo shippingInfo,
  )? shippingHandler;

  @override
  void onStatus(TransactionStatus status) => statuses.add(status);

  @override
  void showView(
    YunoViewHandle? view,
    TransactionProcess process,
    TransactionViewStep step,
  ) {
    final handler = showViewHandler;
    if (handler == null) {
      super.showView(view, process, step);
    } else {
      handler(view, process, step);
    }
  }

  @override
  void showLoading(bool isLoading) {
    final handler = showLoadingHandler;
    if (handler == null) {
      super.showLoading(isLoading);
    } else {
      handler(isLoading);
    }
  }

  @override
  Future<void> createPayment(OneTimeToken token) {
    final handler = createPaymentHandler;
    return handler == null ? super.createPayment(token) : handler(token);
  }

  @override
  void onInstallmentSelected(InstallmentSelected? installment) =>
      installments.add(installment);

  @override
  void onCardInfoChanged(CardInfo? cardInfo) => cardInfos.add(cardInfo);

  @override
  Future<ShippingUpdate?> onShippingAddressChanged(
    String paymentMethodType,
    ShippingInfo shippingInfo,
  ) {
    final handler = shippingHandler;
    return handler == null
        ? super.onShippingAddressChanged(paymentMethodType, shippingInfo)
        : handler(paymentMethodType, shippingInfo);
  }
}

class TestListController extends PaymentListController {
  final selected = <PaymentMethodSelected>[];
  final heights = <double>[];
  final unenrolls = <bool>[];

  @override
  void onPaymentSelected(PaymentMethodSelected paymentSelected) =>
      selected.add(paymentSelected);

  @override
  void onHeightChange(double newHeight) => heights.add(newHeight);

  @override
  void onUnenroll(bool success) => unenrolls.add(success);
}

TransactionConfig paymentConfig(TransactionController controller) =>
    TransactionConfig.payment(
      checkoutSession: 'checkout_1',
      countryCode: 'CO',
      controller: controller,
    );

const cardSelected = PaymentMethodSelected(
  type: 'CARD',
  transactionData: TransactionData(
    card: CardData(number: '4111111111111111', holderName: 'JOHN DOE'),
  ),
);

void registerPayloadFallbacks() {
  registerFallbackValue(
    TransactionConfigPayload(
      countryCode: 'CO',
      showStatusScreen: false,
      autoContinuePayment: true,
      saveCardEnabled: false,
    ),
  );
  registerFallbackValue(PaymentMethodSelectedPayload(type: 'CARD'));
  registerFallbackValue(ShippingUpdatePayload());
}

MockYunoHostApi installMockHost() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final host = MockYunoHostApi();
  when(() => host.initialize(any())).thenAnswer((_) async {});
  when(() => host.handleDeeplink(any())).thenAnswer((_) async => true);
  when(() => host.defaultShowLoading(any())).thenAnswer((_) async {});
  when(() => host.createTransaction(any(), any())).thenAnswer((_) async {});
  when(() => host.start(any(), any())).thenAnswer((_) async {});
  when(() => host.startSplit(any(), any())).thenAnswer((_) async {});
  when(() => host.transactionHandleDeeplink(any(), any()))
      .thenAnswer((_) async => false);
  when(() => host.getPaymentMethodsViews(any(), any()))
      .thenAnswer((_) async => <String?>[]);
  when(() => host.disposeTransaction(any())).thenAnswer((_) async {});
  when(() => host.submitProcess(any())).thenAnswer((_) async {});
  when(() => host.showDefaultView(any())).thenAnswer((_) async {});
  when(() => host.runDefaultCreatePayment(any())).thenAnswer((_) async {});
  when(() => host.completeCreatePayment(any(), any())).thenAnswer((_) async {});
  when(() => host.completeShippingAddress(any(), any()))
      .thenAnswer((_) async {});
  YunoBridge.instance
    ..resetForTesting()
    ..hostApi = host;
  return host;
}

Future<String> startedTransactionId(
  MockYunoHostApi host,
  Transaction transaction,
) async {
  await transaction.start(cardSelected);
  return verify(() => host.createTransaction(captureAny(), any()))
      .captured
      .single as String;
}

Future<List<FlutterErrorDetails>> captureReportedErrors(
  Future<void> Function() body,
) async {
  final reported = <FlutterErrorDetails>[];
  final previous = FlutterError.onError;
  FlutterError.onError = reported.add;
  try {
    await body();
  } finally {
    FlutterError.onError = previous;
  }
  return reported;
}
