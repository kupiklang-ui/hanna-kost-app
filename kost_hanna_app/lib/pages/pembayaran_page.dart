import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/api.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../router.dart';
import '../state/app_scope.dart';
import '../utils/file_picker_helper.dart';
import '../widgets/booking_widgets.dart';

/// Halaman Pembayaran Sewa bergaya Native Material 3 (4 kategori metode + Upload Bukti)
class PembayaranPage extends StatefulWidget {
  final UserAccount currentUser;
  final PendaftaranModel pendaftaran;

  const PembayaranPage({
    super.key,
    required this.currentUser,
    required this.pendaftaran,
  });

  @override
  State<PembayaranPage> createState() => _PembayaranPageState();
}

class _PembayaranPageState extends State<PembayaranPage> {
  final TextEditingController _catatanCtrl = TextEditingController();
  PickedFileData? _pickedBukti;
  bool _submitting = false;

  String _category = 'bank'; // 'bank' | 'qris' | 'ewallet' | 'lainnya'
  String _bank = 'BCA';
  String _wallet = 'DANA';
  String _other = 'Tunai';

  static const Map<String, Map<String, dynamic>> _banks = {
    'BCA': {
      'title': 'BANK BCA',
      'number': '1234 5678 9012',
      'raw': '123456789012',
      'holder': 'a/n Hanna Kost Pontianak',
      'colors': [Color(0xFF003D99), Color(0xFF0066CC)],
    },
    'BRI': {
      'title': 'BANK BRI',
      'number': '0071 0102 3456 531',
      'raw': '007101023456531',
      'holder': 'a/n Hanna Kost Pontianak',
      'colors': [Color(0xFF00529C), Color(0xFF0284C7)],
    },
    'BNI': {
      'title': 'BANK BNI',
      'number': '0891 2345 67',
      'raw': '0891234567',
      'holder': 'a/n Hanna Kost Pontianak',
      'colors': [Color(0xFF0F766E), Color(0xFFEA580C)],
    },
    'Mandiri': {
      'title': 'BANK MANDIRI',
      'number': '1460 0098 7654 3',
      'raw': '1460009876543',
      'holder': 'a/n Hanna Kost Pontianak',
      'colors': [Color(0xFF003B73), Color(0xFFD97706)],
    },
  };

  static const Map<String, Map<String, dynamic>> _wallets = {
    'DANA': {
      'title': 'DANA',
      'number': '0851 9199 6103',
      'raw': '085191996103',
      'holder': 'a/n Hanna Kost Pontianak',
      'colors': [Color(0xFF0284C7), Color(0xFF38BDF8)],
    },
    'OVO': {
      'title': 'OVO',
      'number': '0851 9199 6103',
      'raw': '085191996103',
      'holder': 'a/n Hanna Kost Pontianak',
      'colors': [Color(0xFF4C1D95), Color(0xFF7C3AED)],
    },
    'GoPay': {
      'title': 'GOPAY',
      'number': '0851 9199 6103',
      'raw': '085191996103',
      'holder': 'a/n Hanna Kost Pontianak',
      'colors': [Color(0xFF047857), Color(0xFF10B981)],
    },
    'ShopeePay': {
      'title': 'SHOPEEPAY',
      'number': '0851 9199 6103',
      'raw': '085191996103',
      'holder': 'a/n Hanna Kost Pontianak',
      'colors': [Color(0xFFC2410C), Color(0xFFFB923C)],
    },
  };

  int get _totalBayar =>
      widget.pendaftaran.kamar.harga * widget.pendaftaran.durasiSewa;

  String get _methodLabel => switch (_category) {
        'qris' => 'QRIS (Scan QR)',
        'ewallet' => 'E-Wallet $_wallet',
        'lainnya' => _other == 'Tunai' ? 'Bayar Tunai di Kost' : 'Gerai $_other',
        _ => 'Transfer Bank $_bank',
      };

  @override
  void dispose() {
    _catatanCtrl.dispose();
    super.dispose();
  }

