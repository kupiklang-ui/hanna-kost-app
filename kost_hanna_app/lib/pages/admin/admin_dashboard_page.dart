import 'package:flutter/material.dart';
import '../../core/api.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../router.dart';
import '../../state/app_scope.dart';
import '../../utils/whatsapp_helper.dart';
import '../../widgets/hanna_logo.dart';
import '../../widgets/smooth_motion.dart';

/// Dashboard Pemilik / Admin 100% Native Mobile Material 3 (Tanpa DataTable Web)
class AdminDashboardPage extends StatefulWidget {
  final ValueChanged<int> onSwitchTab;

  const AdminDashboardPage({
    super.key,
    required this.onSwitchTab,
  });

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  String _selectedQueue = 'pendaftaran'; // 'pendaftaran' | 'verifikasi' | 'aktif'

  Future<void> _refresh() async {
    await AppScope.kostOf(context).loadAdminDashboard();
  }

  void _snack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppColors.danger : AppColors.success,
      ),
    );
  }

  void _confirmLogout() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar Panel Pemilik?'),
        content: const Text('Sesi Admin akan diakhiri dan kembali ke halaman login.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () {
              Navigator.pop(ctx);
              AppScope.kostOf(context).clear();
              AppScope.authOf(context).logout();
              AppRouter.goLogin(context, message: 'Anda telah berhasil logout.');
            },
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  void _openRangeSheet(String currentRange) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Rentang Grafik Pendapatan',
              style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            for (final opt in const [
              ('1-bulan', '1 Bulan Terakhir'),
              ('3-bulan', '3 Bulan Terakhir'),
              ('6-bulan', '6 Bulan Terakhir'),
              ('1-tahun', '1 Tahun Terakhir'),
            ])
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                title: Text(
                  opt.$2,
                  style: TextStyle(
                    fontWeight: currentRange == opt.$1
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
                trailing: currentRange == opt.$1
                    ? const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.adminPrimary,
                      )
                    : null,
                onTap: () {
                  Navigator.pop(ctx);
                  AppScope.kostOf(context).loadAdminDashboard(range: opt.$1);
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _setujuiPendaftaran(Map<String, dynamic> pb) async {
    final id = AppFormat.toInt(pb['id_pendaftaran']);
    final nama = (pb['nama'] ?? '-').toString();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Setujui Pendaftaran?'),
        content: Text(
          'Setujui pengajuan sewa Kamar ${pb['nomor_kamar'] ?? '-'} atas nama $nama?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.success),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Setujui'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    final res = await AppScope.kostOf(context).setujuiPendaftaran(id);
    _snack(res.message, isError: !res.success);
  }

  Future<void> _verifikasiPembayaran(Map<String, dynamic> pay) async {
    final id = AppFormat.toInt(pay['id_pembayaran']);
    final nama = (pay['nama'] ?? '-').toString();
    final nominal = AppFormat.toInt(pay['jumlah_bayar']);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Verifikasi Pembayaran?'),
        content: Text(
          'Konfirmasi pembayaran ${AppFormat.rupiah(nominal)} dari $nama sebagai LUNAS?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.success),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Verifikasi'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    final res = await AppScope.kostOf(context).verifikasiPembayaran(id);
    _snack(res.message, isError: !res.success);
  }

  Future<void> _tolakPembayaran(Map<String, dynamic> pay) async {
    final id = AppFormat.toInt(pay['id_pembayaran']);
    final nama = (pay['nama'] ?? '-').toString();
    final nominal = AppFormat.toInt(pay['jumlah_bayar']);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tolak Pembayaran?'),
        content: Text(
          'Yakin ingin menolak bukti pembayaran ${AppFormat.rupiah(nominal)} dari $nama?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Tolak'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    final res = await AppScope.kostOf(context).tolakPembayaran(id);
    _snack(res.message, isError: !res.success);
  }

  void _lihatBuktiPembayaran(Map<String, dynamic> pay) {
    final nama = (pay['nama'] ?? '-').toString();
    final nomorKamar = (pay['nomor_kamar'] ?? '-').toString();
    final nominal = AppFormat.toInt(pay['jumlah_bayar']);
    final buktiUrl = (pay['bukti_url'] ?? '').toString();
    final buktiFile = (pay['bukti_transfer'] ?? '-').toString();

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Bukti Transfer — $nama',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    if (buktiUrl.isNotEmpty &&
                        !buktiUrl.toLowerCase().endsWith('.pdf'))
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          buktiUrl,
                          height: 200,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => const Icon(
                            Icons.image_not_supported_outlined,
                            size: 48,
                            color: AppColors.textMuted,
                          ),
                        ),
                      )
                    else
                      const Icon(
                        Icons.receipt_long_rounded,
                        size: 48,
                        color: AppColors.adminPrimary,
                      ),
                    const SizedBox(height: 8),
                    Text(
                      buktiFile,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _kvRow('Kamar', 'Kamar $nomorKamar'),
              _kvRow('Nominal', AppFormat.rupiah(nominal)),
              _kvRow(
                'Tanggal',
                pay['tgl_bayar'] != null
                    ? AppFormat.tanggalPendek(AppFormat.toDate(pay['tgl_bayar']))
                    : '-',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Future<void> _akhiriSewa(Map<String, dynamic> pa) async {
    final id = AppFormat.toInt(pa['id_pendaftaran']);
    final nama = (pa['nama'] ?? '-').toString();
    final kamar = (pa['nomor_kamar'] ?? '-').toString();

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Akhiri Kontrak Sewa?'),
        content: Text(
          'Selesaikan kontrak sewa $nama di Kamar $kamar? Status kamar akan kembali kosong.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Akhiri Sewa'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    final res = await AppScope.kostOf(context).akhiriSewa(id);
    _snack(res.message, isError: !res.success);
  }

  @override
  Widget build(BuildContext context) {
    final kost = AppScope.kostOf(context);
    final user = AppScope.authOf(context).currentUser!;

    return ListenableBuilder(
      listenable: kost,
      builder: (context, _) {
        final d = kost.adminDashboard;
        final pendaftaran = d?.pendaftaranBaru ?? [];
        final verifikasi = d?.pembayaranMenunggu ?? [];
        final aktif = d?.penyewaAktif ?? [];
        final grafik = d?.grafik ?? [];
        final keluhan = kost.keluhanList;
        final pengumuman = kost.pengumumanList;
        final jatuhTempoList = _getSegeraJatuhTempo(aktif);

        return Scaffold(
          appBar: AppBar(
            title: const Row(
              children: [
                HannaKostLogo(
                  size: 32,
                  gradientColors: [
                    AppColors.adminPrimary,
                    AppColors.adminAccent,
                    Color(0xFF0EA5E9),
                  ],
                ),
                SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Dashboard Pemilik',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Hanna Kost • Panel Admin',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Muat ulang',
                onPressed: _refresh,
                icon: const Icon(Icons.refresh_rounded),
              ),
              IconButton(
                tooltip: 'Keluar',
                onPressed: _confirmLogout,
                icon: const Icon(
                  Icons.logout_rounded,
                  color: AppColors.danger,
                ),
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: _refresh,
            color: AppColors.adminPrimary,
            child: kost.loadingAdminDashboard && d == null
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                    children: [
                      // Tanggal & error banner
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          StatusBadge(
                            label: AppFormat.tanggalPendek(DateTime.now()),
                            background: Colors.white,
                            foreground: AppColors.textSecondary,
                            icon: Icons.calendar_today_outlined,
                          ),
                          TextButton.icon(
                            onPressed: () =>
                                _openRangeSheet(kost.dashboardRange),
                            icon: const Icon(Icons.bar_chart_rounded, size: 16),
                            label: Text(_rangeLabel(kost.dashboardRange)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      if (kost.adminError != null) ...[
                        Card(
                          color: AppColors.dangerBg,
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(
                              kost.adminError!,
                              style: const TextStyle(
                                color: AppColors.danger,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

                      // Grid Kartu Statistik KPI (2 kolom di HP, 4 kolom di Layar Lebar)
                      LayoutBuilder(
                        builder: (context, box) {
                          final cols = box.maxWidth >= 720 ? 4 : 2;
                          return GridView.count(
                            crossAxisCount: cols,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            childAspectRatio: cols == 4 ? 1.85 : 1.62,
                            children: [
                              _kpiCard(
                                label: 'SISA UNIT',
                                value: '${d?.sisaUnit ?? 0} Kamar',
                                icon: Icons.meeting_room_outlined,
                                accent: AppColors.adminPrimary,
                                bg: AppColors.adminPrimaryLight,
                              ),
                              _kpiCard(
                                label: 'KAMAR TERISI',
                                value: '${d?.kamarTerisi ?? 0} Kamar',
                                icon: Icons.key_rounded,
                                accent: AppColors.secondary,
                                bg: AppColors.secondaryLight,
                              ),
                              _kpiCard(
                                label: 'PERLU VERIFIKASI',
                                value: '${d?.menungguVerif ?? 0} Antrean',
                                icon: Icons.verified_outlined,
                                accent: (d?.menungguVerif ?? 0) > 0
                                    ? AppColors.warning
                                    : AppColors.textMuted,
                                bg: (d?.menungguVerif ?? 0) > 0
                                    ? AppColors.warningBg
                                    : const Color(0xFFF1F5F9),
                              ),
                              _kpiCard(
                                label: 'PENDAPATAN',
                                value: AppFormat.rupiah(d?.pendapatan ?? 0),
                                icon: Icons.payments_outlined,
                                accent: AppColors.success,
                                bg: AppColors.successBg,
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 16),

                      // Grafik Pendapatan Ringkas (Card Native)
                      _buildRevenueCard(grafik, kost.dashboardRange),
                      const SizedBox(height: 14),

                      // Kartu Pengingat Jatuh Tempo (H-7 / Lewat) + 1-Klik Tagih WA
                      if (jatuhTempoList.isNotEmpty) ...[
                        _buildJatuhTempoCard(jatuhTempoList),
                        const SizedBox(height: 16),
                      ],

                      // Segmented Filter Antrean Operasional
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _queueTab(
                              id: 'pendaftaran',
                              label: 'Pendaftaran',
                              count: pendaftaran.length,
                              highlight: pendaftaran.isNotEmpty,
                            ),
                            const SizedBox(width: 8),
                            _queueTab(
                              id: 'verifikasi',
                              label: 'Verifikasi',
                              count: verifikasi.length,
                              highlight: verifikasi.isNotEmpty,
                            ),
                            const SizedBox(width: 8),
                            _queueTab(
                              id: 'aktif',
                              label: 'Penyewa Aktif',
                              count: aktif.length,
                            ),
                            const SizedBox(width: 8),
                            _queueTab(
                              id: 'keluhan',
                              label: 'Keluhan',
                              count: kost.keluhanAktifCount,
                              highlight: kost.keluhanAktifCount > 0,
                            ),
                            const SizedBox(width: 8),
                            _queueTab(
                              id: 'pengumuman',
                              label: 'Pengumuman',
                              count: pengumuman.length,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Daftar Kartu Native (0 DataTable!)
                      if (_selectedQueue == 'pendaftaran')
                        ..._buildPendaftaranCards(pendaftaran)
                      else if (_selectedQueue == 'verifikasi')
                        ..._buildVerifikasiCards(verifikasi)
                      else if (_selectedQueue == 'keluhan')
                        ..._buildKeluhanCards(keluhan)
                      else if (_selectedQueue == 'pengumuman')
                        ..._buildPengumumanSection(pengumuman)
                      else
                        ..._buildPenyewaAktifCards(aktif, user),
                    ],
                  ),
          ),
        );
      },
    );
  }

  String _rangeLabel(String range) => switch (range) {
        '1-bulan' => '1 Bulan',
        '6-bulan' => '6 Bulan',
        '1-tahun' => '1 Tahun',
        _ => '3 Bulan',
      };

  Widget _kpiCard({
    required String label,
    required String value,
    required IconData icon,
    required Color accent,
    required Color bg,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(icon, size: 16, color: accent),
                ),
              ],
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: label == 'PENDAPATAN' ? accent : AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRevenueCard(List<GrafikBulananItem> grafik, String range) {
    final maxVal = grafik.fold<int>(1, (m, g) => g.total > m ? g.total : m);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Tren Pendapatan',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => widget.onSwitchTab(3),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    child: Text(
                      'Laporan →',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.adminPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (grafik.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 18),
                child: Center(
                  child: Text(
                    'Belum ada transaksi pendapatan pada periode ini.',
                    style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
                  ),
                ),
              )
            else
              SizedBox(
                height: 120,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: grafik.map((g) {
                    final ratio = (g.total / maxVal).clamp(0.08, 1.0);
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              g.total > 0
                                  ? '${(g.total / 1000).round()}k'
                                  : '0',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 4),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 350),
                              height: 76 * ratio,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                gradient: const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    AppColors.adminPrimary,
                                    AppColors.adminAccent,
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              g.bulan,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _queueTab({
    required String id,
    required String label,
    required int count,
    bool highlight = false,
  }) {
    final active = _selectedQueue == id;
    return ChoiceChip(
      selected: active,
      showCheckmark: false,
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
            decoration: BoxDecoration(
              color: active
                  ? AppColors.adminPrimary
                  : (highlight ? AppColors.warningBg : AppColors.background),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: active
                    ? Colors.white
                    : (highlight ? AppColors.warning : AppColors.textMuted),
              ),
            ),
          ),
        ],
      ),
      onSelected: (_) => setState(() => _selectedQueue = id),
    );
  }

  List<Widget> _buildPendaftaranCards(List<Map<String, dynamic>> list) {
    if (list.isEmpty) {
      return [
        _emptyCard(
          Icons.person_add_alt_1_outlined,
          'Tidak Ada Pendaftaran Baru',
          'Semua pengajuan sewa kamar sudah diproses.',
        ),
      ];
    }
    return list.map((pb) {
      final nama = (pb['nama'] ?? '-').toString();
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: AppColors.adminPrimaryLight,
                      child: Text(
                        AppFormat.initials(nama),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.adminPrimary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            nama,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14.5,
                            ),
                          ),
                          Text(
                            'Kamar ${pb['nomor_kamar'] ?? '-'} • ${pb['durasi_sewa'] ?? 1} Bln • ${pb['no_referensi'] ?? '-'}',
                            style: const TextStyle(
                              fontSize: 11.8,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    StatusBadge.warning('Pending'),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          final ok = WhatsAppHelper.openChat(
                            phone: (pb['telepon'] ?? '').toString(),
                            message:
                                'Halo Kak $nama, kami dari pengelola Hanna Kost Pontianak terkait pendaftaran Kamar ${pb['nomor_kamar'] ?? '-'} (${pb['no_referensi'] ?? '-'}).',
                          );
                          if (!ok) {
                            _snack('Nomor WhatsApp tidak valid.', isError: true);
                          }
                        },
                        icon: const Icon(Icons.chat_outlined, size: 16),
                        label: const Text('WhatsApp'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.success,
                        ),
                        onPressed: () => _setujuiPendaftaran(pb),
                        icon: const Icon(Icons.check_rounded, size: 17),
                        label: const Text('Setujui'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }).toList();
  }

  List<Widget> _buildVerifikasiCards(List<Map<String, dynamic>> list) {
    if (list.isEmpty) {
      return [
        _emptyCard(
          Icons.verified_outlined,
          'Tidak Ada Pembayaran Menunggu',
          'Semua bukti transfer penyewa sudah diverifikasi.',
        ),
      ];
    }
    return list.map((pay) {
      final nama = (pay['nama'] ?? '-').toString();
      final nominal = AppFormat.toInt(pay['jumlah_bayar']);
      final statusBayar =
          (pay['status_bayar'] ?? '').toString().toLowerCase().trim();
      final jenis = statusBayar == 'pending perpanjangan'
          ? 'Perpanjangan'
          : 'Bayar Awal';
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            nama,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14.5,
                            ),
                          ),
                          Text(
                            'Kamar ${pay['nomor_kamar'] ?? '-'} • ${pay['tgl_bayar'] != null ? AppFormat.tanggalPendek(AppFormat.toDate(pay['tgl_bayar'])) : '-'}',
                            style: const TextStyle(
                              fontSize: 11.8,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    StatusBadge.warning(jenis),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppFormat.rupiah(nominal),
                      style: const TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.success,
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _lihatBuktiPembayaran(pay),
                      icon: const Icon(Icons.receipt_long_rounded, size: 15),
                      label: const Text('Lihat Bukti'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.success,
                        ),
                        onPressed: () => _verifikasiPembayaran(pay),
                        child: const Text('Setujui'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.danger,
                        ),
                        onPressed: () => _tolakPembayaran(pay),
                        child: const Text('Tolak'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }).toList();
  }

  List<Widget> _buildPenyewaAktifCards(
    List<Map<String, dynamic>> list,
    UserAccount user,
  ) {
    if (list.isEmpty) {
      return [
        _emptyCard(
          Icons.groups_outlined,
          'Belum Ada Penyewa Aktif',
          'Penyewa yang sudah diverifikasi akan tampil di sini.',
        ),
      ];
    }
    return list.map((pa) {
      final nama = (pa['nama'] ?? 'Penyewa').toString();
      final mulai = pa['tanggal_mulai'] != null
          ? AppFormat.tanggalPendek(AppFormat.toDate(pa['tanggal_mulai']))
          : '-';
      final akhir = pa['tanggal_berakhir'] != null
          ? AppFormat.tanggalPendek(AppFormat.toDate(pa['tanggal_berakhir']))
          : '-';
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: AppColors.successBg,
                      child: Text(
                        AppFormat.initials(nama),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.success,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$nama • Kamar ${pa['nomor_kamar'] ?? '-'}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            '${AppFormat.rupiah(AppFormat.toInt(pa['harga']))}/bln • $mulai – $akhir',
                            style: const TextStyle(
                              fontSize: 11.8,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    StatusBadge.success('Aktif'),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          final endDt = pa['tanggal_berakhir'] != null
                              ? AppFormat.toDate(pa['tanggal_berakhir'])
                              : DateTime.now();
                          final now = DateTime.now();
                          final today = DateTime(now.year, now.month, now.day);
                          final sisa = DateTime(endDt.year, endDt.month, endDt.day)
                              .difference(today)
                              .inDays;
                          final ok = WhatsAppHelper.kirimPengingatTagihan(
                            telepon: (pa['telepon'] ?? '').toString(),
                            nama: nama,
                            nomorKamar: (pa['nomor_kamar'] ?? '-').toString(),
                            tanggalBerakhir: akhir,
                            nominal: AppFormat.rupiah(AppFormat.toInt(pa['harga'])),
                            sisaHari: sisa,
                          );
                          if (!ok) {
                            _snack('Nomor WhatsApp penyewa tidak valid.',
                                isError: true);
                          }
                        },
                        icon: const Icon(Icons.chat_outlined, size: 15),
                        label: const Text('Tagih WA'),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final msg = await AppRouter.openEditPenyewa(
                            context,
                            user: user,
                            idPendaftaran: AppFormat.toInt(pa['id_pendaftaran']),
                            nama: nama,
                            telepon: (pa['telepon'] ?? '').toString(),
                            email: (pa['email'] ?? '').toString(),
                            nomorKamar: (pa['nomor_kamar'] ?? '-').toString(),
                          );
                          if (mounted) {
                            if (msg != null) _snack(msg);
                            await _refresh();
                          }
                        },
                        icon: const Icon(Icons.edit_outlined, size: 15),
                        label: const Text('Edit'),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.danger,
                          backgroundColor:
                              AppColors.dangerBg.withValues(alpha: 0.5),
                          side: const BorderSide(color: Color(0xFFFECACA)),
                        ),
                        onPressed: () => _akhiriSewa(pa),
                        icon: const Icon(Icons.stop_circle_outlined, size: 15),
                        label: const Text('Akhiri'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }).toList();
  }

  List<Map<String, dynamic>> _getSegeraJatuhTempo(
      List<Map<String, dynamic>> aktif) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final result = <Map<String, dynamic>>[];
    for (final pa in aktif) {
      if (pa['tanggal_berakhir'] == null) continue;
      final end = AppFormat.toDate(pa['tanggal_berakhir']);
      final sisa =
          DateTime(end.year, end.month, end.day).difference(today).inDays;
      if (sisa <= 7) {
        result.add({...pa, '_sisa_hari': sisa});
      }
    }
    result.sort(
      (a, b) => (a['_sisa_hari'] as int).compareTo(b['_sisa_hari'] as int),
    );
    return result;
  }

  Widget _buildJatuhTempoCard(List<Map<String, dynamic>> items) {
    return Card(
      color: AppColors.warningBg.withValues(alpha: 0.55),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFFDE68A)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.notifications_active_rounded,
                  color: AppColors.warning,
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Segera Jatuh Tempo (H-7 / Lewat)',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                StatusBadge.warning('${items.length} Orang'),
              ],
            ),
            const SizedBox(height: 10),
            ...items.map((pa) {
              final nama = (pa['nama'] ?? 'Penyewa').toString();
              final kamar = (pa['nomor_kamar'] ?? '-').toString();
              final sisa = pa['_sisa_hari'] as int;
              final akhir = AppFormat.tanggalPendek(
                AppFormat.toDate(pa['tanggal_berakhir']),
              );
              final labelSisa = sisa < 0
                  ? 'Lewat ${sisa.abs()} hari'
                  : sisa == 0
                      ? 'Hari ini!'
                      : 'Sisa $sisa hari';

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$nama • Kamar $kamar',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                            ),
                          ),
                          Text(
                            '$labelSisa • Berakhir $akhir',
                            style: TextStyle(
                              fontSize: 11.8,
                              fontWeight: FontWeight.w600,
                              color: sisa <= 0
                                  ? AppColors.danger
                                  : AppColors.warning,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.success,
                        minimumSize: const Size(0, 36),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                      ),
                      onPressed: () {
                        final ok = WhatsAppHelper.kirimPengingatTagihan(
                          telepon: (pa['telepon'] ?? '').toString(),
                          nama: nama,
                          nomorKamar: kamar,
                          tanggalBerakhir: akhir,
                          nominal: AppFormat.rupiah(AppFormat.toInt(pa['harga'])),
                          sisaHari: sisa,
                        );
                        if (!ok) {
                          _snack('Nomor WhatsApp penyewa belum diisi.',
                              isError: true);
                        }
                      },
                      icon: const Icon(Icons.chat_rounded, size: 15),
                      label: const Text('Tagih WA', style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  void _openTanggapiKeluhanSheet(KeluhanModel item) {
    String status = item.status;
    final tanggapanCtrl = TextEditingController(text: item.tanggapanAdmin);
    bool saving = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            4,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tindak Lanjuti Keluhan • Kamar ${item.nomorKamar}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                '${item.namaPenyewa}: ${item.judul}',
                style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Menunggu'),
                    selected: status == 'menunggu',
                    onSelected: (_) => setSheet(() => status = 'menunggu'),
                  ),
                  ChoiceChip(
                    label: const Text('Diproses'),
                    selected: status == 'diproses',
                    onSelected: (_) => setSheet(() => status = 'diproses'),
                  ),
                  ChoiceChip(
                    label: const Text('Selesai'),
                    selected: status == 'selesai',
                    onSelected: (_) => setSheet(() => status = 'selesai'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: tanggapanCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Catatan / Tanggapan untuk Penyewa',
                  hintText: 'Contoh: Teknisi AC akan datang besok pukul 10.00',
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: saving
                      ? null
                      : () async {
                          setSheet(() => saving = true);
                          final res = await AppScope.kostOf(context)
                              .updateStatusKeluhan(
                            idKeluhan: item.id,
                            status: status,
                            tanggapanAdmin: tanggapanCtrl.text.trim(),
                          );
                          if (!ctx.mounted) return;
                          Navigator.pop(ctx);
                          _snack(res.message, isError: !res.success);
                        },
                  child: Text(saving ? 'Menyimpan...' : 'Simpan Status'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildKeluhanCards(List<KeluhanModel> list) {
    if (list.isEmpty) {
      return [
        _emptyCard(
          Icons.build_circle_outlined,
          'Belum Ada Laporan Keluhan',
          'Laporan perbaikan fasilitas dari penyewa akan tampil di sini.',
        ),
      ];
    }
    return list.map((k) {
      final badge = k.status == 'selesai'
          ? StatusBadge.success('Selesai')
          : (k.status == 'diproses'
              ? StatusBadge.info('Diproses')
              : StatusBadge.warning('Menunggu'));
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${k.kategori} • ${k.judul}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            '${k.namaPenyewa} (Kamar ${k.nomorKamar})',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    badge,
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  k.deskripsi,
                  style: const TextStyle(
                    fontSize: 12.8,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (k.fotoUrl != null) ...[
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      height: 130,
                      width: double.infinity,
                      child: SmoothNetworkImage(
                        url: k.fotoUrl,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ],
                if (k.tanggapanAdmin.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Tanggapan Anda: ${k.tanggapanAdmin}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.success,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    onPressed: () => _openTanggapiKeluhanSheet(k),
                    icon: const Icon(Icons.edit_note_rounded, size: 17),
                    label: const Text('Update Status'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 38),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }).toList();
  }

  void _openTambahPengumumanSheet() {
    final formKey = GlobalKey<FormState>();
    final judulCtrl = TextEditingController();
    final isiCtrl = TextEditingController();
    String kategori = 'info';
    bool saving = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            4,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Buat Pengumuman Kost Baru',
                  style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Info'),
                      selected: kategori == 'info',
                      onSelected: (_) => setSheet(() => kategori = 'info'),
                    ),
                    ChoiceChip(
                      label: const Text('Penting'),
                      selected: kategori == 'penting',
                      onSelected: (_) => setSheet(() => kategori = 'penting'),
                    ),
                    ChoiceChip(
                      label: const Text('Peraturan'),
                      selected: kategori == 'aturan',
                      onSelected: (_) => setSheet(() => kategori = 'aturan'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: judulCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Judul Pengumuman *',
                    hintText: 'Contoh: Jadwal Pembersihan Toren Air',
                  ),
                  validator: (v) =>
                      (v ?? '').trim().isEmpty ? 'Judul wajib diisi' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: isiCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Isi Pengumuman *',
                  ),
                  validator: (v) =>
                      (v ?? '').trim().isEmpty ? 'Isi wajib diisi' : null,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: saving
                        ? null
                        : () async {
                            if (!formKey.currentState!.validate()) return;
                            setSheet(() => saving = true);
                            final res = await AppScope.kostOf(context)
                                .tambahPengumuman(
                              judul: judulCtrl.text.trim(),
                              isi: isiCtrl.text.trim(),
                              kategori: kategori,
                            );
                            if (!ctx.mounted) return;
                            Navigator.pop(ctx);
                            _snack(res.message, isError: !res.success);
                          },
                    icon: const Icon(Icons.campaign_rounded, size: 18),
                    label: Text(
                      saving ? 'Mempublikasikan...' : 'Publikasikan Pengumuman',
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

  List<Widget> _buildPengumumanSection(List<PengumumanModel> list) {
    return [
      Align(
        alignment: Alignment.centerRight,
        child: FilledButton.icon(
          onPressed: _openTambahPengumumanSheet,
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text('Buat Pengumuman'),
          style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
        ),
      ),
      const SizedBox(height: 10),
      if (list.isEmpty)
        _emptyCard(
          Icons.campaign_outlined,
          'Belum Ada Pengumuman',
          'Buat pengumuman atau peraturan kost agar langsung tampil di Beranda Penyewa.',
        )
      else
        ...list.map((p) {
          final badge = switch (p.kategori) {
            'penting' => StatusBadge.danger('Penting'),
            'aturan' => StatusBadge.warning('Peraturan'),
            _ => StatusBadge.info('Info'),
          };
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            p.judul,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        badge,
                        IconButton(
                          tooltip: 'Hapus pengumuman',
                          onPressed: () async {
                            final res = await AppScope.kostOf(context)
                                .hapusPengumuman(p.id);
                            _snack(res.message, isError: !res.success);
                          },
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 19,
                            color: AppColors.danger,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      p.isi,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
    ];
  }

  Widget _emptyCard(IconData icon, String title, String subtitle) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.adminPrimaryLight,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: AppColors.adminPrimary, size: 24),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kvRow(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
          Text(v, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
        ],
      ),
    );
  }
}
