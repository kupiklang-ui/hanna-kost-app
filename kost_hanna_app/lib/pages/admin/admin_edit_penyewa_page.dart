import 'package:flutter/material.dart';
import '../../core/api.dart';
import '../../core/theme.dart';

/// Halaman Edit Data Penyewa (Admin) bergaya native Material 3
class AdminEditPenyewaPage extends StatefulWidget {
  final UserAccount currentUser;
  final int idPendaftaran;
  final String initialNama;
  final String initialTelepon;
  final String initialEmail;
  final String nomorKamar;

  const AdminEditPenyewaPage({
    super.key,
    required this.currentUser,
    required this.idPendaftaran,
    required this.initialNama,
    required this.initialTelepon,
    required this.initialEmail,
    this.nomorKamar = '-',
  });

  @override
  State<AdminEditPenyewaPage> createState() => _AdminEditPenyewaPageState();
}

class _AdminEditPenyewaPageState extends State<AdminEditPenyewaPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaCtrl;
  late final TextEditingController _telpCtrl;
  late final TextEditingController _emailCtrl;
  String? _errorMsg;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _namaCtrl = TextEditingController(text: widget.initialNama);
    _telpCtrl = TextEditingController(text: widget.initialTelepon);
    _emailCtrl = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _telpCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (_saving) return;
    setState(() => _errorMsg = null);
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    final res = await ApiService.updatePenyewa(
      idPendaftaran: widget.idPendaftaran,
      nama: _namaCtrl.text.trim(),
      telepon: _telpCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
    );
    if (!mounted) return;
    setState(() => _saving = false);

    if (res.success) {
      Navigator.pop(context, res.message);
    } else {
      setState(() => _errorMsg = res.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.light(isAdmin: true),
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Edit Data Penyewa',
                style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800),
              ),
              Text(
                'Kamar ${widget.nomorKamar} • ID #${widget.idPendaftaran}',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_errorMsg != null) ...[
                  Card(
                    color: AppColors.dangerBg,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        _errorMsg!,
                        style: const TextStyle(
                          color: AppColors.danger,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextFormField(
                            controller: _namaCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Nama Lengkap *',
                              prefixIcon: Icon(Icons.person_outline_rounded),
                            ),
                            validator: (v) => (v ?? '').trim().isEmpty
                                ? 'Nama lengkap wajib diisi'
                                : null,
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _telpCtrl,
                            keyboardType: TextInputType.phone,
                            decoration: const InputDecoration(
                              labelText: 'No. HP / WhatsApp *',
                              prefixIcon: Icon(Icons.phone_outlined),
                            ),
                            validator: (v) => (v ?? '').trim().isEmpty
                                ? 'Nomor telepon wajib diisi'
                                : null,
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _emailCtrl,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                              labelText: 'Email Penyewa',
                              prefixIcon: Icon(Icons.email_outlined),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: _saving
                                      ? null
                                      : () => Navigator.pop(context),
                                  child: const Text('Batal'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                flex: 2,
                                child: FilledButton.icon(
                                  onPressed: _saving ? null : _simpan,
                                  icon: const Icon(Icons.save_outlined, size: 18),
                                  label: Text(
                                    _saving ? 'Menyimpan...' : 'Simpan Perubahan',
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
