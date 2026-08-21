/// Minimal string key-value persistence contract.
///
/// Everything the app persists is a JSON string under a versioned key
/// (see [schema.dart]). Kept behind this interface so swapping
/// `shared_preferences` for something like Drift is a one-file change —
/// only [PrefsStore] would need to change, nothing above it.
abstract class KeyValueStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> remove(String key);
}
