import 'models/card_info.dart';
import 'models/installment_selected.dart';
import 'models/payment_method_selected.dart';
import 'models/shipping.dart';
import 'models/transaction_status.dart';
import 'models/transaction_view_step.dart';
import 'sdk_payments.dart';
import 'transaction_process.dart';
import 'yuno_view.dart';

typedef OneTimeToken = Map<String, Object?>;

abstract class TransactionController {
  void onStatus(TransactionStatus status);

  void showView(
    YunoViewHandle? view,
    TransactionProcess process,
    TransactionViewStep step,
  ) =>
      SdkPayments.defaultShowView(view, process, step);

  void showLoading(bool isLoading) => SdkPayments.defaultShowLoading(isLoading);

  Future<void> createPayment(OneTimeToken token) =>
      SdkPayments.defaultCreatePayment(token);

  void onInstallmentSelected(InstallmentSelected? installment) {}

  void onCardInfoChanged(CardInfo? cardInfo) {}

  Future<ShippingUpdate?> onShippingAddressChanged(
    String paymentMethodType,
    ShippingInfo shippingInfo,
  ) async =>
      null;
}

abstract class PaymentListController {
  void onPaymentSelected(PaymentMethodSelected paymentSelected);

  void onHeightChange(double newHeight) {}

  void onUnenroll(bool success) {}
}
