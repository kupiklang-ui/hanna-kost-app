import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/api.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../router.dart';
import '../../state/app_scope.dart';
import '../../widgets/google_maps_embed.dart';
import '../../widgets/hanna_logo.dart';
import '../../widgets/server_config_dialog.dart';
import '../../widgets/smooth_motion.dart';

/// Halaman Beranda Penyewa bergaya native mobile Material 3
class TenantBerandaPage extends StatefulWidget {
  final ValueChanged<int> onSwitchTab;

  const TenantBerandaPage({
    super.key,
    required this.onSwitchTab,
  });

  @override
  State<TenantBerandaPage> createState() => _TenantBerandaPageState();
}

class _TenantBerandaPageState extends State<TenantBerandaPage> {
  final PageController _bannerCtrl = PageController();
  Timer? _bannerTimer;
  int _bannerIndex = 0;

  @override
  void initState() {
    super.initState();
    _bannerTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted) return;
      final banners = AppScope.kostOf(context).banners;
      if (banners.length > 1 && _bannerCtrl.hasClients) {
        final next = (_bannerIndex + 1) % banners.length;
        _bannerCtrl.animateToPage(
          next,
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerCtrl.dispose();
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

  void _showFacilityDetail(IconData icon, String title, String desc) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: AppColors.primary, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              desc,
              style: const TextStyle(
                fontSize: 14,
                height: 1.55,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = AppScope.authOf(context);
    final kost = AppScope.kostOf(context);
    final user = auth.currentUser;

    return ListenableBuilder(
      listenable: kost,
      builder: (context, _) {
        final kamarList = kost.kamarList;
        final banners = kost.banners;
        final peta = kost.petaLokasi;
        final activeBooking = kost.latestPendaftaran;
        final hasLock = kost.hasActiveOrPendingBooking;
        final availableRooms = kamarList
            .where((k) => k.status.toLowerCase() == 'kosong' && k.sisaUnit > 0)
            .toList();

        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                const HannaKostLogo(size: 34),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        user != null ? 'Halo, ${user.nama}' : 'Hanna Kost',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        user != null
                            ? 'Hanna Kost • Pontianak Selatan'
                            : 'Mode Tamu • Lihat kamar & lokasi',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              if (user == null)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: FilledButton.icon(
                    onPressed: () => AppRouter.goLogin(context),
                    icon: const Icon(Icons.login_rounded, size: 15),
                    label: const Text(
                      'Masuk',
                      style: TextStyle(fontSize: 12.5),
                    ),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                    ),
                  ),
                ),
              IconButton(
                tooltip: 'Muat ulang',
                onPressed: _refresh,
                icon: const Icon(Icons.refresh_rounded),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: _refresh,
            color: AppColors.primary,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
                // 1. Hero Banner / Galeri Kost
                _buildHeroBanner(banners, availableRooms.length, kamarList.length),
                const SizedBox(height: 14),

                // 2. Banner Status Pemesanan Aktif / Pending (jika ada)
                if (hasLock && activeBooking != null) ...[
                  _buildActiveBookingBanner(activeBooking),
                  const SizedBox(height: 14),
                ],

                // 3. Error notice jika gagal memuat API
                if (kost.tenantError != null) ...[
                  Card(
                    color: AppColors.dangerBg,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: Color(0xFFFECACA)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.wifi_off_rounded,
                                color: AppColors.danger,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  kost.tenantError!,
                                  style: const TextStyle(
                                    color: AppColors.danger,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              FilledButton.icon(
                                onPressed: _refresh,
                                icon: const Icon(Icons.refresh_rounded, size: 15),
                                label: const Text(
                                  'Coba Lagi',
                                  style: TextStyle(fontSize: 12),
                                ),
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.danger,
                                  minimumSize: const Size(0, 34),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                ),
                              ),
                              OutlinedButton.icon(
                                onPressed: () => showServerConfigDialog(context),
                                icon: const Icon(Icons.dns_rounded, size: 15),
                                label: const Text(
                                  'Ubah Alamat Server',
                                  style: TextStyle(fontSize: 12),
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.danger,
                                  side: const BorderSide(color: Color(0xFFFCA5A5)),
                                  backgroundColor: Colors.white,
                                  minimumSize: const Size(0, 34),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                // 4. Chip Fasilitas Unggulan (1 baris horizontal)
                const Text(
                  'Fasilitas Kost',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _facilityPill(
                        Icons.wifi_rounded,
                        'WiFi Cepat',
                        'Koneksi WiFi stabil 24 jam di seluruh lantai kamar.',
                      ),
                      _facilityPill(
                        Icons.ac_unit_rounded,
                        'AC Dingin',
                        'Setiap kamar dilengkapi AC terawat agar ruangan selalu sejuk.',
                      ),
                      _facilityPill(
                        Icons.bathtub_outlined,
                        'KM Dalam',
                        'Kamar mandi pribadi di dalam setiap unit kamar.',
                      ),
                      _facilityPill(
                        Icons.local_parking_rounded,
                        'Parkir Luas',
                        'Area parkir motor & mobil yang aman di dalam pagar kost.',
                      ),
                      _facilityPill(
                        Icons.videocam_rounded,
                        'CCTV 24 Jam',
                        'Keamanan lingkungan terpantau CCTV 24 jam penuh.',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // 5. Rekomendasi Kamar (Horizontal Card Slider)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Pilihan Kamar',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          '${availableRooms.length} dari ${kamarList.length} kamar tersedia',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    TextButton.icon(
                      onPressed: () => widget.onSwitchTab(1),
                      icon: const Text(
                        'Lihat Semua',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      label: const Icon(Icons.arrow_forward_rounded, size: 16),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                if (kost.loadingTenant && kamarList.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 36),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (kamarList.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.meeting_room_outlined,
                            size: 38,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Belum ada data kamar',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Tarik ke bawah untuk memuat ulang daftar kamar.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  SizedBox(
                    height: 252,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: kamarList.length > 6 ? 6 : kamarList.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final kamar = kamarList[index];
                        return _buildCompactRoomCard(
                          kamar,
                          allRooms: kamarList,
                          activeBooking: activeBooking,
                        );
                      },
                    ),
                  ),

                const SizedBox(height: 22),

                // 6. Papan Pengumuman & Peraturan Kost
                if (kost.pengumumanList.isNotEmpty) ...[
                  const Text(
                    'Pengumuman & Peraturan Kost',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...kost.pengumumanList.take(4).map(_buildAnnouncementCard),
                  const SizedBox(height: 16),
                ],

                // 7. Peta Lokasi Google Maps Interaktif
                const Text(
                  'Lokasi Hanna Kost',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  peta.alamat,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 10),
                GoogleMapsEmbedCard(
                  linkMaps: peta.linkMaps,
                  embedUrl: peta.embedUrl,
                  alamat: peta.alamat,
                  mapHeight: 205,
                  title: 'Hanna Kost Pontianak',
                  darkFooterBar: true,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeroBanner(
    List<BannerFotoModel> banners,
    int availableCount,
    int totalCount,
  ) {
    return Container(
      height: 190,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.secondary],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.2),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (banners.isNotEmpty)
            PageView.builder(
              controller: _bannerCtrl,
              itemCount: banners.length,
              onPageChanged: (i) => setState(() => _bannerIndex = i),
              itemBuilder: (context, i) => SmoothNetworkImage(
                url: banners[i].fotoUrl,
                fit: BoxFit.cover,
              ),
            ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.15),
                  Colors.black.withValues(alpha: 0.72),
                ],
              ),
            ),
          ),
          Positioned(
            top: 12,
            left: 12,
            child: StatusBadge(
              label: '$availableCount / $totalCount Kamar Tersedia',
              background: Colors.white.withValues(alpha: 0.92),
              foreground: AppColors.primary,
              icon: Icons.verified_rounded,
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 14,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  banners.isNotEmpty
                      ? banners[_bannerIndex % banners.length].judul
                      : 'Hunian Nyaman & Strategis',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  banners.isNotEmpty
                      ? banners[_bannerIndex % banners.length].subjudul
                      : 'Gg. Usaha Maju 9b, Pontianak Selatan • Keamanan 24 Jam',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          if (banners.length > 1)
            Positioned(
              top: 14,
              right: 14,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
                  banners.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: i == _bannerIndex ? 16 : 6,
                    height: 6,
                    margin: const EdgeInsets.only(left: 4),
                    decoration: BoxDecoration(
                      color: i == _bannerIndex
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildActiveBookingBanner(PendaftaranModel booking) {
    final isApproved =
        KostDataService.isApprovedStatus(booking.statusPendaftaran);
    return Card(
      color: isApproved ? AppColors.successBg : AppColors.infoBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isApproved
              ? const Color(0xFFBBF7D0)
              : const Color(0xFFBFDBFE),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => widget.onSwitchTab(2),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  isApproved
                      ? Icons.key_rounded
                      : Icons.hourglass_top_rounded,
                  color: isApproved ? AppColors.success : AppColors.info,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isApproved
                          ? 'Kamar ${booking.kamar.nomor} Aktif'
                          : 'Pesanan Kamar ${booking.kamar.nomor} Diproses',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isApproved
                          ? 'Aktif s/d ${AppFormat.tanggalPendek(booking.tanggalBerakhir)} • Ketuk untuk lihat'
                          : 'Ketuk untuk memantau status pembayaran & verifikasi',
                      style: const TextStyle(
                        fontSize: 11.8,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnnouncementCard(PengumumanModel item) {
    final badge = switch (item.kategori) {
      'penting' => StatusBadge.danger('Penting'),
      'aturan' => StatusBadge.warning('Peraturan'),
      _ => StatusBadge.info('Info'),
    };
    final icon = switch (item.kategori) {
      'penting' => Icons.campaign_rounded,
      'aturan' => Icons.gavel_rounded,
      _ => Icons.info_outline_rounded,
    };
    final iconColor = switch (item.kategori) {
      'penting' => AppColors.danger,
      'aturan' => AppColors.warning,
      _ => AppColors.info,
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            showModalBottomSheet<void>(
              context: context,
              showDragHandle: true,
              builder: (ctx) => Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    badge,
                    const SizedBox(height: 10),
                    Text(
                      item.judul,
                      style: const TextStyle(
                        fontSize: 17.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      item.isi,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.6,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(icon, size: 20, color: iconColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.judul,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13.8,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          badge,
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.isi,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.2,
                          height: 1.45,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _facilityPill(IconData icon, String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        avatar: Icon(icon, size: 16, color: AppColors.primary),
        label: Text(title),
        onPressed: () => _showFacilityDetail(icon, title, desc),
      ),
    );
  }

  Widget _buildCompactRoomCard(
    KamarModel kamar, {
    required List<KamarModel> allRooms,
    required PendaftaranModel? activeBooking,
  }) {
    final available =
        kamar.status.toLowerCase() == 'kosong' && kamar.sisaUnit > 0;
    final user = AppScope.authOf(context).currentUser;

    return SizedBox(
      width: 218,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () async {
            await AppRouter.openDetailKamar(
              context,
              user: user,
              kamar: kamar,
              semuaKamar: allRooms,
              pendaftaranAktif: activeBooking,
            );
            if (mounted) await _refresh();
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 122,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    SmoothNetworkImage(
                      url: kamar.fotoUrl,
                      fit: BoxFit.cover,
                      placeholder: Container(
                        color: AppColors.primaryLight,
                        child: const Icon(
                          Icons.bed_rounded,
                          size: 36,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: available
                          ? StatusBadge.success('Tersedia')
                          : StatusBadge.neutral('Terisi'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kamar ${kamar.nomor}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${kamar.ukuran} • ${kamar.lantai}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            AppFormat.rupiah(kamar.harga),
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                          const Text(
                            '/bln',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textMuted,
                            ),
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
      ),
    );
  }
}
