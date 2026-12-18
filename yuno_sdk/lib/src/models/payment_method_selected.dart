import 'package:meta/meta.dart';

import 'transaction_data.dart';

enum SelectionSource { auto, user }

final class PaymentMethodSelected {
  const PaymentMethodSelected({
    required this.type,
    this.vaultedToken,
    this.transactionData,
  }) : selectionSource = null;

  @internal
  const PaymentMethodSelected.fromNative({
    required this.type,
    required this.vaultedToken,
    required this.transactionData,
    required this.selectionSource,
  });

  final String type;
  final String? vaultedToken;
  final TransactionData? transactionData;
  final SelectionSource? selectionSource;
}
