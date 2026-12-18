import 'package:flutter/material.dart';
import '../../core/api.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../router.dart';
import '../../state/app_scope.dart';
import '../../widgets/smooth_motion.dart';

/// Halaman Daftar Kamar Penyewa berbasis ListView.builder + Filter BottomSheet
class TenantKamarListPage extends StatefulWidget {
  const TenantKamarListPage({super.key});

  @override
  State<TenantKamarListPage> createState() => _TenantKamarListPageState();
}

class _TenantKamarListPageState extends State<TenantKamarListPage> {
  String _statusFilter = 'semua'; // 'semua' | 'tersedia' | 'terisi'
  String _sortBy = 'nomor'; // 'nomor' | 'termurah' | 'termahal'
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final user = AppScope.authOf(context).currentUser;
    if (user == null) {
      await AppScope.kostOf(context).loadPublicData();
    } else {
      await AppScope.kostOf(context).loadTenantData(user.username);
    }
  }

  void _openFilterSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Filter & Urutkan Kamar',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Status Ketersediaan',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Semua'),
                    selected: _statusFilter == 'semua',
                    onSelected: (_) {
                      setSheet(() => _statusFilter = 'semua');
                      setState(() {});
                    },
                  ),
                  ChoiceChip(
                    label: const Text('Tersedia'),
                    selected: _statusFilter == 'tersedia',
                    onSelected: (_) {
                      setSheet(() => _statusFilter = 'tersedia');
                      setState(() {});
                    },
                  ),
                  ChoiceChip(
                    label: const Text('Terisi'),
                    selected: _statusFilter == 'terisi',
                    onSelected: (_) {
                      setSheet(() => _statusFilter = 'terisi');
                      setState(() {});
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Urutkan Berdasarkan',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Nomor Kamar'),
                    selected: _sortBy == 'nomor',
                    onSelected: (_) {
                      setSheet(() => _sortBy = 'nomor');
                      setState(() {});
                    },
                  ),
                  ChoiceChip(
                    label: const Text('Harga Termurah'),
                    selected: _sortBy == 'termurah',
                    onSelected: (_) {
                      setSheet(() => _sortBy = 'termurah');
                      setState(() {});
                    },
                  ),
                  ChoiceChip(
                    label: const Text('Harga Termahal'),
                    selected: _sortBy == 'termahal',
                    onSelected: (_) {
                      setSheet(() => _sortBy = 'termahal');
                      setState(() {});
                    },
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Terapkan Filter'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kost = AppScope.kostOf(context);
    final user = AppScope.authOf(context).currentUser;

    return ListenableBuilder(
      listenable: kost,
      builder: (context, _) {
        final query = _searchCtrl.text.trim().toLowerCase();
        final filtered = kost.kamarList.where((k) {
          final isAvailable =
              k.status.toLowerCase() == 'kosong' && k.sisaUnit > 0;
          if (_statusFilter == 'tersedia' && !isAvailable) return false;
          if (_statusFilter == 'terisi' && isAvailable) return false;
          if (query.isNotEmpty) {
            final hay =
                '${k.nomor} ${k.ukuran} ${k.lantai} ${k.fasilitas}'.toLowerCase();
            if (!hay.contains(query)) return false;
          }
          return true;
        }).toList();

        if (_sortBy == 'termurah') {
          filtered.sort((a, b) => a.harga.compareTo(b.harga));
        } else if (_sortBy == 'termahal') {
          filtered.sort((a, b) => b.harga.compareTo(a.harga));
        } else {
          filtered.sort((a, b) => a.nomor.compareTo(b.nomor));
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Daftar Kamar'),
            actions: [
              IconButton(
                tooltip: 'Filter & Urutkan',
                onPressed: _openFilterSheet,
                icon: Badge(
                  isLabelVisible:
                      _statusFilter != 'semua' || _sortBy != 'nomor',
                  child: const Icon(Icons.tune_rounded),
                ),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Cari nomor kamar, lantai, atau fasilitas...',
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.close_rounded, size: 18),
                          )
                        : null,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Row(
                  children: [
                    _quickChip('Semua', 'semua'),
                    const SizedBox(width: 8),
                    _quickChip('Tersedia', 'tersedia'),
                    const SizedBox(width: 8),
                    _quickChip('Terisi', 'terisi'),
                  ],
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _refresh,
                  color: AppColors.primary,
                  child: kost.loadingTenant && kost.kamarList.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : filtered.isEmpty
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.all(24),
                              children: const [
                                SizedBox(height: 60),
                                Icon(
                                  Icons.search_off_rounded,
                                  size: 46,
                                  color: AppColors.textMuted,
                                ),
                                SizedBox(height: 10),
                                Text(
                                  'Kamar tidak ditemukan',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Coba ubah filter atau kata kunci pencarian.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            )
                          : ListView.separated(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding:
                                  const EdgeInsets.fromLTRB(16, 4, 16, 24),
                              itemCount: filtered.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final kamar = filtered[index];
                                final isAvailable =
                                    kamar.status.toLowerCase() == 'kosong' &&
                                        kamar.sisaUnit > 0;
                                return _RoomListCard(
                                  kamar: kamar,
                                  isAvailable: isAvailable,
                                  onTap: () async {
                                    await AppRouter.openDetailKamar(
                                      context,
                                      user: user,
                                      kamar: kamar,
                                      semuaKamar: kost.kamarList,
                                      pendaftaranAktif: kost.latestPendaftaran,
                                    );
                                    if (mounted) await _refresh();
                                  },
                                );
                              },
                            ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _quickChip(String label, String value) {
    final selected = _statusFilter == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _statusFilter = value),
    );
  }
}

class _RoomListCard extends StatelessWidget {
  final KamarModel kamar;
  final bool isAvailable;
  final VoidCallback onTap;

  const _RoomListCard({
    required this.kamar,
    required this.isAvailable,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            SizedBox(
              width: 112,
              height: 116,
              child: SmoothNetworkImage(
                url: kamar.fotoUrl,
                fit: BoxFit.cover,
                placeholder: Container(
                  color: AppColors.primaryLight,
                  child: const Icon(
                    Icons.bed_rounded,
                    size: 34,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Kamar ${kamar.nomor}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        isAvailable
                            ? StatusBadge.success('Tersedia')
                            : StatusBadge.neutral('Terisi'),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${kamar.ukuran} • ${kamar.lantai}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      kamar.fasilitas,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: AppFormat.rupiah(kamar.harga),
                                style: const TextStyle(
                                  fontFamily: 'Plus Jakarta Sans',
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primary,
                                ),
                              ),
                              const TextSpan(
                                text: ' /bln',
                                style: TextStyle(
                                  fontFamily: 'Plus Jakarta Sans',
                                  fontSize: 11,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 20,
                          color: AppColors.textMuted,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
