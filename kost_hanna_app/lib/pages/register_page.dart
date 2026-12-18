import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../router.dart';
import '../state/app_scope.dart';
import '../widgets/google_account_picker_dialog.dart';
import '../widgets/hanna_logo.dart';
import '../widgets/smooth_motion.dart';
import 'login_page.dart';

/// Halaman Daftar Akun Penyewa bergaya Native Mobile App Material 3
class RegisterPage extends StatefulWidget {
  final bool returnAfterLogin;

  const RegisterPage({super.key, this.returnAfterLogin = false});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  String? _alertMessage;
  bool _isError = false;
  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _isDarkMode = false;

  @override
  void dispose() {
    _namaCtrl.dispose();
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _backToLogin() {
    Navigator.pushReplacement(
      context,
      smoothRoute(LoginPage(returnAfterLogin: widget.returnAfterLogin)),
    );
  }

  Future<void> _handleRegister() async {
    if (_isLoading) return;
    setState(() => _alertMessage = null);
    if (!_formKey.currentState!.validate()) return;

    final nama = _namaCtrl.text.trim();
    final username = _usernameCtrl.text.trim();
    final password = _passwordCtrl.text;

    setState(() => _isLoading = true);
    final auth = AppScope.authOf(context);
    final regRes = await auth.register(
      nama: nama,
      username: username,
      password: password,
    );
    if (!mounted) return;

    if (!regRes.success) {
      setState(() {
        _isLoading = false;
        _isError = true;
        _alertMessage = regRes.message;
      });
      return;
    }

    final loginRes = await auth.login(
      username: username,
      password: password,
      role: 'penyewa',
    );
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (loginRes.success && loginRes.data != null) {
      auth.setAuthenticatedUser(loginRes.data!, justRegistered: true);
      if (widget.returnAfterLogin) {
        Navigator.pop(context, true);
      } else {
        AppRouter.goShell(context);
      }
    } else {
      AppRouter.goLogin(
        context,
        message: 'Akun penyewa berhasil dibuat. Silakan masuk sekarang.',
      );
    }
  }

  Future<void> _handleGoogleRegister() async {
    if (_isLoading) return;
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
      justRegistered: true,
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
          tooltip: 'Kembali ke Login',
          onPressed: _backToLogin,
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
                  const Center(child: HannaKostLogo(size: 56)),
                  const SizedBox(height: 14),
                  Text(
                    'Buat Akun Penyewa',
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
                    'Daftar gratis untuk mulai memesan kamar kost',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: muted),
                  ),
                  const SizedBox(height: 20),

                  // Kartu Form Daftar Native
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
                            const SizedBox(height: 14),
                          ],
                          TextFormField(
                            controller: _namaCtrl,
                            style: TextStyle(color: fg, fontSize: 14),
                            textInputAction: TextInputAction.next,
                            decoration: _fieldDeco(
                              label: 'Nama Lengkap',
                              hint: 'Nama sesuai KTP',
                              icon: Icons.badge_outlined,
                              fill: fieldFill,
                              border: border,
                              muted: muted,
                            ),
                            validator: (v) => (v ?? '').trim().isEmpty
                                ? 'Nama lengkap wajib diisi'
                                : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _usernameCtrl,
                            style: TextStyle(color: fg, fontSize: 14),
                            textInputAction: TextInputAction.next,
                            decoration: _fieldDeco(
                              label: 'Username',
                              hint: 'Contoh: aditya99',
                              icon: Icons.person_outline_rounded,
                              fill: fieldFill,
                              border: border,
                              muted: muted,
                            ),
                            validator: (v) => (v ?? '').trim().length < 3
                                ? 'Username minimal 3 karakter'
                                : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _passwordCtrl,
                            obscureText: _obscurePassword,
                            style: TextStyle(color: fg, fontSize: 14),
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _handleRegister(),
                            decoration: _fieldDeco(
                              label: 'Password',
                              hint: 'Minimal 6 karakter',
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
                            validator: (v) => (v ?? '').length < 6
                                ? 'Password minimal 6 karakter'
                                : null,
                          ),
                          const SizedBox(height: 18),
                          FilledButton(
                            onPressed: _isLoading ? null : _handleRegister,
                            style: FilledButton.styleFrom(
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
                                : const Text(
                                    'Daftar Sekarang',
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                          ),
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
                            onPressed:
                                _isLoading ? null : _handleGoogleRegister,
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
                                  'Daftar dengan Google',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Sudah punya akun? ',
                        style: TextStyle(fontSize: 13, color: muted),
                      ),
                      TextButton(
                        onPressed: _backToLogin,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Masuk di sini',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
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
        borderSide: const BorderSide(color: AppColors.primary, width: 1.6),
      ),
    );
  }
}
