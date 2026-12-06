import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Local storage for offline downloads and the outbox of unsent records.
/// Everything is scoped by user id, so two accounts on one device never mix.
class OfflineStoreService {
  OfflineStoreService._();
  static final instance = OfflineStoreService._();

  static const downloadLifetime = Duration(hours: 24);

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  String _enabledKey(String uid) => 'offline_enabled_$uid';
  String _downloadsKey(String uid) => 'offline_downloads_$uid';
  String _outboxKey(String uid) => 'offline_outbox_$uid';

  Future<Map<String, dynamic>> _read(String key) async {
    final raw = (await _prefs).getString(key);
    if (raw == null || raw.isEmpty) return {};
    try {
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return {};
    }
  }

  Future<void> _write(String key, Map<String, dynamic> value) async =>
      (await _prefs).setString(key, jsonEncode(value));

  // ---- "Allow offline access" switch ----
  Future<bool> isEnabled(String uid) async =>
      (await _prefs).getBool(_enabledKey(uid)) ?? false;

  Future<void> setEnabled(String uid, bool value) async =>
      (await _prefs).setBool(_enabledKey(uid), value);

  // ---- Downloaded formulas (expire after 24 hours) ----
  Future<void> saveDownload(
    String uid,
    String formulaId,
    Map<String, dynamic> formula,
    Map<String, dynamic>? productLine,
  ) async {
    final all = await _read(_downloadsKey(uid));
    all[formulaId] = {
      'savedAt': DateTime.now().millisecondsSinceEpoch,
      'formula': formula,
      'productLine': productLine,
    };
    await _write(_downloadsKey(uid), all);
  }

  /// Returns the downloads that have not expired. Expired ones are deleted.
  Future<Map<String, Map<String, dynamic>>> downloads(String uid) async {
    final all = await _read(_downloadsKey(uid));
    final now = DateTime.now().millisecondsSinceEpoch;
    final keep = <String, Map<String, dynamic>>{};
    for (final e in all.entries) {
      final m = Map<String, dynamic>.from(e.value as Map);
      final savedAt = (m['savedAt'] ?? 0) as int;
      if (now - savedAt < downloadLifetime.inMilliseconds) keep[e.key] = m;
    }
    if (keep.length != all.length) await _write(_downloadsKey(uid), keep);
    return keep;
  }

  Future<void> removeDownload(String uid, String formulaId) async {
    final all = await _read(_downloadsKey(uid));
    all.remove(formulaId);
    await _write(_downloadsKey(uid), all);
  }

  // ---- Outbox: records saved while offline, waiting to synchronize ----
  Future<void> queueRecord(
    String uid,
    String id,
    String collection,
    Map<String, dynamic> data,
  ) async {
    final all = await _read(_outboxKey(uid));
    all[id] = {
      'collection': collection,
      'queuedAt': DateTime.now().millisecondsSinceEpoch,
      'data': data,
    };
    await _write(_outboxKey(uid), all);
  }

  Future<Map<String, Map<String, dynamic>>> outbox(String uid) async {
    final all = await _read(_outboxKey(uid));
    return {
      for (final e in all.entries) e.key: Map<String, dynamic>.from(e.value as Map),
    };
  }

  Future<void> removeRecord(String uid, String id) async {
    final all = await _read(_outboxKey(uid));
    all.remove(id);
    await _write(_outboxKey(uid), all);
  }
}