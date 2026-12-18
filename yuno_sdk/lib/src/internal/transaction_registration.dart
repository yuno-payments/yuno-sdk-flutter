import 'package:meta/meta.dart';

import '../transaction_config.dart';
import '../transaction_controller.dart';
import 'bridge_handles.dart';

@internal
final class TransactionRegistration {
  TransactionRegistration(this.id, this.config);

  final String id;
  final TransactionConfig config;
  final Map<String, BridgeViewHandle> views = {};
  final Set<String> listViewIds = {};
  PaymentListController? listController;
  Future<void>? creation;
  bool disposed = false;
}
