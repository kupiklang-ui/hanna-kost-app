import 'package:flutter/material.dart';
import '../../core/api.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../router.dart';
import '../../state/app_scope.dart';
import '../../utils/whatsapp_helper.dart';

/// Halaman Kelola Penyewa Pemilik/Admin 100% Native Material 3 (0 DataTable)
/// Dilengkapi FAB Tambah Penyewa, Filter BottomSheet, Kartu Status, & Hapus Riwayat Ditolak.
class AdminPenyewaPage extends StatefulWidget {
  const AdminPenyewaPage({super.key});

  @override
  State<AdminPenyewaPage> createState() => _AdminPenyewaPageState();
}

class _AdminPenyewaPageState extends State<AdminPenyewaPage> {
  String _filter = 'semua'; // 'semua' | 'menunggu' | 'aktif' | 'riwayat' | 'kosong'
  bool _loadedOnce = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loadedOnce) {
      _loadedOnce = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) AppScope.kostOf(context).loadAdminPenyewa();
      });
    }
  }

  Future<void> _refresh() => AppScope.kostOf(context).loadAdminPenyewa();

  void _snack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppColors.danger : AppColors.success,
      ),
    );
  }

  void _openFilterSheet() {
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
              'Filter Daftar Penyewa',
              style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            for (final opt in const [
              ('semua', 'Tampilkan Semua Bagian', Icons.view_agenda_outlined),
              ('menunggu', 'Pendaftaran Menunggu', Icons.hourglass_top_rounded),
              ('aktif', 'Penyewa Aktif', Icons.groups_rounded),
              ('riwayat', 'Riwayat Penyewa', Icons.history_rounded),
              ('kosong', 'Kamar Kosong', Icons.meeting_room_outlined),
            ])
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                leading: Icon(opt.$3, color: AppColors.adminPrimary),
                title: Text(
                  opt.$2,
                  style: TextStyle(
                    fontWeight: _filter == opt.$1
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
                trailing: _filter == opt.$1
                    ? const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.adminPrimary,
                      )
                    : null,
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() => _filter = opt.$1);
                },
              ),
          ],
        ),
      ),
    );
  }

  void _openTambahPenyewaSheet(List<Map<String, dynamic>> kamarKosong) {
    if (kamarKosong.isEmpty) {
      _snack(
        'Tidak ada kamar kosong yang tersedia di database saat ini.',
        isError: true,
      );
      return;
    }

    final formKey = GlobalKey<FormState>();
    final namaCtrl = TextEditingController();
    final telpCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    int selectedKamarId = AppFormat.toInt(kamarKosong.first['id_kamar']);
    int durasi = 1;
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
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tambah Penyewa Langsung',
                    style: TextStyle(
                      fontSize: 17.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Daftarkan penghuni baru secara langsung ke kamar yang masih kosong.',
                    style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: namaCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nama Lengkap *',
                      prefixIcon: Icon(Icons.person_outline_rounded, size: 19),
                    ),
                    validator: (v) =>
                        (v ?? '').trim().isEmpty ? 'Nama wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: telpCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'No. HP / WhatsApp *',
                      prefixIcon: Icon(Icons.phone_outlined, size: 19),
                    ),
                    validator: (v) =>
                        (v ?? '').trim().isEmpty ? 'No. HP wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email (opsional)',
                      prefixIcon: Icon(Icons.email_outlined, size: 19),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: selectedKamarId,
                    decoration: const InputDecoration(
                      labelText: 'Pilih Kamar Kosong',
                      prefixIcon: Icon(Icons.meeting_room_outlined, size: 19),
                    ),
                    items: kamarKosong.map((k) {
                      final id = AppFormat.toInt(k['id_kamar']);
                      final nomor = (k['nomor_kamar'] ?? '-').toString();
                      final harga = AppFormat.toInt(k['harga']);
                      return DropdownMenuItem(
                        value: id,
                        child: Text('Kamar $nomor (${AppFormat.rupiah(harga)}/bln)'),
                      );
                    }).toList(),
                    onChanged: (v) {
                      if (v != null) setSheet(() => selectedKamarId = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: durasi,
                    decoration: const InputDecoration(
                      labelText: 'Durasi Sewa',
                      prefixIcon: Icon(Icons.schedule_rounded, size: 19),
                    ),
                    items: const [
                      DropdownMenuItem(value: 1, child: Text('1 Bulan')),
                      DropdownMenuItem(value: 3, child: Text('3 Bulan')),
                      DropdownMenuItem(value: 6, child: Text('6 Bulan')),
                      DropdownMenuItem(value: 12, child: Text('12 Bulan')),
                    ],
                    onChanged: (v) {
                      if (v != null) setSheet(() => durasi = v);
                    },
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: saving
                          ? null
                          : () async {
                              if (!formKey.currentState!.validate()) return;
                              setSheet(() => saving = true);
                              final res = await AppScope.kostOf(context)
                                  .tambahPenyewaManual(
                                nama: namaCtrl.text.trim(),
                                telepon: telpCtrl.text.trim(),
                                email: emailCtrl.text.trim(),
                                idKamar: selectedKamarId,
                                durasiSewa: durasi,
                                tanggalMulai: AppFormat.sqlDate(DateTime.now()),
                              );
                              if (!ctx.mounted) return;
                              Navigator.pop(ctx);
                              _snack(res.message, isError: !res.success);
                            },
                      icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                      label: Text(saving ? 'Menyimpan...' : 'Simpan Penyewa'),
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

  Future<void> _confirmAction({
    required String title,
    required String content,
    required String confirmLabel,
    required Color confirmColor,
    required Future<ApiResult<void>> Function() action,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: confirmColor),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final res = await action();
    _snack(res.message, isError: !res.success);
  }

  @override
  Widget build(BuildContext context) {
    final kost = AppScope.kostOf(context);
    final user = AppScope.authOf(context).currentUser!;

    return ListenableBuilder(
      listenable: kost,
      builder: (context, _) {
        final data = kost.adminPenyewa;
        final stats = data?.statistik ??
            {'aktif': 0, 'menunggu': 0, 'selesai': 0, 'semua': 0};
        final pendaftaran = data?.pendaftaranBaru ?? [];
        final aktif = data?.penyewaAktif ?? [];
        final riwayat = data?.riwayat ?? [];
        final kamarKosong = data?.kamarKosong ?? [];

        final hasDitolak = riwayat.any((r) {
          final st = (r['status_pendaftaran'] ?? '').toString().toLowerCase();
          return st == 'ditolak' || st == 'rejected';
        });

        return Scaffold(
          appBar: AppBar(
            title: const Text('Kelola Penyewa'),
            actions: [
              IconButton(
                tooltip: 'Filter tampilan',
                onPressed: _openFilterSheet,
                icon: Badge(
                  isLabelVisible: _filter != 'semua',
                  child: const Icon(Icons.tune_rounded),
                ),
              ),
              IconButton(
                tooltip: 'Muat ulang',
                onPressed: _refresh,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'fab_tambah_penyewa',
            onPressed: () => _openTambahPenyewaSheet(kamarKosong),
            icon: const Icon(Icons.person_add_alt_1_rounded),
            label: const Text('Tambah Penyewa'),
          ),
          body: RefreshIndicator(
            onRefresh: _refresh,
            color: AppColors.adminPrimary,
            child: kost.loadingAdminPenyewa && data == null
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 92),
                    children: [
                      if (kost.adminPenyewaError != null) ...[
                        Card(
                          color: AppColors.dangerBg,
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(
                              kost.adminPenyewaError!,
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

                      // Grid KPI 2 kolom di HP / 4 kolom di Layar Lebar
                      LayoutBuilder(
                        builder: (context, box) {
                          final cols = box.maxWidth >= 720 ? 4 : 2;
                          return GridView.count(
                            crossAxisCount: cols,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            childAspectRatio: cols == 4 ? 2.0 : 1.75,
                            children: [
                              _miniStat('AKTIF', '${stats['aktif'] ?? 0}',
                                  AppColors.success, AppColors.successBg),
                              _miniStat('MENUNGGU', '${stats['menunggu'] ?? 0}',
                                  AppColors.warning, AppColors.warningBg),
                              _miniStat('RIWAYAT', '${riwayat.length}',
                                  AppColors.info, AppColors.infoBg),
                              _miniStat('KAMAR KOSONG', '${kamarKosong.length}',
                                  AppColors.adminPrimary, AppColors.adminPrimaryLight),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 14),

                      // Filter Chips Cepat
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _chip('Semua', 'semua'),
                            _chip('Menunggu (${pendaftaran.length})', 'menunggu'),
                            _chip('Aktif (${aktif.length})', 'aktif'),
                            _chip('Riwayat (${riwayat.length})', 'riwayat'),
                            _chip('Kosong (${kamarKosong.length})', 'kosong'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // 1. Pendaftaran Baru
                      if (_filter == 'semua' || _filter == 'menunggu') ...[
                        _sectionHeader(
                          title: 'Pendaftaran Baru',
                          badge: StatusBadge.warning('${pendaftaran.length} Baru'),
                        ),
                        if (pendaftaran.isEmpty)
                          _emptySection('Tidak ada pendaftaran baru yang menunggu.')
                        else
                          ...pendaftaran.map((row) => _buildPendaftaranCard(row)),
                        const SizedBox(height: 16),
                      ],

                      // 2. Penyewa Aktif
                      if (_filter == 'semua' || _filter == 'aktif') ...[
                        _sectionHeader(
                          title: 'Penyewa Aktif',
                          badge: StatusBadge.success('${aktif.length} Aktif'),
                        ),
                        if (aktif.isEmpty)
                          _emptySection('Belum ada penyewa aktif saat ini.')
                        else
                          ...aktif.map((row) => _buildAktifCard(row, user)),
                        const SizedBox(height: 16),
                      ],

                      // 3. Riwayat Penyewa (+ Hapus & Bersihkan Ditolak)
                      if (_filter == 'semua' || _filter == 'riwayat') ...[
                        _sectionHeader(
                          title: 'Riwayat Penyewa',
                          badge: StatusBadge.info('${riwayat.length} Data'),
                          trailing: hasDitolak
                              ? TextButton.icon(
                                  onPressed: () => _confirmAction(
                                    title: 'Bersihkan Riwayat Ditolak?',
                                    content:
                                        'Semua riwayat pendaftaran yang berstatus Ditolak akan dihapus permanen.',
                                    confirmLabel: 'Bersihkan',
                                    confirmColor: AppColors.danger,
                                    action: () => AppScope.kostOf(context)
                                        .bersihkanRiwayatDitolak(),
                                  ),
                                  icon: const Icon(
                                    Icons.delete_sweep_outlined,
                                    size: 16,
                                    color: AppColors.danger,
                                  ),
                                  label: const Text(
                                    'Bersihkan Ditolak',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.danger,
                                    ),
                                  ),
                                )
                              : null,
                        ),
                        if (riwayat.isEmpty)
                          _emptySection('Belum ada riwayat penyewa.')
                        else
                          ...riwayat.map((row) => _buildRiwayatCard(row)),
                        const SizedBox(height: 16),
                      ],

                      // 4. Kamar Kosong
                      if (_filter == 'semua' || _filter == 'kosong') ...[
                        _sectionHeader(
                          title: 'Kamar Kosong Tersedia',
                          badge: StatusBadge.neutral('${kamarKosong.length} Unit'),
                        ),
                        if (kamarKosong.isEmpty)
                          _emptySection('Semua kamar sedang terisi penuh.')
                        else
                          ...kamarKosong.map((row) => _buildKamarKosongCard(row)),
                      ],
                    ],
                  ),
          ),
        );
      },
    );
  }

  Widget _miniStat(String label, String value, Color fg, Color bg) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: fg,
                  ),
                ),
                const Spacer(),
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, String val) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: _filter == val,
        onSelected: (_) => setState(() => _filter = val),
      ),
    );
  }

  Widget _sectionHeader({
    required String title,
    required Widget badge,
    Widget? trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(width: 8),
          badge,
          const Spacer(),
          ?trailing,
        ],
      ),
    );
  }

  Widget _emptySection(String text) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted),
          ),
        ),
      ),
    );
  }

  Widget _buildPendaftaranCard(Map<String, dynamic> row) {
    final id = AppFormat.toInt(row['id_pendaftaran']);
    final nama = (row['nama'] ?? '-').toString();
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
                    radius: 19,
                    backgroundColor: AppColors.warningBg,
                    child: Text(
                      AppFormat.initials(nama),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                        color: AppColors.warning,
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
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          'Kamar ${row['nomor_kamar'] ?? '-'} • ${row['durasi_sewa'] ?? 1} Bln • ${row['telepon'] ?? '-'}',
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
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        final ok = WhatsAppHelper.openChat(
                          phone: (row['telepon'] ?? '').toString(),
                          message:
                              'Halo Kak $nama, kami dari pengelola Hanna Kost Pontianak terkait pendaftaran Kamar ${row['nomor_kamar'] ?? '-'}.',
                        );
                        if (!ok) {
                          _snack('Nomor WhatsApp tidak valid.', isError: true);
                        }
                      },
                      child: const Text('WA'),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.success,
                      ),
                      onPressed: () => _confirmAction(
                        title: 'Setujui Pendaftaran?',
                        content: 'Setujui pendaftaran atas nama $nama?',
                        confirmLabel: 'Setujui',
                        confirmColor: AppColors.success,
                        action: () =>
                            AppScope.kostOf(context).setujuiPendaftaran(id),
                      ),
                      child: const Text('Setujui'),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.danger,
                      ),
                      onPressed: () => _confirmAction(
                        title: 'Tolak Pendaftaran?',
                        content: 'Yakin ingin menolak pendaftaran $nama?',
                        confirmLabel: 'Tolak',
                        confirmColor: AppColors.danger,
                        action: () =>
                            AppScope.kostOf(context).tolakPendaftaran(id),
                      ),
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
  }

  Widget _buildAktifCard(Map<String, dynamic> row, UserAccount user) {
    final id = AppFormat.toInt(row['id_pendaftaran']);
    final nama = (row['nama'] ?? '-').toString();
    final akhir = row['tanggal_berakhir'] != null
        ? AppFormat.tanggalPendek(AppFormat.toDate(row['tanggal_berakhir']))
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
                    radius: 19,
                    backgroundColor: AppColors.successBg,
                    child: Text(
                      AppFormat.initials(nama),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                        color: AppColors.success,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$nama • Kamar ${row['nomor_kamar'] ?? '-'}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          'Telp: ${row['telepon'] ?? '-'} • s/d $akhir',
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
                        final endDt = row['tanggal_berakhir'] != null
                            ? AppFormat.toDate(row['tanggal_berakhir'])
                            : DateTime.now();
                        final now = DateTime.now();
                        final today = DateTime(now.year, now.month, now.day);
                        final sisa = DateTime(endDt.year, endDt.month, endDt.day)
                            .difference(today)
                            .inDays;
                        final ok = WhatsAppHelper.kirimPengingatTagihan(
                          telepon: (row['telepon'] ?? '').toString(),
                          nama: nama,
                          nomorKamar: (row['nomor_kamar'] ?? '-').toString(),
                          tanggalBerakhir: akhir,
                          nominal:
                              AppFormat.rupiah(AppFormat.toInt(row['harga'])),
                          sisaHari: sisa,
                        );
                        if (!ok) {
                          _snack('Nomor WhatsApp tidak valid.', isError: true);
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
                          idPendaftaran: id,
                          nama: nama,
                          telepon: (row['telepon'] ?? '').toString(),
                          email: (row['email'] ?? '').toString(),
                          nomorKamar: (row['nomor_kamar'] ?? '-').toString(),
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
                            AppColors.dangerBg.withValues(alpha: 0.45),
                        side: const BorderSide(color: Color(0xFFFECACA)),
                      ),
                      onPressed: () => _confirmAction(
                        title: 'Akhiri Kontrak Sewa?',
                        content:
                            'Selesaikan sewa $nama di Kamar ${row['nomor_kamar'] ?? '-'}?',
                        confirmLabel: 'Akhiri',
                        confirmColor: AppColors.danger,
                        action: () => AppScope.kostOf(context).akhiriSewa(id),
                      ),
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
  }

  Widget _buildRiwayatCard(Map<String, dynamic> row) {
    final id = AppFormat.toInt(row['id_pendaftaran'] ?? row['id_penyewaan']);
    final nama = (row['nama'] ?? '-').toString();
    final st = (row['status_pendaftaran'] ?? 'selesai').toString().toLowerCase();
    final isDitolak = st == 'ditolak' || st == 'rejected';
    final periode = row['tanggal_mulai'] != null
        ? AppFormat.tanggalPendek(AppFormat.toDate(row['tanggal_mulai']))
        : '-';
    final total = AppFormat.toInt(row['total_bayar']);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            nama,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        isDitolak
                            ? StatusBadge.danger('Ditolak')
                            : StatusBadge.info('Selesai'),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Kamar ${row['nomor_kamar'] ?? '-'} • $periode • ${AppFormat.rupiah(total)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (isDitolak && id > 0) ...[
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Hapus riwayat ditolak',
                  onPressed: () => _confirmAction(
                    title: 'Hapus Riwayat Ditolak?',
                    content:
                        'Yakin ingin menghapus riwayat pendaftaran atas nama $nama?',
                    confirmLabel: 'Hapus',
                    confirmColor: AppColors.danger,
                    action: () =>
                        AppScope.kostOf(context).hapusRiwayatPenyewa(id),
                  ),
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.danger,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKamarKosongCard(Map<String, dynamic> row) {
    final harga = AppFormat.toInt(row['harga']);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: ListTile(
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.adminPrimaryLight,
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.meeting_room_outlined,
              color: AppColors.adminPrimary,
            ),
          ),
          title: Text(
            'Kamar ${row['nomor_kamar'] ?? '-'}',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
          ),
          subtitle: Text(
            '${row['tipe'] ?? row['ukuran'] ?? '-'} • Sisa ${row['sisa_unit'] ?? 1} unit',
            style: const TextStyle(fontSize: 12),
          ),
          trailing: Text(
            '${AppFormat.rupiah(harga)}/bln',
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 13,
              color: AppColors.adminPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
