import 'package:flutter/foundation.dart' show ValueListenable, ValueNotifier;
import 'package:meta/meta.dart';

import '../transaction_process.dart';
import '../yuno_view.dart';

@internal
final class BridgeViewHandle implements YunoViewHandle {
  BridgeViewHandle(this.viewId);

  @override
  final String viewId;

  final ValueNotifier<double> heightNotifier = ValueNotifier(1);

  @override
  ValueListenable<double> get height => heightNotifier;
}

@internal
final class BridgeTransactionProcess implements TransactionProcess {
  BridgeTransactionProcess(this.processId, this._onSubmit);

  final String processId;
  final void Function(String processId) _onSubmit;

  @override
  void onSubmit() => _onSubmit(processId);
}
