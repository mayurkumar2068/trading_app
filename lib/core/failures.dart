/// App-level failure taxonomy. Kept flat and small on purpose — this app
/// has few failure modes and a deep hierarchy would be ceremony.
sealed class AppFailure {
  const AppFailure(this.message);

  /// User-facing message. Every failure carries one because a disabled
  /// button / blocked action with no visible reason is the classic bad
  /// version of validation.
  final String message;
}

class ValidationFailure extends AppFailure {
  const ValidationFailure(super.message);
}

class InsufficientBalanceFailure extends AppFailure {
  const InsufficientBalanceFailure(super.message);
}

class InsufficientHoldingFailure extends AppFailure {
  const InsufficientHoldingFailure(super.message);
}

class StorageFailure extends AppFailure {
  const StorageFailure(super.message);
}

class NotFoundFailure extends AppFailure {
  const NotFoundFailure(super.message);
}
