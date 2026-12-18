import 'package:flutter/foundation.dart';
import '../core/api.dart';

/// State management data utama kost (Penyewa & Pemilik/Admin)
/// Memisahkan logika pemanggilan REST API CodeIgniter dari layer UI.
class KostState extends ChangeNotifier {
  // ===== Data Penyewa / Publik =====
  List<KamarModel> _kamarList = [];
  List<BannerFotoModel> _banners = [];
  PetaLokasiData _petaLokasi = const PetaLokasiData();
  List<PengumumanModel> _pengumumanList = [];
  List<PendaftaranModel> _pendaftaranUser = [];
  List<KeluhanModel> _keluhanList = [];
  bool _loadingTenant = false;
  String? _tenantError;

  // ===== Data Admin / Pemilik =====
  PemilikDashboardData? _adminDashboard;
  String _dashboardRange = '3-bulan';
  bool _loadingAdminDashboard = false;
  String? _adminError;

  PemilikPenyewaData? _adminPenyewa;
  bool _loadingAdminPenyewa = false;
  String? _adminPenyewaError;

  List<KamarModel> _adminKamarList = [];
  bool _loadingAdminKamar = false;
  String? _adminKamarError;

  Map<String, dynamic>? _adminLaporan;
  bool _loadingAdminLaporan = false;
  String? _adminLaporanError;

  // Getters Penyewa
  List<KamarModel> get kamarList => _kamarList;
  List<BannerFotoModel> get banners => _banners;
  PetaLokasiData get petaLokasi => _petaLokasi;
  List<PengumumanModel> get pengumumanList => _pengumumanList;
  List<PendaftaranModel> get pendaftaranUser => _pendaftaranUser;
  List<KeluhanModel> get keluhanList => _keluhanList;
  int get keluhanAktifCount =>
      _keluhanList.where((k) => k.status != 'selesai').length;
  PendaftaranModel? get latestPendaftaran =>
      _pendaftaranUser.isNotEmpty ? _pendaftaranUser.first : null;

  bool get hasActiveOrPendingBooking {
    final p = latestPendaftaran;
    if (p == null) return false;
    return KostDataService.isPendingStatus(p.statusPendaftaran) ||
        KostDataService.isApprovedStatus(p.statusPendaftaran);
  }

  bool get loadingTenant => _loadingTenant;
  String? get tenantError => _tenantError;

  int get totalKamarTersedia => _kamarList
      .where((k) => k.status.toLowerCase() == 'kosong' && k.sisaUnit > 0)
      .length;

  // Getters Admin
  PemilikDashboardData? get adminDashboard => _adminDashboard;
  String get dashboardRange => _dashboardRange;
  bool get loadingAdminDashboard => _loadingAdminDashboard;
  String? get adminError => _adminError;

  PemilikPenyewaData? get adminPenyewa => _adminPenyewa;
  bool get loadingAdminPenyewa => _loadingAdminPenyewa;
  String? get adminPenyewaError => _adminPenyewaError;

  List<KamarModel> get adminKamarList => _adminKamarList;
  bool get loadingAdminKamar => _loadingAdminKamar;
  String? get adminKamarError => _adminKamarError;

  Map<String, dynamic>? get adminLaporan => _adminLaporan;
  bool get loadingAdminLaporan => _loadingAdminLaporan;
  String? get adminLaporanError => _adminLaporanError;

