import 'package:flutter/material.dart';
import '../core/api.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../widgets/booking_widgets.dart';
import '../widgets/smooth_motion.dart';
import 'pembayaran_page.dart';

/// Halaman Formulir Pendaftaran Kamar bergaya Native Material 3
class PendaftaranFormPage extends StatefulWidget {
  final UserAccount currentUser;
  final KamarModel kamar;

  const PendaftaranFormPage({
    super.key,
    required this.currentUser,
    required this.kamar,
  });

  @override
  State<PendaftaranFormPage> createState() => _PendaftaranFormPageState();
}

class _PendaftaranFormPageState extends State<PendaftaranFormPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _namaCtrl;
  final TextEditingController _telpCtrl = TextEditingController();
  late final TextEditingController _emailCtrl;
  final TextEditingController _tanggalCtrl = TextEditingController();

  DateTime _selectedTanggal = DateTime.now();
  int _durasiSewa = 1;
  bool _setuju = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _namaCtrl = TextEditingController(text: widget.currentUser.nama);
    _emailCtrl = TextEditingController(
      text: widget.currentUser.username.contains('@')
          ? widget.currentUser.username
          : '${widget.currentUser.username}@gmail.com',
    );
    _tanggalCtrl.text = AppFormat.tanggalPendek(_selectedTanggal);
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _telpCtrl.dispose();
    _emailCtrl.dispose();
    _tanggalCtrl.dispose();
    super.dispose();
  }

  int get _totalBiaya => widget.kamar.harga * _durasiSewa;

  DateTime get _tanggalBerakhir => DateTime(
        _selectedTanggal.year,
        _selectedTanggal.month + _durasiSewa,
        _selectedTanggal.day,
      );

  Future<void> _pilihTanggal() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedTanggal.isBefore(today) ? today : _selectedTanggal,
      firstDate: today,
      lastDate: DateTime(today.year + 2),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedTanggal = picked;
        _tanggalCtrl.text = AppFormat.tanggalPendek(picked);
      });
    }
  }

  Future<void> _submit() async {
    if (_submitting) return;
    if (!_formKey.currentState!.validate()) return;

    if (!_setuju) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.danger,
          content: Text('Harap centang persetujuan tata tertib terlebih dahulu.'),
        ),
      );
      return;
    }

    setState(() => _submitting = true);
    final res = await ApiService.kirimPendaftaran(
      idKamar: widget.kamar.id,
      nama: _namaCtrl.text.trim(),
      telepon: _telpCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      tanggalMasuk: AppFormat.sqlDate(_selectedTanggal),
      durasiSewa: _durasiSewa,
    );
    if (!mounted) return;
    setState(() => _submitting = false);

    if (!res.success || res.data == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.danger,
          content: Text(res.message),
        ),
      );
      return;
    }

    final idBaru = AppFormat.toInt(res.data!['id_pendaftaran']);
    final noRef = (res.data!['no_referensi'] ?? 'HK-$idBaru').toString();

    final pendaftaranBaru = PendaftaranModel(
      idPendaftaran: idBaru,
      username: widget.currentUser.username,
      noReferensi: noRef,
      namaPenyewa: _namaCtrl.text.trim(),
      telepon: _telpCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      kamar: widget.kamar,
      tanggalMasuk: _selectedTanggal,
      tanggalBerakhir: _tanggalBerakhir,
      durasiSewa: _durasiSewa,
      statusPendaftaran: 'pending',
      riwayatPembayaran: [],
    );

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        icon: Container(
          width: 56,
          height: 56,
          decoration: const BoxDecoration(
            color: AppColors.successBg,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_rounded,
            size: 32,
            color: AppColors.success,
          ),
        ),
        title: const Text(
          'Pendaftaran Berhasil!',
          textAlign: TextAlign.center,
        ),
        content: Text(
          'Data booking Anda sudah tersimpan dengan nomor referensi $noRef.\n\nLanjutkan ke halaman pembayaran untuk mengunggah bukti transfer.',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          FilledButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushReplacement(
                context,
                smoothRoute(
                  PembayaranPage(
                    currentUser: widget.currentUser,
                    pendaftaran: pendaftaranBaru,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.payment_rounded, size: 18),
            label: const Text('Lanjut ke Pembayaran'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kamar = widget.kamar;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Formulir Pendaftaran',
              style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800),
            ),
            Text(
              'Kamar ${kamar.nomor} • ${AppFormat.rupiah(kamar.harga)}/bln',
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 780),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Row(
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total Biaya Sewa',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                        Text(
                          AppFormat.rupiah(_totalBiaya),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    FilledButton.icon(
                      onPressed: _submitting ? null : _submit,
                      icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                      label: Text(_submitting ? 'Mengirim...' : 'Lanjut Bayar'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
                const BookingStepBar(currentStep: 1),
                const SizedBox(height: 14),

                // Kartu Ringkasan Kamar Terpilih
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(11),
                          child: SizedBox(
                            width: 64,
                            height: 64,
                            child: SmoothNetworkImage(
                              url: kamar.fotoUrl,
                              fit: BoxFit.cover,
                              placeholder: Container(
                                color: AppColors.primaryLight,
                                child: const Icon(
                                  Icons.bed_rounded,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Kamar ${kamar.nomor}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                              Text(
                                '${kamar.ukuran} • ${kamar.lantai}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textMuted,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${AppFormat.rupiah(kamar.harga)} / bulan',
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        StatusBadge.success('Dipilih'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Kartu Data Diri Penyewa
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Data Diri Calon Penyewa',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 14),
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
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _telpCtrl,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'No. HP / WhatsApp Aktif *',
                            hintText: 'Contoh: 0851xxxxxxxx',
                            prefixIcon: Icon(Icons.phone_outlined),
                          ),
                          validator: (v) => (v ?? '').trim().length < 9
                              ? 'Masukkan nomor WhatsApp yang valid'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email Aktif *',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                          validator: (v) =>
                              !(v ?? '').contains('@') ? 'Email tidak valid' : null,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Kartu Jadwal & Durasi Sewa
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Rencana Masuk & Durasi Sewa',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _tanggalCtrl,
                          readOnly: true,
                          onTap: _pilihTanggal,
                          decoration: const InputDecoration(
                            labelText: 'Tanggal Mulai Menempati *',
                            prefixIcon: Icon(Icons.calendar_today_outlined),
                            suffixIcon: Icon(Icons.edit_calendar_rounded),
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Pilih Durasi Sewa',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [1, 3, 6, 12].map((bulan) {
                            return ChoiceChip(
                              label: Text('$bulan Bulan'),
                              selected: _durasiSewa == bulan,
                              onSelected: (_) =>
                                  setState(() => _durasiSewa = bulan),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceAlt,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            children: [
                              _summaryRow(
                                'Periode Sewa',
                                '${AppFormat.tanggalPendek(_selectedTanggal)} – ${AppFormat.tanggalPendek(_tanggalBerakhir)}',
                              ),
                              const SizedBox(height: 4),
                              _summaryRow(
                                'Tarif ($_durasiSewa bln)',
                                AppFormat.rupiah(_totalBiaya),
                                bold: true,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Checkbox Persetujuan
                Card(
                  child: CheckboxListTile(
                    value: _setuju,
                    onChanged: (v) => setState(() => _setuju = v ?? false),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    title: const Text(
                      'Saya menyetujui tata tertib & ketentuan sewa Hanna Kost Pontianak.',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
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

  Widget _summaryRow(String label, String value, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: bold ? 14 : 12.5,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
            color: bold ? AppColors.primary : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
