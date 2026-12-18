import 'package:flutter/material.dart';
import '../core/api.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../router.dart';
import '../state/app_scope.dart';
import '../widgets/google_maps_embed.dart';
import '../widgets/smooth_motion.dart';
import 'pendaftaran_form_page.dart';

/// Halaman Detail Kamar bergaya Native Material 3 (tanpa navbar/footer web)
class DetailKamarPage extends StatefulWidget {
  final UserAccount? currentUser;
  final KamarModel kamar;
  final List<KamarModel>? semuaKamar;
  final PendaftaranModel? pendaftaranAktif;

  const DetailKamarPage({
    super.key,
    this.currentUser,
    required this.kamar,
    this.semuaKamar,
    this.pendaftaranAktif,
  });

  @override
  State<DetailKamarPage> createState() => _DetailKamarPageState();
}

class _DetailKamarPageState extends State<DetailKamarPage> {
  PendaftaranModel? _pendaftaranLive;
  PetaLokasiData _petaLokasi = const PetaLokasiData();

  UserAccount? get _activeUser =>
      AppScope.authOf(context).currentUser ?? widget.currentUser;

  @override
  void initState() {
    super.initState();
    _pendaftaranLive = widget.pendaftaranAktif;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _refreshLive();
    });
  }

  Future<void> _refreshLive() async {
    try {
      final user = _activeUser;
      final peta = await ApiService.getPetaLokasi();
      List<PendaftaranModel> list = [];
      if (user != null && user.role.toLowerCase() != 'admin') {
        list = await ApiService.getPendaftaranPenyewa(user.username);
      }
      if (!mounted) return;
      setState(() {
        _pendaftaranLive = list.isNotEmpty ? list.first : null;
        _petaLokasi = peta;
      });
    } catch (_) {}
  }

  bool get _sudahPesanKamar {
    final p = _pendaftaranLive;
    if (p == null) return false;
    final st = p.statusPendaftaran.toLowerCase().trim();
    return st != 'ditolak' && st != 'selesai';
  }

  Future<void> _pesanKamar() async {
    final user = _activeUser;
    if (user == null) {
      final wantLogin = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          icon: Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: AppColors.primaryLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.lock_outline_rounded,
              color: AppColors.primary,
              size: 26,
            ),
          ),
          title: const Text(
            'Masuk untuk Memesan Kamar',
            textAlign: TextAlign.center,
          ),
          content: Text(
            'Anda sedang melihat dalam Mode Tamu.\n\nSilakan masuk terlebih dahulu (bisa 1-klik dengan Google) untuk memesan Kamar ${widget.kamar.nomor}. Setelah masuk, Anda otomatis diarahkan ke formulir pendaftaran.',
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Nanti Saja'),
            ),
            FilledButton.icon(
              onPressed: () => Navigator.pop(ctx, true),
              icon: const Icon(Icons.login_rounded, size: 18),
              label: const Text('Masuk / Daftar'),
            ),
          ],
        ),
      );
      if (wantLogin != true || !mounted) return;

      final loggedIn = await AppRouter.openLoginForResult(
        context,
        infoMessage:
            'Masuk sebagai penyewa untuk melanjutkan pemesanan Kamar ${widget.kamar.nomor}.',
      );
      if (loggedIn != true || !mounted) return;

      final auth = AppScope.authOf(context);
      final newUser = auth.currentUser;
      if (newUser == null || auth.isAdmin) return;

      // Sinkronkan data & cek apakah akun ini sudah punya pesanan aktif
      await Future.wait([
        AppScope.kostOf(context).loadTenantData(newUser.username),
        _refreshLive(),
      ]);
      if (!mounted) return;

      if (_sudahPesanKamar) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: AppColors.info,
            content: Text(
              'Akun Anda sudah memiliki pesanan kamar aktif. Cek di menu Kamar Saya.',
            ),
          ),
        );
        return;
      }

      Navigator.push(
        context,
        smoothRoute(
          PendaftaranFormPage(
            currentUser: newUser,
            kamar: widget.kamar,
          ),
        ),
      ).then((_) => _refreshLive());
      return;
    }

    if (_sudahPesanKamar) return;
    Navigator.push(
      context,
      smoothRoute(
        PendaftaranFormPage(
          currentUser: user,
          kamar: widget.kamar,
        ),
      ),
    ).then((_) => _refreshLive());
  }

  void _bukaKamarSaya() {
    final user = _activeUser;
    if (user != null) {
      AppScope.kostOf(context).loadTenantData(user.username);
    }
    AppRouter.goShell(context, initialTab: 2);
  }

  void _openPriceDetailSheet(KamarModel kamar) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Rincian Sewa • Kamar ${kamar.nomor}',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 14),
            _sheetRow('Harga per Bulan', AppFormat.rupiah(kamar.harga)),
            _sheetRow('Paket 3 Bulan', AppFormat.rupiah(kamar.harga * 3)),
            _sheetRow('Paket 6 Bulan', AppFormat.rupiah(kamar.harga * 6)),
            _sheetRow('Ukuran / Tipe', kamar.ukuran),
            _sheetRow('Kapasitas', 'Maksimal 1 Orang / Kamar'),
            const Divider(height: 22),
            const Text(
              'Ketentuan Singkat',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              '• Sudah termasuk WiFi 24 jam & keamanan CCTV.\n'
              '• Pembayaran diverifikasi langsung oleh pengelola.\n'
              '• 1 akun hanya dapat memiliki 1 pesanan kamar aktif.',
              style: TextStyle(
                fontSize: 12.5,
                height: 1.55,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sheetRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kamar = widget.kamar;
    final isTersedia =
        kamar.status.toLowerCase() == 'kosong' && kamar.sisaUnit > 0;
    final bisaPesan = isTersedia && !_sudahPesanKamar;

    final fasilitasList = kamar.fasilitas
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final sumberKamar = widget.semuaKamar ?? [];
    final kamarLainnya =
        sumberKamar.where((item) => item.id != kamar.id).take(6).toList();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Kamar ${kamar.nomor}',
              style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800),
            ),
            Text(
              '${kamar.ukuran} • ${kamar.lantai}',
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: isTersedia
                  ? StatusBadge.success('Tersedia')
                  : StatusBadge.danger('Terisi'),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildStickyActionBar(
        kamar: kamar,
        isTersedia: isTersedia,
        bisaPesan: bisaPesan,
      ),
      body: RefreshIndicator(
        onRefresh: _refreshLive,
        color: AppColors.primary,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
                // 1. Foto Utama Kamar
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: SizedBox(
                    height: 220,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        SmoothNetworkImage(
                          url: kamar.fotoUrl,
                          fit: BoxFit.cover,
                          placeholder: Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  AppColors.primaryLight,
                                  AppColors.secondaryLight,
                                ],
                              ),
                            ),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.king_bed_rounded,
                                  size: 52,
                                  color: AppColors.primary,
                                ),
                                SizedBox(height: 6),
                                Text(
                                  'Hanna Kost Pontianak',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 12,
                          bottom: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.65),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${AppFormat.rupiah(kamar.harga)} / bulan',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // 2. Banner Kunci Pemesanan Jika User Sudah Punya Pesanan Aktif/Pending
                if (_sudahPesanKamar && _pendaftaranLive != null) ...[
                  Card(
                    color: AppColors.infoBg,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: Color(0xFFBFDBFE)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.lock_clock_rounded,
                            color: AppColors.info,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Anda Sudah Memesan Kamar',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13.5,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Kamar ${_pendaftaranLive!.kamar.nomor} (${_pendaftaranLive!.statusPendaftaran}). 1 akun hanya bisa memiliki 1 pesanan aktif.',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: _bukaKamarSaya,
                            child: const Text('Lihat'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                // 3. Spesifikasi Ringkas (1 baris 3 kartu sejajar)
                Row(
                  children: [
                    Expanded(
                      child: _specTile(
                        Icons.straighten_rounded,
                        'Ukuran',
                        kamar.ukuran,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _specTile(
                        Icons.door_front_door_outlined,
                        'Tersedia',
                        isTersedia ? '${kamar.sisaUnit} Unit' : 'Penuh',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _specTile(
                        Icons.person_outline_rounded,
                        'Kapasitas',
                        '1 Orang',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 4. Fasilitas Kamar
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Fasilitas Kamar',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: fasilitasList.map((f) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceAlt,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    size: 15,
                                    color: AppColors.secondary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    f,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // 5. Lokasi Kost (Google Maps Interaktif)
                const Text(
                  'Lokasi Kost',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                GoogleMapsEmbedCard(
                  linkMaps: _petaLokasi.linkMaps,
                  embedUrl: _petaLokasi.embedUrl,
                  alamat: _petaLokasi.alamat,
                  mapHeight: 195,
                  title: 'Hanna Kost Pontianak',
                  darkFooterBar: true,
                ),

                // 6. Kamar Lainnya (Horizontal Slider)
                if (kamarLainnya.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  const Text(
                    'Kamar Lainnya',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 168,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: kamarLainnya.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (context, idx) {
                        final other = kamarLainnya[idx];
                        final avail = other.status.toLowerCase() == 'kosong' &&
                            other.sisaUnit > 0;
                        return SizedBox(
                          width: 170,
                          child: Card(
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () {
                                Navigator.pushReplacement(
                                  context,
                                  smoothRoute(
                                    DetailKamarPage(
                                      currentUser: _activeUser,
                                      kamar: other,
                                      semuaKamar: sumberKamar,
                                      pendaftaranAktif: _pendaftaranLive,
                                    ),
                                  ),
                                );
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    height: 86,
                                    width: double.infinity,
                                    child: SmoothNetworkImage(
                                      url: other.fotoUrl,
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
                                  Padding(
                                    padding: const EdgeInsets.all(10),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                'Kamar ${other.nomor}',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 13.5,
                                                ),
                                              ),
                                            ),
                                            Icon(
                                              Icons.circle,
                                              size: 8,
                                              color: avail
                                                  ? AppColors.success
                                                  : AppColors.textMuted,
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${AppFormat.rupiah(other.harga)}/bln',
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _specTile(IconData icon, String label, String value) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        child: Column(
          children: [
            Icon(icon, size: 20, color: AppColors.primary),
            const SizedBox(height: 5),
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStickyActionBar({
    required KamarModel kamar,
    required bool isTersedia,
    required bool bisaPesan,
  }) {
    return Container(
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
                  InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => _openPriceDetailSheet(kamar),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                AppFormat.rupiah(kamar.harga),
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primary,
                                ),
                              ),
                              const Icon(
                                Icons.keyboard_arrow_up_rounded,
                                size: 18,
                                color: AppColors.textMuted,
                              ),
                            ],
                          ),
                          const Text(
                            'per bulan • Lihat rincian',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (_sudahPesanKamar)
                    FilledButton.icon(
                      onPressed: _bukaKamarSaya,
                      icon: const Icon(Icons.key_rounded, size: 18),
                      label: const Text('Kamar Saya'),
                    )
                  else
                    FilledButton.icon(
                      onPressed: bisaPesan ? _pesanKamar : null,
                      icon: Icon(
                        isTersedia
                            ? Icons.check_circle_outline_rounded
                            : Icons.block_rounded,
                        size: 18,
                      ),
                      label: Text(
                        isTersedia ? 'Pesan Kamar' : 'Sudah Terisi',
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
}
