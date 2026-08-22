class StorageKeys {
  StorageKeys._();

  static const schemaVersion = 'schema_version';
  static const watchlists = 'watchlists';
  static const wallet = 'wallet';
  static const holdings = 'holdings';
  static const orders = 'orders';
  static const onboardingDone = 'onboarding_done';
  static const sellTpin = 'sell_tpin';
}

typedef MigrationStep = Future<void> Function();

class SchemaMigrator {
  SchemaMigrator(this._steps);

  final List<MigrationStep> _steps;

  Future<void> migrate({required int fromVersion}) async {
    for (var v = fromVersion; v < _steps.length; v++) {
      await _steps[v]();
    }
  }
}
