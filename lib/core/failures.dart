sealed class AppFailure {
  const AppFailure(this.message);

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
