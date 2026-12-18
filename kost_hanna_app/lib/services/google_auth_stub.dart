import 'google_auth_service.dart';

final List<GooglePickedAccount> _memoryAccounts = [];

Future<GooglePickResult> pickGoogleAccountOfficialImpl(String clientId) async {
  return const GooglePickResult(
    ok: false,
    code: 'UNSUPPORTED_PLATFORM',
    error: 'Gunakan pemilihan akun Google pada dialog.',
  );
}

List<GooglePickedAccount> loadRecentGoogleAccountsImpl() =>
    List<GooglePickedAccount>.from(_memoryAccounts);

void saveRecentGoogleAccountImpl(GooglePickedAccount account) {
  _memoryAccounts
    ..removeWhere((a) => a.email.toLowerCase() == account.email.toLowerCase())
    ..insert(0, account);
}

void removeRecentGoogleAccountImpl(String email) {
  _memoryAccounts.removeWhere(
    (a) => a.email.toLowerCase() == email.toLowerCase(),
  );
}
