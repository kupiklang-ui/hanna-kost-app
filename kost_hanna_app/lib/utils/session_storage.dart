import 'package:shared_preferences/shared_preferences.dart';

/// Penyimpanan lokal persisten lintas platform (Android, iOS, Web, Desktop)
/// untuk Auto-Login dan konfigurasi alamat server API.
class SessionStorage {
  const SessionStorage._();

  static const String _sessionKey = 'hanna_kost_auth_session_v1';
  static const String _serverUrlKey = 'hanna_kost_server_url_v1';

  static SharedPreferences? _prefs;
  static String? _memSession;
  static String? _memServerUrl;

  static Future<void> init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
    } catch (_) {
      _prefs = null;
    }
  }

  static void saveSessionJson(String json) {
    _memSession = json;
    _prefs?.setString(_sessionKey, json);
  }

  static String? loadSessionJson() {
    final val = _prefs?.getString(_sessionKey) ?? _memSession;
    return (val != null && val.trim().isNotEmpty) ? val : null;
  }

  static void clearSession() {
    _memSession = null;
    _prefs?.remove(_sessionKey);
  }

  static void saveServerUrl(String url) {
    final cleaned = url.trim();
    _memServerUrl = cleaned;
    if (cleaned.isEmpty) {
      _prefs?.remove(_serverUrlKey);
    } else {
      _prefs?.setString(_serverUrlKey, cleaned);
    }
  }

  static String? loadServerUrl() {
    final val = _prefs?.getString(_serverUrlKey) ?? _memServerUrl;
    return (val != null && val.trim().isNotEmpty) ? val.trim() : null;
  }

  static void clearServerUrl() {
    _memServerUrl = null;
    _prefs?.remove(_serverUrlKey);
  }
}
