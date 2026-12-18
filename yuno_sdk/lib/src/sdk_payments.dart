import 'internal/yuno_bridge.dart';
import 'models/transaction_view_step.dart';
import 'transaction_controller.dart';
import 'transaction_process.dart';
import 'yuno_view.dart';

abstract final class SdkPayments {
  static Future<void> initialize(String apiKey) {
    final bridge = YunoBridge.instance..ensureAttached();
    return bridge.hostApi.initialize(apiKey);
  }

  static Future<bool> handleDeeplink(Uri uri) =>
      YunoBridge.instance.hostApi.handleDeeplink(uri.toString());

  static void defaultShowView(
    YunoViewHandle? view,
    TransactionProcess process,
    TransactionViewStep step,
  ) {
    YunoBridge.instance.showDefaultView(process);
  }

  static void defaultShowLoading(bool isLoading) {
    YunoBridge.instance.defaultShowLoading(isLoading);
  }

  static Future<void> defaultCreatePayment(OneTimeToken token) =>
      YunoBridge.instance.runDefaultCreatePayment(token);
}
