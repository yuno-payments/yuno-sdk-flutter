import 'models/appearance.dart';
import 'transaction_controller.dart';

final class TransactionConfig {
  const TransactionConfig.payment({
    required String this.checkoutSession,
    required this.countryCode,
    this.language,
    this.appearance,
    required this.controller,
    this.showStatusScreen = false,
    this.autoContinuePayment = true,
    this.saveCardEnabled = false,
  }) : customerSession = null;

  const TransactionConfig.enrollment({
    required String this.customerSession,
    required this.countryCode,
    this.language,
    this.appearance,
    required this.controller,
    this.showStatusScreen = false,
  })  : checkoutSession = null,
        autoContinuePayment = true,
        saveCardEnabled = false;

  final String? checkoutSession;
  final String? customerSession;
  final String countryCode;
  final String? language;
  final Appearance? appearance;
  final TransactionController controller;
  final bool showStatusScreen;
  final bool autoContinuePayment;
  final bool saveCardEnabled;
}