  void _copy(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.primary,
        content: Text('$label berhasil disalin!'),
      ),
    );
  }

  Future<void> _pilihBukti() async {
    final file = await pickLocalFile(accept: 'image/*,application/pdf');
    if (file != null && mounted) {
      setState(() => _pickedBukti = file);
    }
  }

  Future<void> _kirimPembayaran() async {
    if (_submitting) return;
    if (_pickedBukti == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.danger,
          content: Text('Silakan pilih file bukti pembayaran terlebih dahulu.'),
        ),
      );
      return;
    }

    setState(() => _submitting = true);
    final res = await ApiService.kirimPembayaran(
      idPendaftaran: widget.pendaftaran.idPendaftaran,
      fileName: _pickedBukti!.name,
      fileBytes: _pickedBukti!.bytes,
    );
    if (!mounted) return;
    setState(() => _submitting = false);

    if (!res.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.danger,
          content: Text(res.message),
        ),
      );
      return;
    }

    final noTrx = (res.data != null && res.data!.isNotEmpty)
        ? res.data!
        : 'HK-PAY-${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}';

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        icon: Container(
          width: 56,
          height: 56,
          decoration: const BoxDecoration(
            color: AppColors.warningBg,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.hourglass_top_rounded,
            size: 30,
            color: AppColors.warning,
          ),
        ),
        title: const Text(
          'Bukti Pembayaran Terkirim',
          textAlign: TextAlign.center,
        ),
        content: Text(
          'No. Transaksi: $noTrx\nMetode: $_methodLabel\n\nAdmin akan segera memverifikasi pembayaran Anda. Pantau progresnya di menu Kamar Saya.',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          FilledButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              AppScope.kostOf(context)
                  .loadTenantData(widget.currentUser.username);
              AppRouter.goShell(context, initialTab: 2);
            },
            icon: const Icon(Icons.key_rounded, size: 18),
            label: const Text('Pantau di Kamar Saya'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.pendaftaran;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Pembayaran Sewa',
              style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800),
            ),
            Text(
              'Kamar ${p.kamar.nomor} • Ref ${p.noReferensi}',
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
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _methodLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                          Text(
                            AppFormat.rupiah(_totalBayar),
                            style: const TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    FilledButton.icon(
                      onPressed: _submitting ? null : _kirimPembayaran,
                      icon: const Icon(Icons.send_rounded, size: 17),
                      label: Text(_submitting ? 'Mengirim...' : 'Kirim Bukti'),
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
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            children: [
              const BookingStepBar(currentStep: 2),
              const SizedBox(height: 14),

              // 1. Kartu Total Tagihan
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primary, AppColors.secondary],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'TOTAL TAGIHAN SEWA',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                        InkWell(
                          borderRadius: BorderRadius.circular(999),
                          onTap: () =>
                              _copy(_totalBayar.toString(), 'Nominal pembayaran'),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.copy_rounded,
                                    size: 13, color: Colors.white),
                                SizedBox(width: 4),
                                Text(
                                  'Salin Nominal',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      AppFormat.rupiah(_totalBayar),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 27,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Kamar ${p.kamar.nomor} • ${p.durasiSewa} Bulan • Masuk ${AppFormat.tanggalPendek(p.tanggalMasuk)}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 2. Pilih Metode Pembayaran (4 Kategori)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pilih Metode Pembayaran',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _catChip('Transfer Bank', 'bank',
                                Icons.account_balance_outlined),
                            _catChip('QRIS', 'qris', Icons.qr_code_2_rounded),
                            _catChip('E-Wallet', 'ewallet',
                                Icons.account_balance_wallet_outlined),
                            _catChip(
                                'Lainnya', 'lainnya', Icons.storefront_outlined),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      _buildMethodDetail(),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // 3. Upload Bukti Transfer
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Unggah Bukti Pembayaran',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Unggah screenshot struk transfer / QRIS (JPG, PNG, atau PDF).',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 12),
                      InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: _pilihBukti,
                        child: Container(
                          width: double.infinity,
                          height: 160,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceAlt,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: _pickedBukti != null
                                  ? AppColors.primary
                                  : AppColors.border,
                              width: 1.4,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: _pickedBukti != null
                              ? Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    if (!_pickedBukti!.name
                                        .toLowerCase()
                                        .endsWith('.pdf'))
                                      Image.memory(
                                        _pickedBukti!.bytes,
                                        fit: BoxFit.cover,
                                      )
                                    else
                                      const Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.picture_as_pdf_rounded,
                                            size: 42,
                                            color: AppColors.danger,
                                          ),
                                          SizedBox(height: 6),
                                          Text('File PDF Terpilih'),
                                        ],
                                      ),
                                    Positioned(
                                      left: 10,
                                      bottom: 10,
                                      right: 48,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.black54,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          _pickedBukti!.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 11.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 8,
                                      right: 8,
                                      child: CircleAvatar(
                                        radius: 15,
                                        backgroundColor: Colors.black54,
                                        child: IconButton(
                                          padding: EdgeInsets.zero,
                                          iconSize: 16,
                                          color: Colors.white,
                                          icon: const Icon(Icons.close),
                                          onPressed: () => setState(
                                              () => _pickedBukti = null),
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              : const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.cloud_upload_outlined,
                                      size: 38,
                                      color: AppColors.primary,
                                    ),
                                    SizedBox(height: 6),
                                    Text(
                                      'Ketuk untuk Pilih File Bukti Transfer',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      'JPG, PNG, atau PDF',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _catatanCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Catatan (Opsional)',
                          hintText: 'Contoh: Transfer dari rekening a/n ...',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _catChip(String label, String key, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        avatar: Icon(icon, size: 16),
        label: Text(label),
        selected: _category == key,
        onSelected: (_) => setState(() => _category = key),
      ),
    );
  }

  Widget _buildMethodDetail() {
    if (_category == 'bank') {
      final info = _banks[_bank]!;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _banks.keys
                .map(
                  (b) => ChoiceChip(
                    label: Text(b),
                    selected: _bank == b,
                    onSelected: (_) => setState(() => _bank = b),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 12),
          _accountCard(info),
        ],
      );
    }

    if (_category == 'ewallet') {
      final info = _wallets[_wallet]!;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _wallets.keys
                .map(
                  (w) => ChoiceChip(
                    label: Text(w),
                    selected: _wallet == w,
                    onSelected: (_) => setState(() => _wallet = w),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 12),
          _accountCard(info),
        ],
      );
    }

    if (_category == 'qris') {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            const Text(
              'QRIS HANNA KOST PONTIANAK',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 13.5,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: const SizedBox(
                width: 156,
                height: 156,
                child: CustomPaint(painter: _SimpleQrisPainter()),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Scan QR melalui m-Banking / DANA / OVO / GoPay sebesar ${AppFormat.rupiah(_totalBayar)} lalu unggah buktinya di bawah.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      );
    }

    // Lainnya
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: ['Tunai', 'Alfamart', 'Indomaret']
              .map(
                (o) => ChoiceChip(
                  label: Text(o),
                  selected: _other == o,
                  onSelected: (_) => setState(() => _other = o),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surfaceAlt,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Text(
            _other == 'Tunai'
                ? 'Bayar langsung ke pengelola Hanna Kost (Gg. Usaha Maju 9b, Pontianak Selatan) dan foto kuitansi untuk diunggah di bawah.'
                : 'Lakukan top-up/pembayaran ke DANA/OVO 0851-9199-6103 (Hanna Kost) melalui kasir $_other lalu unggah foto struknya.',
            style: const TextStyle(
              fontSize: 12.5,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _accountCard(Map<String, dynamic> info) {
    final colors = (info['colors'] as List<Color>);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            info['title'].toString(),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.7,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  info['number'].toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 34),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                ),
                onPressed: () =>
                    _copy(info['raw'].toString(), info['title'].toString()),
                icon: const Icon(Icons.copy_rounded, size: 14),
                label: const Text('Salin', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            info['holder'].toString(),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _SimpleQrisPainter extends CustomPainter {
  const _SimpleQrisPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF0F172A);
    const grid = 15;
    final cell = size.width / grid;

    void drawFinder(int gx, int gy) {
      for (int r = 0; r < 5; r++) {
        for (int c = 0; c < 5; c++) {
          final isBorder = r == 0 || r == 4 || c == 0 || c == 4;
          final isCenter = r == 2 && c == 2;
          if (isBorder || isCenter) {
            canvas.drawRect(
              Rect.fromLTWH((gx + c) * cell, (gy + r) * cell, cell - 0.8, cell - 0.8),
              paint,
            );
          }
        }
      }
    }

    drawFinder(0, 0);
    drawFinder(grid - 5, 0);
    drawFinder(0, grid - 5);

    for (int r = 0; r < grid; r++) {
      for (int c = 0; c < grid; c++) {
        final inFinder =
            (r < 6 && c < 6) || (r < 6 && c >= grid - 6) || (r >= grid - 6 && c < 6);
        if (inFinder) continue;
        if ((r * 7 + c * 11 + r * c) % 3 == 0) {
          canvas.drawRect(
            Rect.fromLTWH(c * cell, r * cell, cell - 0.8, cell - 0.8),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
