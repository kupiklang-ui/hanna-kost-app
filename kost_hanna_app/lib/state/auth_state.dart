import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../core/api.dart';
import '../utils/session_storage.dart';

/// State management autentikasi pengguna (Penyewa & Pemilik/Admin)
/// Dilengkapi Auto-Login (menyimpan sesi & token secara persisten sampai Logout).
class AuthState extends ChangeNotifier {
  UserAccount? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  bool _justRegistered = false;

  AuthState() {
    _restoreSession();
  }

  UserAccount? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isAdmin =>
      (_currentUser?.role ?? '').toLowerCase() == 'admin' ||
      (_currentUser?.role ?? '').toLowerCase() == 'pemilik';
  bool get isPenyewa => isAuthenticated && !isAdmin;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get justRegistered => _justRegistered;

  void _restoreSession() {
    try {
      final raw = SessionStorage.loadSessionJson();
      if (raw == null || raw.isEmpty) return;
      final map = jsonDecode(raw);
      if (map is! Map<String, dynamic>) return;
      final token = (map['token'] ?? '').toString().trim();
      final username = (map['username'] ?? '').toString().trim();
      if (token.isEmpty || username.isEmpty) return;

      ApiService.authToken = token;
      _currentUser = UserAccount(
        id: (map['id'] ?? '').toString(),
        nama: (map['nama'] ?? username).toString(),
        username: username,
        password: '',
        role: (map['role'] ?? 'penyewa').toString(),
        token: token,
      );
    } catch (_) {
      SessionStorage.clearSession();
    }
  }

  void _persistUser(UserAccount user) {
    final token = user.token.isNotEmpty ? user.token : (ApiService.authToken ?? '');
    if (token.isEmpty) return;
    ApiService.authToken = token;
    SessionStorage.saveSessionJson(
      jsonEncode({
        'id': user.id,
        'nama': user.nama,
        'username': user.username,
        'role': user.role,
        'token': token,
      }),
    );
  }

  void consumeJustRegistered() {
    if (_justRegistered) {
      _justRegistered = false;
    }
  }

  void setAuthenticatedUser(UserAccount user, {bool justRegistered = false}) {
    _currentUser = user;
    _justRegistered = justRegistered;
    _errorMessage = null;
    _persistUser(user);
    notifyListeners();
  }

  Future<ApiResult<UserAccount>> login({
    required String username,
    required String password,
    required String role,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final res = await ApiService.login(
      username: username,
      password: password,
      role: role,
    );

    _isLoading = false;
    if (res.success && res.data != null) {
      _currentUser = res.data;
      _justRegistered = false;
      _persistUser(res.data!);
    } else {
      _errorMessage = res.message;
    }
    notifyListeners();
    return res;
  }

  Future<ApiResult<UserAccount>> loginWithGoogle({
    required String email,
    required String nama,
    bool justRegistered = false,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final res = await ApiService.loginWithGoogle(email: email, nama: nama);
    _isLoading = false;
    if (res.success && res.data != null) {
      _currentUser = res.data;
      _justRegistered = justRegistered;
      _persistUser(res.data!);
    } else {
      _errorMessage = res.message;
    }
    notifyListeners();
    return res;
  }

  Future<ApiResult<void>> register({
    required String nama,
    required String username,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final res = await ApiService.register(
      nama: nama,
      username: username,
      password: password,
    );
    _isLoading = false;
    if (!res.success) {
      _errorMessage = res.message;
    }
    notifyListeners();
    return res;
  }

  void logout() {
    ApiService.logout();
    SessionStorage.clearSession();
    _currentUser = null;
    _justRegistered = false;
    _errorMessage = null;
    notifyListeners();
  }
}
