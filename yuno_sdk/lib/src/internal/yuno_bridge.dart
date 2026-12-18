import 'dart:async';

import 'package:flutter/foundation.dart'
    show FlutterError, FlutterErrorDetails, visibleForTesting;
import 'package:meta/meta.dart';

import '../messages.g.dart';
import '../models/shipping.dart';
import '../transaction_config.dart';
import '../transaction_controller.dart';
import '../transaction_process.dart';
import '../yuno_view.dart';
import 'bridge_handles.dart';
import 'payload_mappers.dart';
import 'transaction_registration.dart';

@internal
final class YunoBridge implements YunoFlutterApi {
  YunoBridge._();

  static YunoBridge instance = YunoBridge._();

  YunoHostApi hostApi = YunoHostApi();

  final String _runId = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
  final Map<String, TransactionRegistration> _registrations = {};
  final Map<String, TransactionRegistration> _registrationsByViewId = {};
  final Map<String, _PendingCreatePayment> _createPayments = {};
  final Expando<String> _requestIdsByToken = Expando<String>();
  bool _attached = false;
  int _nextTransactionId = 0;

  void ensureAttached() {
    if (_attached) return;
    YunoFlutterApi.setUp(this);
    _attached = true;
  }

  TransactionRegistration register(TransactionConfig config) {
    assert(
      _registrations.isEmpty,
      'Dispose the active Transaction before creating a new one',
    );
    ensureAttached();
    final registration = TransactionRegistration(
      'tx_${_runId}_${_nextTransactionId++}',
      config,
    );
    _registrations[registration.id] = registration;
    return registration;
  }

  Future<void> release(String transactionId) async {
    final registration = _registrations.remove(transactionId);
    if (registration == null) return;
    registration.disposed = true;
    registration.listController = null;
    for (final viewId in registration.views.keys) {
      _registrationsByViewId.remove(viewId);
    }
    _createPayments.removeWhere(
      (_, request) => request.transactionId == transactionId,
    );
    final creation = registration.creation;
    if (creation == null) return;
    try {
      await creation;
    } catch (_) {
      return;
    }
    await hostApi.disposeTransaction(transactionId);
  }

  void releaseQuietly(String transactionId) =>
      _fireAndForget(release(transactionId));

  YunoViewHandle? listViewHandle(
    TransactionRegistration registration,
    String? viewId,
  ) {
    if (viewId == null) return null;
    registration.listViewIds.add(viewId);
    return _viewHandle(registration, viewId);
  }

  void showDefaultView(TransactionProcess process) {
    if (process is! BridgeTransactionProcess) {
      throw ArgumentError.value(
        process,
        'process',
        'Only a process handed to showView by the SDK can be shown by default',
      );
    }
    _fireAndForget(hostApi.showDefaultView(process.processId));
  }

  void defaultShowLoading(bool isLoading) =>
      _fireAndForget(hostApi.defaultShowLoading(isLoading));

  Future<void> runDefaultCreatePayment(OneTimeToken token) async {
    final requestId = _requestIdsByToken[token];
    final request = requestId == null ? null : _createPayments[requestId];
    if (requestId == null || request == null) {
      throw StateError(
        'defaultCreatePayment only accepts the token passed to createPayment '
        'while that call is still pending',
      );
    }
    request.defaultRan = true;
    await hostApi.runDefaultCreatePayment(requestId);
  }

  @visibleForTesting
  void resetForTesting() {
    _registrations.clear();
    _registrationsByViewId.clear();
    _createPayments.clear();
    hostApi = YunoHostApi();
  }

  @override
  void onStatus(String transactionId, TransactionStatusPayload status) {
    _controllerOf(transactionId)?.onStatus(status.toModel());
  }

  @override
  void showView(
    String transactionId,
    String? viewId,
    String processId,
    TransactionViewStepPayload step,
  ) {
    final registration = _registrations[transactionId];
    if (registration == null) return;
    final view = viewId == null ? null : _viewHandle(registration, viewId);
    registration.config.controller.showView(
      view,
      BridgeTransactionProcess(processId, _submitProcess),
      step.toModel(),
    );
  }

