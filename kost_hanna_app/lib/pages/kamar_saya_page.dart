import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../router.dart';
import '../services/api_service.dart';
import '../utils/file_picker_helper.dart';
import '../utils/whatsapp_helper.dart';
import '../widgets/app_navigation.dart';
import '../widgets/booking_widgets.dart';
import '../widgets/hanna_logo.dart';
import '../widgets/smooth_motion.dart';
import 'login_page.dart';
import 'pembayaran_page.dart';

class KamarSayaPage extends StatefulWidget {
  final UserAccount currentUser;
  final PendaftaranModel? pendaftaran;
  final bool embeddedInShell;
  final VoidCallback? onBackToHome;
  final VoidCallback? onBackToExplore;

  const KamarSayaPage({
    super.key,
    required this.currentUser,
    this.pendaftaran,
    this.embeddedInShell = false,
    this.onBackToHome,
    this.onBackToExplore,
  });

  @override
  State<KamarSayaPage> createState() => _KamarSayaPageState();
}

class _KamarSayaPageState extends State<KamarSayaPage> {
  // Variabel warna sesuai :root CSS
  static const Color gradA = Color(0xFF5C6FE3);
  static const Color gradB = Color(0xFF18B89B);
  static const Color green1 = Color(0xFF2ECC71);
  static const Color green2 = Color(0xFF15A86C);
  static const Color bgSoft = Color(0xFFF2F6FB);
  static const Color textDark = Color(0xFF1F2937);
  static const Color textMuted = Color(0xFF6B7280);
  static const Color borderColor = Color(0xFFE6EAF3);
  static const Color pendingBg = Color(0xFFFEF3C7);
  static const Color pendingText = Color(0xFFD97706);
  static const Color okBg = Color(0xFFE7F8EE);
  static const Color okText = Color(0xFF16A34A);
  static const Color dangerBg = Color(0xFFFDEAEA);
  static const Color dangerText = Color(0xFFDC2626);

  int _durasiPerpanjangan = 1;
  PickedFileData? _pickedBuktiPerpanjangan;
  String? _flashMessage;
  bool _isFlashError = false;
  PendaftaranModel? _pendaftaranLive;
  List<KeluhanModel> _keluhanList = [];
  bool _isLoading = true;

