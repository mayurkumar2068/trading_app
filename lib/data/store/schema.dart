/// Storage keys and schema version. All money persists as `int` paise —
/// never serialize money as a JSON number that round-trips through
/// `double`.
class StorageKeys {
  StorageKeys._();

  static const schemaVersion = 'schema_version';
  static const watchlists = 'watchlists';
  static const wallet = 'wallet';
  static const holdings = 'holdings';
  static const orders = 'orders';
}

/// Runs schema migrations in order, starting from whatever version is
/// currently on disk (0 if the key is absent, i.e. a fresh install).
///
/// There is exactly one version today, so this is a no-op that exists to
/// give future migrations a documented place to live rather than being
/// bolted on under pressure later.
typedef MigrationStep = Future<void> Function();

class SchemaMigrator {
  SchemaMigrator(this._steps);

  /// Ordered list of migration steps. `_steps[i]` migrates from schema
  /// version `i` to `i + 1`.
  final List<MigrationStep> _steps;

  Future<void> migrate({required int fromVersion}) async {
    for (var v = fromVersion; v < _steps.length; v++) {
      await _steps[v]();
    }
  }
}