  @override
  void showLoading(String transactionId, bool isLoading) {
    _controllerOf(transactionId)?.showLoading(isLoading);
  }

  @override
  void createPayment(
    String transactionId,
    String requestId,
    Map<String, Object?> token,
  ) {
    final controller = _controllerOf(transactionId);
    if (controller == null) {
      _fireAndForget(
        hostApi.completeCreatePayment(requestId, 'TRANSACTION_DISPOSED'),
      );
      return;
    }
    final OneTimeToken oneTimeToken = Map.of(token);
    _requestIdsByToken[oneTimeToken] = requestId;
    _createPayments[requestId] = _PendingCreatePayment(transactionId);
    unawaited(_runCreatePayment(controller, requestId, oneTimeToken));
  }

  @override
  void onInstallmentSelected(
    String transactionId,
    InstallmentSelectedPayload? installment,
  ) {
    _controllerOf(transactionId)?.onInstallmentSelected(installment?.toModel());
  }

  @override
  void onCardInfoChanged(String transactionId, CardInfoPayload? cardInfo) {
    _controllerOf(transactionId)?.onCardInfoChanged(cardInfo?.toModel());
  }

  @override
  void onShippingAddressChanged(
    String transactionId,
    String requestId,
    String paymentMethodType,
    ShippingInfoPayload shippingInfo,
  ) {
    final controller = _controllerOf(transactionId);
    if (controller == null) {
      _fireAndForget(hostApi.completeShippingAddress(requestId, null));
      return;
    }
    unawaited(
      _runShippingAddressChanged(
        controller,
        requestId,
        paymentMethodType,
        shippingInfo.toModel(),
      ),
    );
  }

  @override
  void onPaymentSelected(
    String transactionId,
    PaymentMethodSelectedPayload paymentSelected,
  ) {
    _registrations[transactionId]
        ?.listController
        ?.onPaymentSelected(paymentSelected.toModel());
  }

  @override
  void onHeightChange(String viewId, double newHeight) {
    final registration = _registrationsByViewId[viewId];
    if (registration == null) return;
    registration.views[viewId]?.heightNotifier.value = newHeight;
    if (registration.listViewIds.contains(viewId)) {
      registration.listController?.onHeightChange(newHeight);
    }
  }

  @override
  void onUnenroll(String transactionId, bool success) {
    _registrations[transactionId]?.listController?.onUnenroll(success);
  }

  TransactionController? _controllerOf(String transactionId) =>
      _registrations[transactionId]?.config.controller;

  BridgeViewHandle _viewHandle(
    TransactionRegistration registration,
    String viewId,
  ) {
    _registrationsByViewId[viewId] = registration;
    return registration.views.putIfAbsent(
      viewId,
      () => BridgeViewHandle(viewId),
    );
  }

  void _submitProcess(String processId) =>
      _fireAndForget(hostApi.submitProcess(processId));

  Future<void> _runCreatePayment(
    TransactionController controller,
    String requestId,
    OneTimeToken token,
  ) async {
    Object? failure;
    try {
      await controller.createPayment(token);
    } catch (error) {
      failure = error;
    }
    final request = _createPayments.remove(requestId);
    if (request == null || request.defaultRan) return;
    _fireAndForget(
      hostApi.completeCreatePayment(requestId, failure?.toString()),
    );
  }

  Future<void> _runShippingAddressChanged(
    TransactionController controller,
    String requestId,
    String paymentMethodType,
    ShippingInfo shippingInfo,
  ) async {
    ShippingUpdate? update;
    try {
      update = await controller.onShippingAddressChanged(
        paymentMethodType,
        shippingInfo,
      );
    } catch (error, stackTrace) {
      _reportError(error, stackTrace);
    }
    _fireAndForget(
      hostApi.completeShippingAddress(requestId, update?.toPayload()),
    );
  }

  void _fireAndForget(Future<void> call) {
    unawaited(call.then<void>((_) {}, onError: _reportError));
  }

  void _reportError(Object error, StackTrace stackTrace) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'yuno',
      ),
    );
  }
}

final class _PendingCreatePayment {
  _PendingCreatePayment(this.transactionId);

  final String transactionId;
  bool defaultRan = false;
}
