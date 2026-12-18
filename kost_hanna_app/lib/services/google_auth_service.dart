import 'package:flutter/foundation.dart' show kIsWeb;
import 'google_auth_stub.dart'
    if (dart.library.js_interop) 'google_auth_web.dart' as impl;

class GooglePickedAccount {
  final String email;
  final String name;
  final String picture;

  const GooglePickedAccount({
    required this.email,
    required this.name,
    this.picture = '',
  });

  Map<String, dynamic> toJson() => {
        'email': email,
        'name': name,
        'picture': picture,
      };

  factory GooglePickedAccount.fromJson(Map<String, dynamic> m) {
    return GooglePickedAccount(
      email: (m['email'] ?? '').toString(),
      name: (m['name'] ?? '').toString(),
      picture: (m['picture'] ?? '').toString(),
    );
  }
}

class GooglePickResult {
  final bool ok;
  final GooglePickedAccount? account;
  final String? code;
  final String? error;

  const GooglePickResult({
    required this.ok,
    this.account,
    this.code,
    this.error,
  });
}

/// Layanan Google Sign-In OAuth 2.0 (Google Identity Services)
class GoogleAuthService {
  /// Tempel Google OAuth 2.0 Web Client ID dari Google Cloud Console di sini
  /// (format: 1234567890-xxxxxxxx.apps.googleusercontent.com),
  /// ATAU kirim saat build: flutter build web --dart-define=GOOGLE_CLIENT_ID=...
  static const String _hardcodedWebClientId =
      '277745963684-drgvdddmk3lcqrtg3pf2hbaac8c1bpi5.apps.googleusercontent.com';

  static const String _envClientId = String.fromEnvironment('GOOGLE_CLIENT_ID');

  static String get webClientId =>
      _envClientId.isNotEmpty ? _envClientId : _hardcodedWebClientId;

  static bool get hasClientId => webClientId.trim().isNotEmpty;

  /// Google OAuth Web hanya mengizinkan origin HTTPS atau localhost/127.0.0.1
  static bool get isOriginSupportedByGoogleOAuth {
    if (!kIsWeb) return false;
    final uri = Uri.base;
    if (uri.scheme == 'https') return true;
    final host = uri.host.toLowerCase();
    return host == 'localhost' || host == '127.0.0.1';
  }

  /// Cek apakah bisa langsung membuka jendela "Pilih Akun Google" resmi milik Google
  static bool get canLaunchOfficialGooglePicker =>
      hasClientId && isOriginSupportedByGoogleOAuth;

  /// Buka jendela Pilih Akun Google resmi (Google Identity Services OAuth 2.0)
  static Future<GooglePickResult> pickAccountOfficial() async {
    final res = await impl.pickGoogleAccountOfficialImpl(webClientId);
    if (res.ok && res.account != null) {
      saveRecentAccount(res.account!);
    }
    return res;
  }

  /// Ambil daftar akun Google yang pernah dipilih di perangkat/browser ini
  static List<GooglePickedAccount> getRecentAccounts() =>
      impl.loadRecentGoogleAccountsImpl();

  /// Simpan akun Google agar lain kali cukup 1 ketuk langsung pilih akun
  static void saveRecentAccount(GooglePickedAccount account) =>
      impl.saveRecentGoogleAccountImpl(account);

  /// Hapus akun Google dari daftar pilihan cepat di perangkat ini
  static void removeRecentAccount(String email) =>
      impl.removeRecentGoogleAccountImpl(email);
}
