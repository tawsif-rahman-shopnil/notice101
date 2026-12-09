import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Keeps confirmed read flags on the device so they survive a restart.
///
/// Only flags the server has accepted are written here; optimistic changes
/// that are still in flight, or that failed, never are.
class ReadFlagsStore {
  ReadFlagsStore(this._prefs);

  static const _key = 'notices.read_flags.v1';

  final SharedPreferences _prefs;

  Map<String, bool> load() {
    final raw = _prefs.getString(_key);
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((id, value) => MapEntry(id, value == true));
    } on FormatException {
      return {};
    }
  }

  Future<void> setMany(Iterable<String> ids, {required bool isRead}) async {
    final flags = load();
    for (final id in ids) {
      flags[id] = isRead;
    }
    await _prefs.setString(_key, jsonEncode(flags));
  }

  Future<void> clear() => _prefs.remove(_key);
}
