import 'package:flutter/material.dart';
import '../services/google_auth_service.dart';

/// Membuka pemilih akun Google:
/// 1. Jika Google OAuth Client ID sudah diisi & diakses lewat HTTPS / localhost ->
///    langsung membuka popup resmi Google Account Chooser (accounts.google.com).
/// 2. Jika belum diisi Client ID atau diakses via IP HTTP lokal ->
///    menampilkan dialog "Pilih akun Google" bergaya Google dengan daftar akun tersimpan di perangkat.
Future<GooglePickedAccount?> pickGoogleAccountInteractive(
  BuildContext context, {
  bool isDarkMode = false,
}) async {
  // Jalur 1: Popup Google Account Chooser resmi (Google Identity Services OAuth 2.0)
  if (GoogleAuthService.canLaunchOfficialGooglePicker) {
    final res = await GoogleAuthService.pickAccountOfficial();
    if (res.ok && res.account != null) {
      return res.account;
    }
    // Jika user menutup popup sendiri, batalkan dengan tenang
    if (res.code == 'POPUP_ERROR' || res.code == 'AUTH_ERROR') {
      return null;
    }
  }

  if (!context.mounted) return null;

  // Jalur 2: Dialog "Pilih akun Google" (menampilkan akun tersimpan di HP/laptop + tambah akun lain)
  return showDialog<GooglePickedAccount>(
    context: context,
    builder: (ctx) => _GoogleAccountChooserDialog(isDarkMode: isDarkMode),
  );
}

class _GoogleAccountChooserDialog extends StatefulWidget {
  final bool isDarkMode;
  const _GoogleAccountChooserDialog({required this.isDarkMode});

  @override
  State<_GoogleAccountChooserDialog> createState() =>
      _GoogleAccountChooserDialogState();
}

