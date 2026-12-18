final class StatusMessage {
  const StatusMessage({
    required this.source,
    this.code,
    this.reason,
    this.context,
    this.raw,
  });

  static const sourceSdk = 'sdk';
  static const sourceBackend = 'backend';

  final String source;
  final String? code;
  final String? reason;
  final String? context;
  final String? raw;
}

final class TransactionStatus {
  const TransactionStatus({required this.status, this.substatus, this.message});

  final String status;
  final String? substatus;
  final StatusMessage? message;
}

abstract final class TransactionStatuses {
  static const created = 'CREATED';
  static const succeeded = 'SUCCEEDED';
  static const pending = 'PENDING';
  static const declined = 'DECLINED';
  static const rejected = 'REJECTED';
  static const canceled = 'CANCELED';
  static const error = 'ERROR';
  static const expired = 'EXPIRED';
  static const refunded = 'REFUNDED';
  static const verified = 'VERIFIED';
  static const readyToPay = 'READY_TO_PAY';
  static const enrolled = 'ENROLLED';
  static const enrollInProcess = 'ENROLL_IN_PROCESS';
  static const unenrolled = 'UNENROLLED';
  static const unenrollInProcess = 'UNENROLL_IN_PROCESS';
  static const readyToEnroll = 'READY_TO_ENROLL';
  static const internalError = 'INTERNAL_ERROR';
  static const userCancel = 'USER_CANCEL';
}

abstract final class TransactionSubstatuses {
  static const closedByUser = 'CLOSED_BY_USER';
  static const userCancel = 'USER_CANCEL';
}