  /// Muat data publik tanpa login (Mode Tamu: Kamar, Banner, Peta Lokasi, Pengumuman)
  Future<void> loadPublicData() async {
    _loadingTenant = true;
    _tenantError = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        ApiService.getDaftarKamar(),
        ApiService.getBanners(),
        ApiService.getPetaLokasi(),
        ApiService.getPengumuman(),
      ]);

      _kamarList = results[0] as List<KamarModel>;
      _banners = results[1] as List<BannerFotoModel>;
      _petaLokasi = results[2] as PetaLokasiData;
      _pengumumanList = results[3] as List<PengumumanModel>;
      _pendaftaranUser = [];
      _keluhanList = [];
    } catch (e) {
      _tenantError = 'Gagal memuat data dari server: $e';
    } finally {
      _loadingTenant = false;
      notifyListeners();
    }
  }

  /// Muat data lengkap untuk halaman Penyewa (Kamar, Banner, Peta, Pengumuman, Pendaftaran, Keluhan)
  Future<void> loadTenantData(String username) async {
    _loadingTenant = true;
    _tenantError = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        ApiService.getDaftarKamar(),
        ApiService.getBanners(),
        ApiService.getPetaLokasi(),
        ApiService.getPengumuman(),
        ApiService.getPendaftaranPenyewa(username),
        ApiService.getKeluhanPenyewa(),
      ]);

      _kamarList = results[0] as List<KamarModel>;
      _banners = results[1] as List<BannerFotoModel>;
      _petaLokasi = results[2] as PetaLokasiData;
      _pengumumanList = results[3] as List<PengumumanModel>;
      _pendaftaranUser = results[4] as List<PendaftaranModel>;
      _keluhanList = results[5] as List<KeluhanModel>;
    } catch (e) {
      _tenantError = 'Gagal memuat data dari server: $e';
    } finally {
      _loadingTenant = false;
      notifyListeners();
    }
  }

  /// Muat data Dashboard Pemilik / Admin + Pengumuman + Keluhan
  Future<void> loadAdminDashboard({String? range}) async {
    if (range != null) {
      _dashboardRange = range;
    }
    _loadingAdminDashboard = true;
    _adminError = null;
    notifyListeners();

    final results = await Future.wait([
      ApiService.getPemilikDashboard(range: _dashboardRange),
      ApiService.getPengumuman(),
      ApiService.getKeluhanPemilik(),
    ]);
    final res = results[0] as ApiResult<PemilikDashboardData>;
    _pengumumanList = results[1] as List<PengumumanModel>;
    _keluhanList = results[2] as List<KeluhanModel>;

    _loadingAdminDashboard = false;
    if (res.success && res.data != null) {
      _adminDashboard = res.data;
    } else {
      _adminError = res.message;
    }
    notifyListeners();
  }

  Future<ApiResult<void>> tambahPengumuman({
    required String judul,
    required String isi,
    String kategori = 'info',
  }) async {
    final res = await ApiService.tambahPengumuman(
      judul: judul,
      isi: isi,
      kategori: kategori,
    );
    if (res.success) {
      _pengumumanList = await ApiService.getPengumuman();
      notifyListeners();
    }
    return res;
  }

  Future<ApiResult<void>> hapusPengumuman(int id) async {
    final res = await ApiService.hapusPengumuman(id);
    if (res.success) {
      _pengumumanList = await ApiService.getPengumuman();
      notifyListeners();
    }
    return res;
  }

  Future<ApiResult<void>> updateStatusKeluhan({
    required int idKeluhan,
    required String status,
    String tanggapanAdmin = '',
  }) async {
    final res = await ApiService.updateStatusKeluhan(
      idKeluhan: idKeluhan,
      status: status,
      tanggapanAdmin: tanggapanAdmin,
    );
    if (res.success) {
      _keluhanList = await ApiService.getKeluhanPemilik();
      notifyListeners();
    }
    return res;
  }

  /// Muat data Kelola Penyewa Admin
  Future<void> loadAdminPenyewa() async {
    _loadingAdminPenyewa = true;
    _adminPenyewaError = null;
    notifyListeners();

    final res = await ApiService.getPemilikPenyewa();
    _loadingAdminPenyewa = false;
    if (res.success && res.data != null) {
      _adminPenyewa = res.data;
    } else {
      _adminPenyewaError = res.message;
    }
    notifyListeners();
  }

  /// Muat data Kelola Kamar, Banner, & Peta Lokasi Admin
  Future<void> loadAdminKamar() async {
    _loadingAdminKamar = true;
    _adminKamarError = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        ApiService.getPemilikKamarList(),
        ApiService.getBanners(),
        ApiService.getPetaLokasi(),
      ]);
      final kamarRes = results[0] as ApiResult<List<KamarModel>>;
      if (kamarRes.success && kamarRes.data != null) {
        _adminKamarList = kamarRes.data!;
      } else {
        _adminKamarError = kamarRes.message;
      }
      _banners = results[1] as List<BannerFotoModel>;
      _petaLokasi = results[2] as PetaLokasiData;
    } catch (e) {
      _adminKamarError = 'Gagal memuat data kamar: $e';
    } finally {
      _loadingAdminKamar = false;
      notifyListeners();
    }
  }

  /// Muat data Laporan Pendapatan Admin
  Future<void> loadAdminLaporan({
    required String periode,
    required String tanggal,
    required String bulan,
  }) async {
    _loadingAdminLaporan = true;
    _adminLaporanError = null;
    notifyListeners();

    final res = await ApiService.getPemilikLaporan(
      periode: periode,
      tanggal: tanggal,
      bulan: bulan,
    );
    _loadingAdminLaporan = false;
    if (res.success && res.data != null) {
      _adminLaporan = res.data;
    } else {
      _adminLaporanError = res.message;
    }
    notifyListeners();
  }

  // ===== Aksi Mutasi Admin (otomatis sinkron Dashboard & Tab terkait) =====

  Future<ApiResult<void>> setujuiPendaftaran(int idPendaftaran) async {
    final res = await ApiService.setujuiPendaftaran(idPendaftaran);
    if (res.success) {
      await Future.wait([loadAdminDashboard(), loadAdminPenyewa()]);
    }
    return res;
  }

  Future<ApiResult<void>> tolakPendaftaran(int idPendaftaran) async {
    final res = await ApiService.tolakPendaftaran(idPendaftaran);
    if (res.success) {
      await Future.wait([loadAdminDashboard(), loadAdminPenyewa()]);
    }
    return res;
  }

  Future<ApiResult<void>> verifikasiPembayaran(int idPembayaran) async {
    final res = await ApiService.verifikasiPembayaran(idPembayaran);
    if (res.success) await loadAdminDashboard();
    return res;
  }

  Future<ApiResult<void>> tolakPembayaran(int idPembayaran) async {
    final res = await ApiService.tolakPembayaran(idPembayaran);
    if (res.success) await loadAdminDashboard();
    return res;
  }

  Future<ApiResult<void>> akhiriSewa(int idPendaftaran) async {
    final res = await ApiService.akhiriSewa(idPendaftaran);
    if (res.success) {
      await Future.wait([loadAdminDashboard(), loadAdminPenyewa()]);
    }
    return res;
  }

  Future<ApiResult<void>> tambahPenyewaManual({
    required String nama,
    required String telepon,
    required String email,
    required int idKamar,
    required int durasiSewa,
    required String tanggalMulai,
  }) async {
    final res = await ApiService.tambahPenyewaManual(
      nama: nama,
      telepon: telepon,
      email: email,
      idKamar: idKamar,
      durasiSewa: durasiSewa,
      tanggalMulai: tanggalMulai,
    );
    if (res.success) {
      await Future.wait([loadAdminDashboard(), loadAdminPenyewa()]);
    }
    return res;
  }

  Future<ApiResult<void>> hapusRiwayatPenyewa(int idPendaftaran) async {
    final res = await ApiService.hapusRiwayatPenyewa(idPendaftaran);
    if (res.success) await loadAdminPenyewa();
    return res;
  }

  Future<ApiResult<void>> bersihkanRiwayatDitolak() async {
    final res = await ApiService.bersihkanRiwayatDitolak();
    if (res.success) await loadAdminPenyewa();
    return res;
  }

  Future<ApiResult<void>> simpanKamar({
    int? idKamar,
    required String nomorKamar,
    required String ukuran,
    required int harga,
    required int sisaUnit,
    required String fasilitas,
    required String statusKamar,
    String? fotoFileName,
    Uint8List? fotoBytes,
  }) async {
    final res = idKamar == null
        ? await ApiService.tambahKamar(
            nomorKamar: nomorKamar,
            ukuran: ukuran,
            harga: harga,
            sisaUnit: sisaUnit,
            fasilitas: fasilitas,
            statusKamar: statusKamar,
            fotoFileName: fotoFileName,
            fotoBytes: fotoBytes,
          )
        : await ApiService.updateKamar(
            idKamar: idKamar,
            nomorKamar: nomorKamar,
            ukuran: ukuran,
            harga: harga,
            sisaUnit: sisaUnit,
            fasilitas: fasilitas,
            statusKamar: statusKamar,
            fotoFileName: fotoFileName,
            fotoBytes: fotoBytes,
          );
    if (res.success) {
      await Future.wait([loadAdminKamar(), loadAdminDashboard()]);
    }
    return res;
  }

  Future<ApiResult<void>> hapusKamar(int idKamar) async {
    final res = await ApiService.hapusKamar(idKamar);
    if (res.success) {
      await Future.wait([loadAdminKamar(), loadAdminDashboard()]);
    }
    return res;
  }

  Future<ApiResult<void>> tambahBanner({
    required String fileName,
    required Uint8List fileBytes,
    required String judul,
    required String subjudul,
  }) async {
    final res = await ApiService.tambahBanner(
      fileName: fileName,
      fileBytes: fileBytes,
      judul: judul,
      subjudul: subjudul,
    );
    if (res.success) await loadAdminKamar();
    return res;
  }

  Future<ApiResult<void>> hapusBanner(int idBanner) async {
    final res = await ApiService.hapusBanner(idBanner);
    if (res.success) await loadAdminKamar();
    return res;
  }

  Future<ApiResult<PetaLokasiData>> simpanPetaLokasi({
    required String alamat,
    required String linkMaps,
  }) async {
    final res = await ApiService.simpanPetaLokasi(
      alamat: alamat,
      linkMaps: linkMaps,
    );
    if (res.success) {
      if (res.data != null) _petaLokasi = res.data!;
      await loadAdminKamar();
    }
    return res;
  }

  Future<ApiResult<void>> hapusPetaLokasi() async {
    final res = await ApiService.hapusPetaLokasi();
    if (res.success) await loadAdminKamar();
    return res;
  }

  void clear() {
    _kamarList = [];
    _banners = [];
    _petaLokasi = const PetaLokasiData();
    _pengumumanList = [];
    _pendaftaranUser = [];
    _keluhanList = [];
    _adminDashboard = null;
    _adminPenyewa = null;
    _adminKamarList = [];
    _adminLaporan = null;
    _tenantError = null;
    _adminError = null;
    _adminPenyewaError = null;
    _adminKamarError = null;
    _adminLaporanError = null;
    notifyListeners();
  }
}
