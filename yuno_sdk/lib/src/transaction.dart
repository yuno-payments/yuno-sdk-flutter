import 'internal/payload_mappers.dart';
import 'internal/transaction_registration.dart';
import 'internal/yuno_bridge.dart';
import 'models/payment_method_selected.dart';
import 'models/payment_method_type.dart';
import 'transaction_config.dart';
import 'transaction_controller.dart';
import 'yuno_view.dart';

final class Transaction {
  Transaction(TransactionConfig config)
      : _registration = YunoBridge.instance.register(config) {
    _finalizer.attach(this, _registration.id, detach: this);
  }

  static final Finalizer<String> _finalizer =
      Finalizer((id) => YunoBridge.instance.releaseQuietly(id));

  final TransactionRegistration _registration;

  YunoBridge get _bridge => YunoBridge.instance;

  Future<void> start(PaymentMethodSelected paymentSelected) async {
    await _ensureCreated();
    await _bridge.hostApi.start(_registration.id, paymentSelected.toPayload());
  }

  Future<void> startSplit(List<PaymentMethodSelected> paymentsSelected) async {
    await _ensureCreated();
    await _bridge.hostApi.startSplit(
      _registration.id,
      [for (final selected in paymentsSelected) selected.toPayload()],
    );
  }

  Future<bool> handleDeeplink(Uri uri) async {
    await _ensureCreated();
    return _bridge.hostApi.transactionHandleDeeplink(
      _registration.id,
      uri.toString(),
    );
  }

  Future<Map<PaymentMethodType, YunoViewHandle?>> getPaymentMethodsViews(
    List<PaymentMethodType> types,
    PaymentListController controller,
  ) async {
    await _ensureCreated();
    _registration.listController = controller;
    final viewIds = await _bridge.hostApi.getPaymentMethodsViews(
      _registration.id,
      [for (final type in types) type.toPayload()],
    );
    return {
      for (var i = 0; i < types.length; i++)
        types[i]: _bridge.listViewHandle(
          _registration,
          i < viewIds.length ? viewIds[i] : null,
        ),
    };
  }

  Future<void> dispose() async {
    if (_registration.disposed) return;
    _finalizer.detach(this);
    await _bridge.release(_registration.id);
  }

  Future<void> _ensureCreated() async {
    _throwIfDisposed();
    await (_registration.creation ??= _createOnNative());
    _throwIfDisposed();
  }

  void _throwIfDisposed() {
    if (_registration.disposed) {
      throw StateError('This Transaction was disposed; create a new one');
    }
  }

  Future<void> _createOnNative() async {
    try {
      await _bridge.hostApi.createTransaction(
        _registration.id,
        _registration.config.toPayload(),
      );
    } catch (_) {
      _registration.creation = null;
      rethrow;
    }
  }
}
