import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../router.dart';
import '../state/app_scope.dart';
import '../widgets/google_account_picker_dialog.dart';
import '../widgets/hanna_logo.dart';

/// Halaman Login bergaya Native Mobile App Material 3 (tanpa split-screen web)
class LoginPage extends StatefulWidget {
  final String? initialSuccessMessage;
  final bool returnAfterLogin;

  const LoginPage({
    super.key,
    this.initialSuccessMessage,
    this.returnAfterLogin = false,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  String _role = 'penyewa'; // 'penyewa' | 'admin'
  String? _alertMessage;
  bool _isError = false;
  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _isDarkMode = false;

  bool get _isAdmin => _role == 'admin';

  Color get _accent =>
      _isAdmin ? AppColors.adminPrimary : AppColors.primary;

  List<Color> get _logoGradient => _isAdmin
      ? const [AppColors.adminPrimary, AppColors.adminAccent, Color(0xFF0EA5E9)]
      : const [Color(0xFF0284C7), Color(0xFF0EA5E9), Color(0xFF14B8A6)];

  @override
  void initState() {
    super.initState();
    if (widget.initialSuccessMessage != null) {
      _alertMessage = widget.initialSuccessMessage;
      _isError = false;
    }
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _backToGuest() {
    if (widget.returnAfterLogin) {
      Navigator.pop(context, false);
    } else {
      AppRouter.goShell(context);
    }
  }

  Future<void> _handleLogin() async {
    if (_isLoading) return;
    setState(() => _alertMessage = null);
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final auth = AppScope.authOf(context);
    final res = await auth.login(
      username: _usernameCtrl.text.trim(),
      password: _passwordCtrl.text,
      role: _role,
    );
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (res.success && res.data != null) {
      if (widget.returnAfterLogin && !auth.isAdmin) {
        Navigator.pop(context, true);
      } else {
        AppRouter.goShell(context);
      }
    } else {
      setState(() {
        _isError = true;
        _alertMessage = res.message;
      });
    }
  }

  Future<void> _handleGoogleLogin() async {
    if (_isLoading || _isAdmin) return;
    final picked = await pickGoogleAccountInteractive(
      context,
      isDarkMode: _isDarkMode,
    );
    if (picked == null || !mounted) return;

    setState(() {
      _isLoading = true;
      _alertMessage = null;
    });
    final auth = AppScope.authOf(context);
    final res = await auth.loginWithGoogle(
      email: picked.email,
      nama: picked.name,
    );
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (res.success && res.data != null) {
      if (widget.returnAfterLogin) {
        Navigator.pop(context, true);
      } else {
        AppRouter.goShell(context);
      }
    } else {
      setState(() {
        _isError = true;
        _alertMessage = res.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bg = _isDarkMode ? const Color(0xFF0B1120) : AppColors.background;
    final surface = _isDarkMode ? const Color(0xFF111827) : Colors.white;
    final fg = _isDarkMode ? const Color(0xFFF8FAFC) : AppColors.textPrimary;
    final muted = _isDarkMode ? const Color(0xFF94A3B8) : AppColors.textMuted;
    final border = _isDarkMode ? const Color(0xFF1F2937) : AppColors.border;
    final fieldFill = _isDarkMode ? const Color(0xFF1E293B) : AppColors.surfaceAlt;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: fg,
        elevation: 0,
        leading: IconButton(
          tooltip: 'Kembali ke Beranda',
          onPressed: _backToGuest,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        actions: [
          IconButton(
            tooltip: _isDarkMode ? 'Mode Terang' : 'Mode Gelap',
            onPressed: () => setState(() => _isDarkMode = !_isDarkMode),
            icon: Icon(
              _isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_outlined,
              size: 20,
              color: muted,
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header Brand Native App
                  Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: _accent.withValues(alpha: 0.22),
                            blurRadius: 20,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: HannaKostLogo(
                        size: 58,
                        gradientColors: _logoGradient,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Masuk ke Hanna Kost',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: fg,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _isAdmin
                        ? 'Panel pengelolaan kamar, penyewa & laporan'
                        : 'Pesan kamar & pantau status hunian Anda',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: muted),
                  ),
                  const SizedBox(height: 22),

                  // Kartu Form Native
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: border),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black
                              .withValues(alpha: _isDarkMode ? 0.22 : 0.04),
                          blurRadius: 20,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Switcher Peran Penyewa / Admin
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: fieldFill,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: border),
                            ),
                            child: Row(
                              children: [
                                _roleTab(
                                  value: 'penyewa',
                                  label: 'Penyewa',
                                  icon: Icons.person_outline_rounded,
                                  muted: muted,
                                ),
                                _roleTab(
                                  value: 'admin',
                                  label: 'Pemilik / Admin',
                                  icon: Icons.admin_panel_settings_outlined,
                                  muted: muted,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Pesan Alert (Info / Error)
                          if (_alertMessage != null) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: _isError
                                    ? AppColors.dangerBg
                                    : AppColors.successBg,
                                borderRadius: BorderRadius.circular(11),
                                border: Border.all(
                                  color: _isError
                                      ? const Color(0xFFFECACA)
                                      : const Color(0xFFBBF7D0),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    _isError
                                        ? Icons.error_outline_rounded
                                        : Icons.info_outline_rounded,
                                    size: 18,
                                    color: _isError
                                        ? AppColors.danger
                                        : AppColors.success,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _alertMessage!,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: _isError
                                            ? AppColors.danger
                                            : AppColors.success,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                          ],

                          // Input Username
                          TextFormField(
                            controller: _usernameCtrl,
                            style: TextStyle(color: fg, fontSize: 14),
                            textInputAction: TextInputAction.next,
                            decoration: _fieldDeco(
                              label: 'Username',
                              hint: _isAdmin
                                  ? 'Masukkan username admin'
                                  : 'Masukkan username penyewa',
                              icon: Icons.person_outline_rounded,
                              fill: fieldFill,
                              border: border,
                              muted: muted,
                            ),
                            validator: (v) => (v ?? '').trim().isEmpty
                                ? 'Username wajib diisi'
                                : null,
                          ),
                          const SizedBox(height: 12),

                          // Input Password
                          TextFormField(
                            controller: _passwordCtrl,
                            obscureText: _obscurePassword,
                            style: TextStyle(color: fg, fontSize: 14),
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _handleLogin(),
                            decoration: _fieldDeco(
                              label: 'Password',
                              hint: 'Masukkan password Anda',
                              icon: Icons.lock_outline_rounded,
                              fill: fieldFill,
                              border: border,
                              muted: muted,
                              suffix: IconButton(
                                onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  size: 19,
                                  color: muted,
                                ),
                              ),
                            ),
                            validator: (v) => (v ?? '').isEmpty
                                ? 'Password wajib diisi'
                                : null,
                          ),
                          const SizedBox(height: 18),

                          // Tombol Masuk Utama
                          FilledButton(
                            onPressed: _isLoading ? null : _handleLogin,
                            style: FilledButton.styleFrom(
                              backgroundColor: _accent,
                              minimumSize: const Size(double.infinity, 48),
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    _isAdmin
                                        ? 'Masuk sebagai Admin'
                                        : 'Masuk',
                                    style: const TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                          ),

                          // Login Google (Khusus Penyewa)
                          if (!_isAdmin) ...[
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(child: Divider(color: border)),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  child: Text(
                                    'atau',
                                    style: TextStyle(fontSize: 12, color: muted),
                                  ),
                                ),
                                Expanded(child: Divider(color: border)),
                              ],
                            ),
                            const SizedBox(height: 14),
                            OutlinedButton(
                              onPressed: _isLoading ? null : _handleGoogleLogin,
                              style: OutlinedButton.styleFrom(
                                backgroundColor: surface,
                                foregroundColor: fg,
                                side: BorderSide(color: border, width: 1.2),
                                minimumSize: const Size(double.infinity, 48),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  GoogleGIcon(size: 19),
                                  SizedBox(width: 10),
                                  Text(
                                    'Lanjutkan dengan Google',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Tautan Daftar (Khusus Penyewa)
                  if (!_isAdmin)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Belum punya akun? ',
                          style: TextStyle(fontSize: 13, color: muted),
                        ),
                        TextButton(
                          onPressed: () => AppRouter.goRegister(
                            context,
                            returnAfterLogin: widget.returnAfterLogin,
                          ),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            'Daftar Sekarang',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: _accent,
                            ),
                          ),
                        ),
                      ],
                    ),

                  const SizedBox(height: 8),
                  Center(
                    child: TextButton(
                      onPressed: _backToGuest,
                      child: Text(
                        widget.returnAfterLogin
                            ? 'Batal & Kembali Melihat Kamar'
                            : 'Lanjut sebagai Tamu',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: muted,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _roleTab({
    required String value,
    required String label,
    required IconData icon,
    required Color muted,
  }) {
    final active = _role == value;
    final activeColor =
        value == 'admin' ? AppColors.adminPrimary : AppColors.primary;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() {
          _role = value;
          _alertMessage = null;
        }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? activeColor : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: active ? Colors.white : muted,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.8,
                  fontWeight: FontWeight.w700,
                  color: active ? Colors.white : muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _fieldDeco({
    required String label,
    required String hint,
    required IconData icon,
    required Color fill,
    required Color border,
    required Color muted,
    Widget? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: fill,
      labelStyle: TextStyle(color: muted, fontSize: 13),
      hintStyle: TextStyle(color: muted.withValues(alpha: 0.7), fontSize: 13),
      prefixIcon: Icon(icon, size: 19, color: muted),
      suffixIcon: suffix,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _accent, width: 1.6),
      ),
    );
  }
}
