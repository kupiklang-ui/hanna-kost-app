import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../state/app_scope.dart';

/// Halaman Laporan Pendapatan & Hunian Admin 100% Native Material 3 (0 DataTable)
class AdminLaporanPage extends StatefulWidget {
  const AdminLaporanPage({super.key});

  @override
  State<AdminLaporanPage> createState() => _AdminLaporanPageState();
}

class _AdminLaporanPageState extends State<AdminLaporanPage> {
  String _periode = 'bulanan'; // 'bulanan' | 'harian'
  DateTime _selectedDate = DateTime.now();
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  bool _loadedOnce = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loadedOnce) {
      _loadedOnce = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadLaporan();
      });
    }
  }

  Future<void> _loadLaporan() {
    return AppScope.kostOf(context).loadAdminLaporan(
      periode: _periode,
      tanggal: AppFormat.sqlDate(_selectedDate),
      bulan: AppFormat.sqlMonth(_selectedMonth),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2023),
      lastDate: DateTime(2030),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
      await _loadLaporan();
    }
  }

  void _openMonthSheet() {
    final now = DateTime.now();
    final months = List.generate(12, (i) => DateTime(now.year, now.month - i, 1));
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => ListView.builder(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemCount: months.length,
        itemBuilder: (ctx, i) {
          final m = months[i];
          final active =
              m.year == _selectedMonth.year && m.month == _selectedMonth.month;
          return ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            title: Text(
              AppFormat.bulanTahun(m),
              style: TextStyle(
                fontWeight: active ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
            trailing: active
                ? const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.adminPrimary,
                  )
                : null,
            onTap: () {
              Navigator.pop(ctx);
              setState(() => _selectedMonth = m);
              _loadLaporan();
            },
          );
        },
      ),
    );
  }

  void _copySummary(Map<String, dynamic> d) {
    final totalPendapatan = AppFormat.toInt(d['total_pendapatan']);
    final penyewaAktif = AppFormat.toInt(d['penyewa_aktif']);
    final penyewaBerakhir = AppFormat.toInt(d['penyewa_berakhir']);
    final kamarTerisi = AppFormat.toInt(d['kamar_terisi']);
    final kamarKosong = AppFormat.toInt(d['kamar_kosong']);
    final periodeLabel = _periode == 'harian'
        ? 'Harian • ${AppFormat.tanggalLengkap(_selectedDate)}'
        : 'Bulanan • ${AppFormat.bulanTahun(_selectedMonth)}';

    final textReport = 'LAPORAN PENDAPATAN HANNA KOST PONTIANAK\n'
        'Periode: $periodeLabel\n'
        '- Pendapatan: ${AppFormat.rupiah(totalPendapatan)}\n'
        '- Penyewa Aktif: $penyewaAktif\n'
        '- Penyewa Berakhir: $penyewaBerakhir\n'
        '- Kamar Terisi: $kamarTerisi/${kamarTerisi + kamarKosong}';

    Clipboard.setData(ClipboardData(text: textReport));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: AppColors.success,
        content: Text('Ringkasan laporan berhasil disalin ke clipboard!'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kost = AppScope.kostOf(context);

    return ListenableBuilder(
      listenable: kost,
      builder: (context, _) {
        final d = kost.adminLaporan ?? {};
        final totalPendapatan = AppFormat.toInt(d['total_pendapatan']);
        final penyewaAktif = AppFormat.toInt(d['penyewa_aktif']);
        final penyewaBerakhir = AppFormat.toInt(d['penyewa_berakhir']);
        final kamarTerisi = AppFormat.toInt(d['kamar_terisi']);
        final kamarKosong = AppFormat.toInt(d['kamar_kosong']);
        final selesaiSewa = ((d['selesai_sewa'] as List?) ?? [])
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Laporan Kost'),
            actions: [
              IconButton(
                tooltip: 'Salin ringkasan laporan',
                onPressed: () => _copySummary(d),
                icon: const Icon(Icons.copy_rounded, size: 20),
              ),
              IconButton(
                tooltip: 'Muat ulang',
                onPressed: _loadLaporan,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: _loadLaporan,
            color: AppColors.adminPrimary,
            child: kost.loadingAdminLaporan && kost.adminLaporan == null
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                    children: [
                      // Filter Periode Native
                      Row(
                        children: [
                          ChoiceChip(
                            label: const Text('Bulanan'),
                            selected: _periode == 'bulanan',
                            onSelected: (_) {
                              setState(() => _periode = 'bulanan');
                              _loadLaporan();
                            },
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: const Text('Harian'),
                            selected: _periode == 'harian',
                            onSelected: (_) {
                              setState(() => _periode = 'harian');
                              _loadLaporan();
                            },
                          ),
                          const Spacer(),
                          OutlinedButton.icon(
                            onPressed: _periode == 'harian'
                                ? _pickDate
                                : _openMonthSheet,
                            icon: const Icon(Icons.calendar_today_outlined,
                                size: 15),
                            label: Text(
                              _periode == 'harian'
                                  ? AppFormat.tanggalPendek(_selectedDate)
                                  : AppFormat.bulanTahun(_selectedMonth),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      if (kost.adminLaporanError != null) ...[
                        Card(
                          color: AppColors.dangerBg,
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(
                              kost.adminLaporanError!,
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

                      // Hero Card Total Pendapatan
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.adminPrimary,
                              AppColors.adminAccent,
                            ],
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _periode == 'harian'
                                  ? 'TOTAL PENDAPATAN • ${AppFormat.tanggalLengkap(_selectedDate)}'
                                  : 'TOTAL PENDAPATAN • ${AppFormat.bulanTahun(_selectedMonth).toUpperCase()}',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.85),
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              AppFormat.rupiah(totalPendapatan),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 10),
                            FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.18),
                                foregroundColor: Colors.white,
                                minimumSize: const Size(0, 38),
                              ),
                              onPressed: () => _copySummary(d),
                              icon: const Icon(Icons.copy_rounded, size: 15),
                              label: const Text('Salin Ringkasan Laporan'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Grid 2 / 4 kolom KPI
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
                              _kpi('PENYEWA AKTIF', '$penyewaAktif',
                                  AppColors.success),
                              _kpi('SEWA BERAKHIR', '$penyewaBerakhir',
                                  AppColors.warning),
                              _kpi('KAMAR TERISI', '$kamarTerisi',
                                  AppColors.adminPrimary),
                              _kpi('KAMAR KOSONG', '$kamarKosong',
                                  AppColors.secondary),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 18),

                      // Daftar Penyewa Selesai Sewa (Card List, 0 DataTable)
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Masa Sewa Sudah Berakhir',
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          StatusBadge.warning('${selesaiSewa.length} Data'),
                        ],
                      ),
                      const SizedBox(height: 10),

                      if (selesaiSewa.isEmpty)
                        const Card(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: 26,
                              horizontal: 16,
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 38,
                                  color: AppColors.success,
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Tidak ada penyewa yang masa sewanya berakhir pada periode ini.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        ...selesaiSewa.map((row) {
                          final nama = (row['nama'] ?? '-').toString();
                          final tglMasuk = row['tanggal_masuk'] != null
                              ? AppFormat.tanggalPendek(
                                  AppFormat.toDate(row['tanggal_masuk']))
                              : '-';
                          final tglAkhir = row['tanggal_berakhir'] != null
                              ? AppFormat.tanggalPendek(
                                  AppFormat.toDate(row['tanggal_berakhir']))
                              : '-';
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Card(
                              child: ListTile(
                                leading: CircleAvatar(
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
                                title: Text(
                                  '$nama • Kamar ${row['nomor_kamar'] ?? '-'}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                  ),
                                ),
                                subtitle: Text(
                                  '$tglMasuk – $tglAkhir',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                trailing: StatusBadge.warning('Berakhir'),
                              ),
                            ),
                          );
                        }),
                    ],
                  ),
          ),
        );
      },
    );
  }

  Widget _kpi(String label, String value, Color color) {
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
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