  late TextEditingController _namaController;
  late TextEditingController _teleponController;
  late TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    _pendaftaranLive = widget.pendaftaran;
    _namaController = TextEditingController(
      text: widget.pendaftaran?.namaPenyewa ?? widget.currentUser.nama,
    );
    _teleponController = TextEditingController(
      text: widget.pendaftaran?.telepon ?? '',
    );
    _emailController = TextEditingController(
      text: widget.pendaftaran?.email ?? '',
    );
    _muatDataTerbaru();
  }

  Future<void> _muatDataTerbaru() async {
    try {
      final results = await Future.wait([
        ApiService.getPendaftaranPenyewa(widget.currentUser.username),
        ApiService.getKeluhanPenyewa(),
      ]);
      if (!mounted) return;
      final list = results[0] as List<PendaftaranModel>;
      final keluhan = results[1] as List<KeluhanModel>;
      final latest = list.isNotEmpty ? list.first : null;
      setState(() {
        _pendaftaranLive = latest;
        _keluhanList = keluhan;
        _isLoading = false;
        if (latest != null) {
          _namaController.text = latest.namaPenyewa;
          _teleponController.text = latest.telepon;
          _emailController.text = latest.email;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _teleponController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _showAlert(String msg, {bool isError = false}) {
    setState(() {
      _flashMessage = msg;
      _isFlashError = isError;
    });
  }

  void _goBackToDashboard() {
    if (widget.onBackToHome != null) {
      widget.onBackToHome!();
    } else if (widget.onBackToExplore != null) {
      widget.onBackToExplore!();
    } else if (Navigator.of(context).canPop()) {
      Navigator.pop(context);
    } else {
      AppRouter.goShell(context, initialTab: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= 900;
    final isMobileApp = screenWidth < 860;
    final data = _pendaftaranLive;

    return Scaffold(
      backgroundColor: bgSoft,
      appBar: widget.embeddedInShell
          ? AppBar(
              title: const Text('Kamar Saya'),
              actions: [
                IconButton(
                  tooltip: 'Muat ulang status',
                  onPressed: () async {
                    await _muatDataTerbaru();
                    if (!mounted) return;
                    _showAlert('Status terbaru berhasil dimuat.');
                  },
                  icon: const Icon(Icons.refresh_rounded),
                ),
                const SizedBox(width: 4),
              ],
            )
          : null,
      bottomNavigationBar: (isMobileApp && !widget.embeddedInShell)
          ? PenyewaBottomNavBar(
              currentIndex: 2,
              hasStatusBadge: data != null,
              onTap: (idx) {
                if (idx == 2) return;
                if (idx == 4) {
                  showPenyewaAccountSheet(
                    context,
                    user: widget.currentUser,
                    pendaftaran: data,
                    onOpenKamarSaya: () {},
                    onLogout: () {
                      ApiService.logout();
                      Navigator.pushAndRemoveUntil(
                        context,
                        smoothRoute(
                          const LoginPage(
                            initialSuccessMessage: 'Anda telah berhasil logout.',
                          ),
                        ),
                        (route) => false,
                      );
                    },
                  );
                } else {
                  _goBackToDashboard();
                }
              },
            )
          : null,
      body: Column(
        children: [
          // ==================== NAVBAR / MOBILE APP BAR (hanya jika di luar MainShell) ====================
          if (!widget.embeddedInShell) ...[
          if (isMobileApp)
            MobileAppTopBar(
              title: 'Kamar Saya',
              subtitle: 'STATUS & VERIFIKASI',
              showBack: !widget.embeddedInShell,
              actions: [
                Material(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(11),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(11),
                    onTap: () async {
                      await _muatDataTerbaru();
                      if (!mounted) return;
                      _showAlert('Status terbaru berhasil dimuat.');
                    },
                    child: const SizedBox(
                      width: 38,
                      height: 38,
                      child: Icon(
                        Icons.refresh_rounded,
                        size: 19,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ),
                ),
              ],
            )
          else
          Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: borderColor)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const HannaBrandHeader(subtitle: 'KAMAR SAYA'),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Tooltip(
                          message: 'Muat ulang status terbaru',
                          child: InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () async {
                              await _muatDataTerbaru();
                              if (!mounted) return;
                              _showAlert('Status terbaru berhasil dimuat.');
                            },
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: borderColor),
                              ),
                              child: const Icon(
                                Icons.refresh_rounded,
                                size: 18,
                                color: gradB,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton.icon(
                          onPressed: _goBackToDashboard,
                          icon: const Icon(Icons.arrow_back_rounded, size: 16),
                          label: const Text(
                            'Kembali ke Beranda',
                            style: TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 13),
                          ),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: textDark,
                            side: const BorderSide(color: borderColor),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 12),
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

          // ==================== KONTEN UTAMA ====================
          Expanded(
            child: RefreshIndicator(
              onRefresh: _muatDataTerbaru,
              child: LayoutBuilder(
              builder: (context, viewport) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: viewport.maxHeight),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1180),
                          child: Padding(
                            padding: EdgeInsets.all(isMobileApp ? 14 : 28),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Flash Alert (Success / Error)
                                if (_flashMessage != null)
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 12),
                                    margin: const EdgeInsets.only(bottom: 16),
                                    decoration: BoxDecoration(
                                      color: _isFlashError
                                          ? const Color(0xFFFEF2F2)
                                          : const Color(0xFFECFDF3),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: _isFlashError
                                            ? const Color(0xFFFECACA)
                                            : const Color(0xFFA7F3D0),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            _flashMessage!,
                                            style: TextStyle(
                                              fontSize: 13.5,
                                              color: _isFlashError
                                                  ? const Color(0xFFB91C1C)
                                                  : const Color(0xFF166534),
                                            ),
                                          ),
                                        ),
                                        InkWell(
                                          onTap: () => setState(
                                              () => _flashMessage = null),
                                          child: Icon(
                                            Icons.close,
                                            size: 18,
                                            color: _isFlashError
                                                ? const Color(0xFFB91C1C)
                                                : const Color(0xFF166534),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                if (_isLoading && data == null)
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 80),
                                    child: Center(
                                        child: CircularProgressIndicator()),
                                  )
                                // LOGIKA 1: Kamar Saya HANYA tampil jika sudah mendaftar DAN disetujui Admin
                                else if (data == null ||
                                    !KostDataService.isApprovedStatus(
                                        data.statusPendaftaran))
                                  _buildEmptyState(
                                    context,
                                    pendingData: data,
                                    isDesktop: isDesktop,
                                  )
                                // LOGIKA 2: Jika data pendaftaran sudah disetujui Admin
                                else
                                  _buildActiveRoomContent(data, isDesktop),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // ==================== FOOTER (hanya jika di luar MainShell) ====================
                      if (!isMobileApp && !widget.embeddedInShell)
                        Container(
                          width: double.infinity,
                          color: const Color(0xFF10182B),
                          padding: const EdgeInsets.symmetric(
                              vertical: 22, horizontal: 24),
                          margin: const EdgeInsets.only(top: 24),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 1180),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: const [
                                  HannaBrandHeader(
                                    darkSurface: true,
                                    logoSize: 34,
                                  ),
                                  Text(
                                    '© 2026 Hanna Kost Pontianak. Semua hak dilindungi.',
                                    style: TextStyle(
                                        color: Color(0xFFCBD5E1),
                                        fontSize: 12.5),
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
            ),
          ),
        ],
      ),
    );
  }

  // Tampilan saat belum ada data kamar atau masih menunggu persetujuan Admin
  Widget _buildEmptyState(
    BuildContext context, {
    PendaftaranModel? pendingData,
    required bool isDesktop,
  }) {
    final isPending = pendingData != null &&
        KostDataService.isPendingStatus(pendingData.statusPendaftaran);
    final isDitolak = pendingData != null &&
        pendingData.statusPendaftaran.toLowerCase().trim() == 'ditolak';
    final belumBayar = isPending && pendingData.riwayatPembayaran.isEmpty;

    final statusCard = Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        vertical: isDesktop ? 44 : 24,
        horizontal: isDesktop ? 28 : 18,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: isPending
                  ? const Color(0xFFE0F2FE)
                  : isDitolak
                      ? dangerBg
                      : const Color(0xFFF1F5F9),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isPending
                  ? Icons.hourglass_top_rounded
                  : isDitolak
                      ? Icons.cancel_outlined
                      : Icons.bed_outlined,
              size: 36,
              color: isPending
                  ? const Color(0xFF0284C7)
                  : isDitolak
                      ? dangerText
                      : textMuted,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            isPending
                ? 'Menunggu Verifikasi Admin'
                : isDitolak
                    ? 'Pendaftaran Ditolak'
                    : 'Belum Ada Data Kamar',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: textDark,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: 520,
            child: Text(
              pendingData == null
                  ? 'Akun Anda belum terdaftar di kamar manapun. Silakan pilih kamar tersedia di halaman Beranda untuk memulai pendaftaran.'
                  : 'Pantau status pendaftaran dan verifikasi pembayaran Anda secara real-time pada panel STATUS PEMBAYARAN di samping.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: textMuted,
                fontSize: 14,
                height: 1.6,
              ),
            ),
          ),
          if (isPending) ...[
            const SizedBox(height: 18),
            Container(
              constraints: const BoxConstraints(maxWidth: 520),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: pendingBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Text(
                belumBayar
                    ? 'Pendaftaran Kamar ${pendingData.kamar.nomor} (${pendingData.noReferensi}) sudah tercatat. Silakan lanjutkan upload bukti pembayaran agar segera diverifikasi Admin.'
                    : 'Pendaftaran Kamar ${pendingData.kamar.nomor} (${pendingData.noReferensi}) & bukti pembayaran sudah terkirim. Data kamar aktif akan muncul otomatis setelah disetujui Admin.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF92400E),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  height: 1.5,
                ),
              ),
            ),
          ] else if (isDitolak) ...[
            const SizedBox(height: 18),
            Container(
              constraints: const BoxConstraints(maxWidth: 520),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: dangerBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFECACA)),
              ),
              child: Text(
                'Pendaftaran Kamar ${pendingData.kamar.nomor} (${pendingData.noReferensi}) ditolak oleh Admin. Silakan ajukan pendaftaran kembali.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: dangerText,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  height: 1.5,
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              if (belumBayar)
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0284C7), Color(0xFF14B8A6)],
                    ),
                  ),
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final route = smoothRoute(
                        PembayaranPage(
                          currentUser: widget.currentUser,
                          pendaftaran: pendingData,
                        ),
                      );
                      if (widget.embeddedInShell) {
                        await Navigator.push(context, route);
                        if (mounted) await _muatDataTerbaru();
                      } else {
                        Navigator.pushReplacement(context, route);
                      }
                    },
                    icon: const Icon(Icons.payment_rounded, size: 17),
                    label: const Text(
                      'Lanjutkan Pembayaran',
                      style:
                          TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              if (pendingData != null)
                OutlinedButton.icon(
                  onPressed: () async {
                    await _muatDataTerbaru();
                    if (!mounted) return;
                    _showAlert('Status verifikasi terbaru berhasil diperbarui.');
                  },
                  icon: const Icon(Icons.refresh_rounded, size: 17),
                  label: const Text(
                    'Refresh Status',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: textDark,
                    side: const BorderSide(color: borderColor),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: const LinearGradient(colors: [green1, green2]),
                ),
                child: ElevatedButton(
                  onPressed: _goBackToDashboard,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Kembali ke Dashboard',
                    style:
                        TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    // Jika penyewa belum pernah mendaftar sama sekali -> Kartu ringkas & proporsional di tengah + panduan 3 langkah
    if (pendingData == null) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: isDesktop ? 28 : 8),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                vertical: isDesktop ? 38 : 26,
                horizontal: isDesktop ? 34 : 20,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0F172A).withValues(alpha: 0.05),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          const Color(0xFF0284C7).withValues(alpha: 0.12),
                          gradB.withValues(alpha: 0.16),
                        ],
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.bedroom_parent_outlined,
                      size: 34,
                      color: Color(0xFF0284C7),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Belum Ada Kamar Terdaftar',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: textDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Akun Anda belum terdaftar di kamar mana pun. Pilih kamar yang tersedia di Beranda untuk mulai memesan hunian di Hanna Kost.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: textMuted,
                      fontSize: 13.8,
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: bgSoft,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: borderColor),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _emptyGuideStep(
                            number: '1',
                            label: 'Pilih Kamar',
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: textMuted,
                        ),
                        Expanded(
                          child: _emptyGuideStep(
                            number: '2',
                            label: 'Bayar Sewa',
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: textMuted,
                        ),
                        Expanded(
                          child: _emptyGuideStep(
                            number: '3',
                            label: 'Kamar Aktif',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(11),
                          gradient: const LinearGradient(
                            colors: [Color(0xFF0284C7), gradB],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: gradB.withValues(alpha: 0.28),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ElevatedButton.icon(
                          onPressed: () {
                            if (widget.onBackToExplore != null) {
                              widget.onBackToExplore!();
                            } else if (Navigator.of(context).canPop()) {
                              Navigator.pop(context);
                            } else {
                              AppRouter.goShell(context, initialTab: 1);
                            }
                          },
                          icon: const Icon(Icons.search_rounded, size: 18),
                          label: const Text(
                            'Jelajahi Kamar Tersedia',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 14,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(11),
                            ),
                          ),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () async {
                          await _muatDataTerbaru();
                          if (!mounted) return;
                          _showAlert('Status terbaru berhasil dimuat.');
                        },
                        icon: const Icon(Icons.refresh_rounded, size: 17),
                        label: const Text(
                          'Refresh Status',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: textDark,
                          side: const BorderSide(color: borderColor),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(11),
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
      );
    }

    // Jika sudah mendaftar (Menunggu / Ditolak) -> Tampilkan Step Bar + Tracker 6 Langkah Verifikasi (Gambar 2 & 3)
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BookingStepBar(
          currentStep: 3,
          allCompleted: !belumBayar && !isDitolak,
        ),
        SizedBox(height: isDesktop ? 20 : 14),
        if (!isDesktop) ...[
          VerificationStatusTracker(pendaftaran: pendingData),
          const SizedBox(height: 14),
          statusCard,
        ] else
          Flex(
            direction: Axis.horizontal,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 13,
                child: statusCard,
              ),
              const SizedBox(width: 22),
              SizedBox(
                width: 360,
                child: VerificationStatusTracker(pendaftaran: pendingData),
              ),
            ],
          ),
      ],
    );
  }

  // Tampilan lengkap saat data pendaftaran kamar ditemukan
  Widget _buildActiveRoomContent(PendaftaranModel data, bool isDesktop) {
    final status = data.statusPendaftaran.toLowerCase();
    final statusLabel = status == 'disetujui'
        ? 'Disetujui'
        : (status == 'ditolak' ? 'Ditolak' : 'Menunggu');
    final statusBg = status == 'disetujui'
        ? okBg
        : (status == 'ditolak' ? dangerBg : pendingBg);
    final statusTxt = status == 'disetujui'
        ? okText
        : (status == 'ditolak' ? dangerText : pendingText);

    // Hitung sisa hari menuju tanggal berakhir
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final end = DateTime(data.tanggalBerakhir.year, data.tanggalBerakhir.month,
        data.tanggalBerakhir.day);
    final hariMenujuBerakhir = end.difference(today).inDays;
    final isExpired = hariMenujuBerakhir < 0;
    final canRenew = hariMenujuBerakhir <= 2;

    final hargaBulanan = data.kamar.harga;
    final totalPerpanjangan = hargaBulanan * _durasiPerpanjangan;

    // Cek pembayaran terakhir ditolak
    final statusBayarTerakhir = data.riwayatPembayaran.isNotEmpty
        ? data.riwayatPembayaran.first.statusBayar.toLowerCase()
        : '';
    final showUploadUlang = statusBayarTerakhir == 'ditolak';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Page Top (di HP judul sudah tampil di MobileAppTopBar)
        if (isDesktop) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kamar Saya',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: textDark,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Informasi hunian Anda yang sudah disetujui pemilik kost.',
                      style: TextStyle(color: textMuted, fontSize: 13.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: const LinearGradient(colors: [green1, green2]),
                ),
                child: ElevatedButton.icon(
                  onPressed: () {
                    WhatsAppHelper.openChat(
                      phone: WhatsAppHelper.pemilikPhone,
                      message:
                          'Halo Pengelola Hanna Kost, saya ${data.namaPenyewa} (Kamar ${data.kamar.nomor} / Ref ${data.noReferensi}). Ingin menanyakan terkait kamar saya.',
                    );
                  },
                  icon: const Icon(Icons.chat_outlined, size: 17),
                  label: const Text('Hubungi Pemilik'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
        ],

        // Hero Banner
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(isDesktop ? 24 : 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [gradA, gradB],
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Kamar ${data.kamar.nomor}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      data.namaPenyewa,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'No. Referensi: ${data.noReferensi} • Status: $statusLabel',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    color: statusTxt,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // 3 Kartu Statistik (Selalu rapi 3 kolom sejajar di HP maupun Desktop)
        Row(
          children: [
            Expanded(
                child: _statCard('MASUK', formatTanggalIndo(data.tanggalMasuk))),
            const SizedBox(width: 8),
            Expanded(
                child:
                    _statCard('BERAKHIR', formatTanggalIndo(data.tanggalBerakhir))),
            const SizedBox(width: 8),
            Expanded(child: _statCard('DURASI', '${data.durasiSewa} bln')),
          ],
        ),
        const SizedBox(height: 12),

        // Pengingat Jatuh Tempo Sewa (Hitung Mundur Sisa Hari)
        _buildCountdownBanner(
          hariMenujuBerakhir: hariMenujuBerakhir,
          tanggalBerakhir: data.tanggalBerakhir,
        ),
        const SizedBox(height: 16),

        // Grid 2 Kolom (Kiri 1.3fr : Kanan 0.7fr)
        Flex(
          direction: isDesktop ? Axis.horizontal : Axis.vertical,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ================= KOLOM KIRI =================
            Expanded(
              flex: isDesktop ? 13 : 0,
              child: Column(
                children: [
                  // Card Detail Kamar
                  _cardBox(
                    title: 'Detail Kamar',
                    child: Column(
                      children: [
                        Container(
                          height: 180,
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 14),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: borderColor),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: SmoothNetworkImage(
                            url: data.kamar.fotoUrl,
                            fit: BoxFit.cover,
                            placeholder: Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Color(0xFFEEF1F8),
                                    Color(0xFFE6F6F0)
                                  ],
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.king_bed_outlined,
                                      size: 46, color: Color(0xFF5C6FE3)),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Foto Kamar ${data.kamar.nomor} (${data.kamar.lantai})',
                                    style: const TextStyle(
                                        color: textMuted, fontSize: 12.5),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        _detailRow('Nomor Kamar', data.kamar.nomor),
                        _detailRow('Harga / Bulan',
                            formatRupiah(data.kamar.harga)),
                        _detailRow('Ukuran', data.kamar.ukuran),
                        _detailRow('Fasilitas', data.kamar.fasilitas,
                            isLast: true),
                      ],
                    ),
                  ),

                  // Card Riwayat Pembayaran
                  _cardBox(
                    title: 'Riwayat Pembayaran',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (data.riwayatPembayaran.isNotEmpty)
                          ...List.generate(data.riwayatPembayaran.length, (i) {
                            final bayar = data.riwayatPembayaran[i];
                            final st = bayar.statusBayar.toLowerCase();
                            final lunas = st == 'lunas' || st == 'paid';
                            final ditolak = st == 'ditolak';
                            final label = lunas
                                ? 'Lunas'
                                : (ditolak ? 'Ditolak' : 'Menunggu');
                            final bg = lunas
                                ? okBg
                                : (ditolak ? dangerBg : pendingBg);
                            final txt = lunas
                                ? okText
                                : (ditolak ? dangerText : pendingText);

                            return Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                border: i < data.riwayatPembayaran.length - 1
                                    ? const Border(
                                        bottom: BorderSide(color: borderColor))
                                    : null,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        formatTanggalIndo(bayar.tglBayar),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13.5,
                                          color: textDark,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        formatRupiah(bayar.jumlahBayar),
                                        style: const TextStyle(
                                          color: textMuted,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: bg,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      label,
                                      style: TextStyle(
                                        color: txt,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          })
                        else if (status == 'disetujui')
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      formatTanggalIndo(data.tanggalMasuk),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                    const Text(
                                      'Pembayaran status otomatis ditandai lunas setelah persetujuan pemilik.',
                                      style: TextStyle(
                                          color: textMuted, fontSize: 12.5),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: okBg,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: const Text(
                                  'Lunas',
                                  style: TextStyle(
                                    color: okText,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          )
                        else
                          const Text(
                            'Belum ada riwayat pembayaran.',
                            style: TextStyle(color: textMuted, fontSize: 13.5),
                          ),
                        if (showUploadUlang) ...[
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () async {
                                final res = await ApiService.kirimPembayaran(
                                  idPendaftaran: data.idPendaftaran,
                                  fileName:
                                      'bukti_ulang_${DateTime.now().millisecondsSinceEpoch}.png',
                                );
                                if (!mounted) return;
                                _showAlert(res.message, isError: !res.success);
                                if (res.success) {
                                  await _muatDataTerbaru();
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: green2,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child:
                                  const Text('Upload Bukti Pembayaran Ulang'),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Status pembayaran terakhir ditolak. Silakan upload bukti pembayaran ulang untuk diverifikasi kembali.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: textMuted, fontSize: 12.5),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // Card Laporan Keluhan & Perbaikan Fasilitas
                  _buildKeluhanSectionCard(data),
                ],
              ),
            ),

            if (isDesktop)
              const SizedBox(width: 20)
            else
              const SizedBox(height: 4),

            // ================= KOLOM KANAN =================
            Expanded(
              flex: isDesktop ? 7 : 0,
              child: Column(
                children: [
                  // Card Perpanjang Sewa
                  _cardBox(
                    title: 'Perpanjang Sewa',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Notice Box
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          margin: const EdgeInsets.only(bottom: 14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF7ED),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFFED7AA)),
                          ),
                          child: Text(
                            isExpired
                                ? 'Durasi sewa Anda sudah berakhir pada ${formatTanggalIndo(data.tanggalBerakhir)}. Silakan transfer pembayaran perpanjangan, lalu upload bukti transfer di bawah.'
                                : canRenew
                                    ? 'Masa sewa Anda akan berakhir pada ${formatTanggalIndo(data.tanggalBerakhir)}. Pembayaran perpanjangan sudah tersedia karena jatuh tempo tinggal ${hariMenujuBerakhir < 0 ? 0 : hariMenujuBerakhir} hari lagi.'
                                    : 'Masa sewa Anda masih aktif sampai ${formatTanggalIndo(data.tanggalBerakhir)}. Pembayaran perpanjangan akan aktif saat jatuh tempo tinggal 1 sampai 2 hari lagi atau setelah durasi sewa habis.',
                            style: const TextStyle(
                              color: Color(0xFF9A3412),
                              fontSize: 13,
                              height: 1.55,
                            ),
                          ),
                        ),

                        // Durasi Perpanjangan
                        const Text(
                          'DURASI PERPANJANGAN',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: textMuted,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: canRenew ? Colors.white : bgSoft,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: borderColor),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<int>(
                              value: _durasiPerpanjangan,
                              isExpanded: true,
                              items: const [
                                DropdownMenuItem(
                                    value: 1, child: Text('1 bulan')),
                                DropdownMenuItem(
                                    value: 3, child: Text('3 bulan')),
                                DropdownMenuItem(
                                    value: 6, child: Text('6 bulan')),
                                DropdownMenuItem(
                                    value: 12, child: Text('12 bulan')),
                              ],
                              onChanged: canRenew
                                  ? (val) {
                                      if (val != null) {
                                        setState(
                                            () => _durasiPerpanjangan = val);
                                      }
                                    }
                                  : null,
                            ),
                          ),
                        ),

                        // Total Bayar
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          margin: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0FDF4),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFBBF7D0)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Total Bayar',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: textDark),
                              ),
                              Text(
                                formatRupiah(totalPerpanjangan),
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: okText,
                                    fontSize: 15),
                              ),
                            ],
                          ),
                        ),

                        // Bukti Transfer
                        const Text(
                          'BUKTI TRANSFER',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: textMuted,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        OutlinedButton.icon(
                          onPressed: canRenew
                              ? () async {
                                  final picked = await pickLocalFile(
                                    accept: 'image/*,application/pdf',
                                  );
                                  if (picked != null && mounted) {
                                    setState(
                                        () => _pickedBuktiPerpanjangan = picked);
                                  }
                                }
                              : null,
                          icon: const Icon(Icons.upload_file_outlined, size: 18),
                          label: Text(
                            _pickedBuktiPerpanjangan?.name ??
                                'Pilih File Bukti Transfer',
                            overflow: TextOverflow.ellipsis,
                          ),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 44),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Submit Button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: canRenew
                                ? () async {
                                    if (_pickedBuktiPerpanjangan == null) {
                                      _showAlert(
                                        'Silakan pilih file bukti transfer terlebih dahulu.',
                                        isError: true,
                                      );
                                      return;
                                    }
                                    final res = await ApiService.perpanjangSewa(
                                      idPendaftaran: data.idPendaftaran,
                                      durasiSewa: _durasiPerpanjangan,
                                      fileName: _pickedBuktiPerpanjangan!.name,
                                      fileBytes:
                                          _pickedBuktiPerpanjangan!.bytes,
                                    );
                                    if (!mounted) return;
                                    if (res.success) {
                                      setState(
                                          () => _pickedBuktiPerpanjangan = null);
                                      await _muatDataTerbaru();
                                    }
                                    _showAlert(res.message,
                                        isError: !res.success);
                                  }
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: green2,
                              disabledBackgroundColor:
                                  green2.withValues(alpha: 0.45),
                              foregroundColor: Colors.white,
                              disabledForegroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: Text(
                              canRenew
                                  ? 'Kirim Pembayaran Perpanjangan'
                                  : 'Pembayaran Belum Tersedia',
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Tracker Status Verifikasi 6 Langkah (Terverifikasi)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: VerificationStatusTracker(pendaftaran: data),
                  ),

                  // Card Pesan untuk Pemilik & Perbarui Profil
                  _cardBox(
                    title: 'Pesan untuk Pemilik',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Kirim pesan singkat untuk pemilik kost (via WhatsApp).',
                          style: TextStyle(color: textMuted, fontSize: 13.5),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            gradient:
                                const LinearGradient(colors: [green1, green2]),
                          ),
                          child: ElevatedButton.icon(
                            onPressed: () {
                              WhatsAppHelper.openChat(
                                phone: WhatsAppHelper.pemilikPhone,
                                message:
                                    'Halo Pengelola Hanna Kost, saya ${data.namaPenyewa} (Kamar ${data.kamar.nomor} / Ref ${data.noReferensi}). Ingin menghubungi terkait hunian saya.',
                              );
                            },
                            icon: const Icon(Icons.chat, size: 18),
                            label: const Text('Kirim Pesan via WhatsApp'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 14),
                          child: Divider(color: borderColor, height: 1),
                        ),
                        const Text(
                          'Perbarui Profil',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: textDark,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _profileField('NAMA LENGKAP', _namaController),
                        _profileField('NO. TELEPON', _teleponController),
                        _profileField('EMAIL', _emailController),
                        const SizedBox(height: 4),
                        Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            gradient:
                                const LinearGradient(colors: [green1, green2]),
                          ),
                          child: ElevatedButton(
                            onPressed: () async {
                              final res = await ApiService.updateProfilPenyewa(
                                idPendaftaran: data.idPendaftaran,
                                nama: _namaController.text.trim(),
                                telepon: _teleponController.text.trim(),
                                email: _emailController.text.trim(),
                              );
                              if (!mounted) return;
                              if (res.success) {
                                await _muatDataTerbaru();
                              }
                              _showAlert(res.message, isError: !res.success);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text(
                              'Simpan',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCountdownBanner({
    required int hariMenujuBerakhir,
    required DateTime tanggalBerakhir,
  }) {
    final bool overdue = hariMenujuBerakhir < 0;
    final bool urgent = hariMenujuBerakhir <= 7;
    final bg = overdue
        ? dangerBg
        : (urgent ? pendingBg : okBg);
    final fg = overdue
        ? dangerText
        : (urgent ? pendingText : okText);
    final icon = overdue
        ? Icons.warning_amber_rounded
        : (urgent ? Icons.notifications_active_outlined : Icons.verified_outlined);

    final title = overdue
        ? 'Masa Sewa Lewat ${hariMenujuBerakhir.abs()} Hari!'
        : hariMenujuBerakhir == 0
            ? 'Sewa Jatuh Tempo Hari Ini!'
            : 'Sisa Masa Sewa: $hariMenujuBerakhir Hari Lagi';
    final sub = overdue
        ? 'Berakhir pada ${formatTanggalIndo(tanggalBerakhir)}. Segera lakukan perpanjangan di bawah.'
        : 'Berakhir pada ${formatTanggalIndo(tanggalBerakhir)}.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: fg.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Icon(icon, color: fg, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: fg,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  sub,
                  style: TextStyle(
                    fontSize: 11.8,
                    color: fg.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _bukaFormKeluhan(PendaftaranModel data) {
    final formKey = GlobalKey<FormState>();
    final judulCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String kategori = 'AC / Listrik';
    PickedFileData? pickedFoto;
    bool sending = false;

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
                  Text(
                    'Laporkan Kendala • Kamar ${data.kamar.nomor}',
                    style: const TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      color: textDark,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      'AC / Listrik',
                      'Air / Kamar Mandi',
                      'WiFi',
                      'Furnitur',
                      'Lainnya',
                    ].map((cat) {
                      return ChoiceChip(
                        label: Text(cat),
                        selected: kategori == cat,
                        onSelected: (_) => setSheet(() => kategori = cat),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: judulCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Judul Kendala *',
                      hintText: 'Contoh: AC kamar kurang dingin',
                    ),
                    validator: (v) =>
                        (v ?? '').trim().isEmpty ? 'Judul wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: descCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Detail Keluhan *',
                      hintText: 'Jelaskan kendala agar teknisi bisa segera menangani',
                    ),
                    validator: (v) =>
                        (v ?? '').trim().isEmpty ? 'Detail wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final f = await pickLocalFile(accept: 'image/*');
                      if (f != null) setSheet(() => pickedFoto = f);
                    },
                    icon: const Icon(Icons.add_a_photo_outlined, size: 18),
                    label: Text(
                      pickedFoto?.name ?? 'Lampirkan Foto Kendala (Opsional)',
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 44),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: sending
                          ? null
                          : () async {
                              if (!formKey.currentState!.validate()) return;
                              setSheet(() => sending = true);
                              final res = await ApiService.kirimKeluhan(
                                judul: judulCtrl.text.trim(),
                                deskripsi: descCtrl.text.trim(),
                                kategori: kategori,
                                fotoFileName: pickedFoto?.name,
                                fotoBytes: pickedFoto?.bytes,
                              );
                              if (!ctx.mounted) return;
                              Navigator.pop(ctx);
                              _showAlert(res.message, isError: !res.success);
                              if (res.success) await _muatDataTerbaru();
                            },
                      icon: const Icon(Icons.send_rounded, size: 17),
                      label: Text(sending ? 'Mengirim...' : 'Kirim Laporan'),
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

  Widget _buildKeluhanSectionCard(PendaftaranModel data) {
    return _cardBox(
      title: 'Laporan Keluhan & Perbaikan',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Ada fasilitas kamar rusak? Laporkan langsung ke pengelola.',
                  style: TextStyle(fontSize: 12.5, color: textMuted),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: () => _bukaFormKeluhan(data),
                icon: const Icon(Icons.build_outlined, size: 15),
                label: const Text('Lapor'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_keluhanList.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Belum ada laporan keluhan.',
                style: TextStyle(fontSize: 12.5, color: textMuted),
              ),
            )
          else
            ..._keluhanList.map((k) {
              final bg = k.status == 'selesai'
                  ? okBg
                  : (k.status == 'diproses'
                      ? const Color(0xFFEFF6FF)
                      : pendingBg);
              final fg = k.status == 'selesai'
                  ? okText
                  : (k.status == 'diproses'
                      ? const Color(0xFF2563EB)
                      : pendingText);
              final label = k.status == 'selesai'
                  ? 'Selesai'
                  : (k.status == 'diproses' ? 'Diproses' : 'Menunggu');

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: bgSoft,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${k.kategori} • ${k.judul}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.2,
                              color: textDark,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 3),
                          decoration: BoxDecoration(
                            color: bg,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: fg,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      k.deskripsi,
                      style: const TextStyle(fontSize: 12.2, color: textMuted),
                    ),
                    if (k.tanggapanAdmin.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Tanggapan Pemilik: ${k.tanggapanAdmin}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: green2,
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _emptyGuideStep({required String number, required String label}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 26,
          height: 26,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Color(0xFFE0F2FE),
            shape: BoxShape.circle,
          ),
          child: Text(
            number,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0284C7),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: textDark,
          ),
        ),
      ],
    );
  }

  Widget _statCard(String label, String value) {
    return FadeSlideIn(
      child: HoverLiftCard(
        borderRadius: BorderRadius.circular(14),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
                color: textMuted,
              ),
            ),
            const SizedBox(height: 5),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: textDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cardBox({required String title, required Widget child}) {
    return FadeSlideIn(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        margin: const EdgeInsets.only(bottom: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1E3A8A).withValues(alpha: 0.04),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: textDark,
              ),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value, {bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: borderColor)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(color: textMuted, fontSize: 13.5)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13.5,
                color: textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: textMuted,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            style: const TextStyle(fontSize: 13.5),
            decoration: InputDecoration(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: borderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: borderColor),
              ),
            ),
          ),
        ],
      ),
    );
  }
}