class _GoogleAccountChooserDialogState
    extends State<_GoogleAccountChooserDialog> {
  late List<GooglePickedAccount> _accounts;
  bool _showAddForm = false;
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _namaCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _accounts = GoogleAuthService.getRecentAccounts();
    _showAddForm = _accounts.isEmpty;
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _namaCtrl.dispose();
    super.dispose();
  }

  void _selectAccount(GooglePickedAccount acc) {
    GoogleAuthService.saveRecentAccount(acc);
    Navigator.pop(context, acc);
  }

  void _submitNewAccount() {
    if (!_formKey.currentState!.validate()) return;
    final email = _emailCtrl.text.trim();
    final nama = _namaCtrl.text.trim().isNotEmpty
        ? _namaCtrl.text.trim()
        : email.split('@').first;
    final acc = GooglePickedAccount(email: email, name: nama);
    _selectAccount(acc);
  }

  @override
  Widget build(BuildContext context) {
    final bg = widget.isDarkMode ? const Color(0xFF1E293B) : Colors.white;
    final fg = widget.isDarkMode ? Colors.white : const Color(0xFF0F172A);
    final muted =
        widget.isDarkMode ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final border =
        widget.isDarkMode ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final tileBg =
        widget.isDarkMode ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);

    final needsClientId = !GoogleAuthService.hasClientId;
    final needsHttps = !GoogleAuthService.isOriginSupportedByGoogleOAuth;

    return Dialog(
      backgroundColor: bg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header bergaya Google Account Chooser
              Row(
                children: [
                  const GoogleGIcon(size: 26),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pilih akun Google',
                          style: TextStyle(
                            fontSize: 17.5,
                            fontWeight: FontWeight.w800,
                            color: fg,
                          ),
                        ),
                        Text(
                          'untuk melanjutkan ke Hanna Kost',
                          style: TextStyle(fontSize: 12.5, color: muted),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close_rounded, color: muted, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Daftar akun tersimpan (1-klik langsung masuk!)
              if (_accounts.isNotEmpty) ...[
                ..._accounts.map((acc) {
                  final initial = acc.name.trim().isNotEmpty
                      ? acc.name.trim().substring(0, 1).toUpperCase()
                      : 'G';
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: tileBg,
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(color: border),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 2,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                      leading: CircleAvatar(
                        radius: 20,
                        backgroundColor: const Color(0xFF0284C7),
                        child: Text(
                          initial,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      title: Text(
                        acc.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: fg,
                        ),
                      ),
                      subtitle: Text(
                        acc.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                      trailing: IconButton(
                        tooltip: 'Hapus dari daftar',
                        icon: Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: muted,
                        ),
                        onPressed: () {
                          GoogleAuthService.removeRecentAccount(acc.email);
                          setState(() {
                            _accounts = GoogleAuthService.getRecentAccounts();
                            if (_accounts.isEmpty) _showAddForm = true;
                          });
                        },
                      ),
                      onTap: () => _selectAccount(acc),
                    ),
                  );
                }),
                if (!_showAddForm)
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() => _showAddForm = true),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: border),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.person_add_alt_1_outlined,
                            size: 20,
                            color: muted,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Gunakan akun Google lain',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: fg,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],

              // Form tambah akun Google baru
              if (_showAddForm) ...[
                if (_accounts.isNotEmpty) const SizedBox(height: 12),
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Email Google',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: fg,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        style: TextStyle(color: fg, fontSize: 14),
                        decoration: InputDecoration(
                          hintText: 'nama@gmail.com',
                          hintStyle: TextStyle(color: muted),
                          prefixIcon: Icon(
                            Icons.mail_outline_rounded,
                            color: muted,
                            size: 19,
                          ),
                          filled: true,
                          fillColor: tileBg,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 13,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: border),
                          ),
                        ),
                        validator: (v) {
                          final val = (v ?? '').trim();
                          if (val.isEmpty || !val.contains('@')) {
                            return 'Masukkan alamat email Google yang valid';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Nama Lengkap',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: fg,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _namaCtrl,
                        autofillHints: const [AutofillHints.name],
                        style: TextStyle(color: fg, fontSize: 14),
                        decoration: InputDecoration(
                          hintText: 'Nama profil Google Anda',
                          hintStyle: TextStyle(color: muted),
                          prefixIcon: Icon(
                            Icons.person_outline_rounded,
                            color: muted,
                            size: 19,
                          ),
                          filled: true,
                          fillColor: tileBg,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 13,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: border),
                          ),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Nama lengkap wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 45,
                        child: ElevatedButton(
                          onPressed: _submitNewAccount,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0284C7),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Lanjutkan dengan Akun Ini',
                            style: TextStyle(
                              fontSize: 13.8,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Catatan status OAuth Google resmi
              if (needsClientId || needsHttps) ...[
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0284C7).withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color(0xFF0284C7).withValues(alpha: 0.22),
                    ),
                  ),
                  child: Text(
                    needsClientId
                        ? 'Info: Untuk memunculkan daftar akun Google otomatis dari perangkat, isi Google OAuth Client ID di google_auth_service.dart (akun yang dipilih di sini otomatis tersimpan untuk 1-klik berikutnya).'
                        : 'Info: Google OAuth otomatis hanya diizinkan pada alamat localhost atau HTTPS (bukan IP HTTP lokal). Akun yang Anda pilih di sini otomatis tersimpan untuk 1-klik berikutnya.',
                    style: TextStyle(
                      fontSize: 11.2,
                      color: muted,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Ikon "G" Google berwarna modern
class GoogleGIcon extends StatelessWidget {
  final double size;
  const GoogleGIcon({super.key, this.size = 20});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _GoogleGPainter()),
    );
  }
}

class _GoogleGPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.19;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    paint.color = const Color(0xFFEA4335);
    canvas.drawArc(rect, -2.55, 1.75, false, paint);
    paint.color = const Color(0xFFFBBC05);
    canvas.drawArc(rect, 2.25, 1.5, false, paint);
    paint.color = const Color(0xFF34A853);
    canvas.drawArc(rect, 0.75, 1.55, false, paint);
    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(rect, -0.1, 0.9, false, paint);

    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.square;
    canvas.drawLine(
      Offset(size.width * 0.52, size.height * 0.5),
      Offset(size.width * 0.88, size.height * 0.5),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
