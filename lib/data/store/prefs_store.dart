import 'package:shared_preferences/shared_preferences.dart';

import 'key_value_store.dart';

/// `shared_preferences`-backed [KeyValueStore].
///
/// Chosen over SQLite/Drift/Isar because total data here is a few KB
/// (4 watchlists, 10 holdings, a few hundred orders) — SQLite would be
/// justified at 10k+ rows or with real query needs; here it's ceremony.
class PrefsStore implements KeyValueStore {
  PrefsStore(this._prefs);

  final SharedPreferences _prefs;

  @override
  Future<String?> read(String key) async => _prefs.getString(key);

  @override
  Future<void> write(String key, String value) async {
    await _prefs.setString(key, value);
  }

  @override
  Future<void> remove(String key) async {
    await _prefs.remove(key);
  }
}
