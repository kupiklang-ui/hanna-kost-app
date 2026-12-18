import 'dart:convert';
import 'dart:js_interop';
import 'package:web/web.dart' as web;
import 'google_auth_service.dart';

@JS('hannaGooglePickAccount')
external JSPromise<JSString> _hannaGooglePickAccount(JSString clientId);

const String _storageKey = 'hanna_kost_recent_google_accounts_v1';

Future<GooglePickResult> pickGoogleAccountOfficialImpl(String clientId) async {
  try {
    final jsRes = await _hannaGooglePickAccount(clientId.toJS).toDart;
    final decoded = jsonDecode(jsRes.toDart);
    if (decoded is Map<String, dynamic>) {
      if (decoded['ok'] == true && (decoded['email'] ?? '').toString().isNotEmpty) {
        return GooglePickResult(
          ok: true,
          account: GooglePickedAccount(
            email: decoded['email'].toString(),
            name: (decoded['name'] ?? '').toString(),
            picture: (decoded['picture'] ?? '').toString(),
          ),
        );
      }
      return GooglePickResult(
        ok: false,
        code: decoded['code']?.toString(),
        error: decoded['error']?.toString() ?? 'Gagal memilih akun Google.',
      );
    }
  } catch (e) {
    return GooglePickResult(
      ok: false,
      code: 'JS_ERROR',
      error: e.toString(),
    );
  }
  return const GooglePickResult(
    ok: false,
    code: 'UNKNOWN',
    error: 'Tidak ada akun Google yang dipilih.',
  );
}

List<GooglePickedAccount> loadRecentGoogleAccountsImpl() {
  try {
    final raw = web.window.localStorage.getItem(_storageKey);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw);
    if (list is! List) return [];
    return list
        .whereType<Map>()
        .map((m) => GooglePickedAccount.fromJson(Map<String, dynamic>.from(m)))
        .where((a) => a.email.isNotEmpty)
        .toList();
  } catch (_) {
    return [];
  }
}

void saveRecentGoogleAccountImpl(GooglePickedAccount account) {
  try {
    final current = loadRecentGoogleAccountsImpl()
      ..removeWhere(
        (a) => a.email.toLowerCase() == account.email.toLowerCase(),
      );
    current.insert(0, account);
    final trimmed = current.take(5).map((e) => e.toJson()).toList();
    web.window.localStorage.setItem(_storageKey, jsonEncode(trimmed));
  } catch (_) {}
}

void removeRecentGoogleAccountImpl(String email) {
  try {
    final current = loadRecentGoogleAccountsImpl()
      ..removeWhere((a) => a.email.toLowerCase() == email.toLowerCase());
    final trimmed = current.map((e) => e.toJson()).toList();
    web.window.localStorage.setItem(_storageKey, jsonEncode(trimmed));
  } catch (_) {}
}
