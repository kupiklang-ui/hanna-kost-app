import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

import '../data/mock_data.dart';
import '../utils/session_storage.dart';

class ApiResult<T> {
  final bool success;
  final String message;
  final T? data;

  ApiResult({required this.success, required this.message, this.data});
}

class PemilikDashboardData {
  final int sisaUnit;
  final int kamarTerisi;
  final int menungguVerif;
  final int pendapatan;
  final List<Map<String, dynamic>> pendaftaranBaru;
  final List<Map<String, dynamic>> pembayaranMenunggu;
  final List<Map<String, dynamic>> penyewaAktif;
  final List<GrafikBulananItem> grafik;

  PemilikDashboardData({
    required this.sisaUnit,
    required this.kamarTerisi,
    required this.menungguVerif,
    required this.pendapatan,
    required this.pendaftaranBaru,
    required this.pembayaranMenunggu,
    required this.penyewaAktif,
    required this.grafik,
  });
}

class PemilikPenyewaData {
  final Map<String, int> statistik;
  final List<Map<String, dynamic>> pendaftaranBaru;
  final List<Map<String, dynamic>> penyewaAktif;
  final List<Map<String, dynamic>> riwayat;
  final List<Map<String, dynamic>> kamarKosong;

  PemilikPenyewaData({
    required this.statistik,
    required this.pendaftaranBaru,
    required this.penyewaAktif,
    required this.riwayat,
    required this.kamarKosong,
  });
}

class PetaLokasiData {
  final String? fotoUrl;
  final String alamat;
  final String linkMaps;
  final String embedUrl;

  const PetaLokasiData({
    this.fotoUrl,
    this.alamat = 'Gg. Usaha Maju 9b, Pontianak Selatan',
    this.linkMaps = '',
    this.embedUrl = '',
  });
}

class PengumumanModel {
  final int id;
  final String judul;
  final String isi;
  final String kategori; // 'info' | 'penting' | 'aturan'
  final String createdAt;

  const PengumumanModel({
    required this.id,
    required this.judul,
    required this.isi,
    this.kategori = 'info',
    this.createdAt = '',
  });
}

class KeluhanModel {
  final int id;
  final String namaPenyewa;
  final String nomorKamar;
  final String kategori;
  final String judul;
  final String deskripsi;
  final String? fotoUrl;
  final String status; // 'menunggu' | 'diproses' | 'selesai'
  final String tanggapanAdmin;
  final String createdAt;

  const KeluhanModel({
    required this.id,
    required this.namaPenyewa,
    required this.nomorKamar,
    required this.kategori,
    required this.judul,
    required this.deskripsi,
    this.fotoUrl,
    this.status = 'menunggu',
    this.tanggapanAdmin = '',
    this.createdAt = '',
  });
}

class ApiService {
  // Override opsional saat build APK: flutter build apk --dart-define=API_URL=https://domainanda.com/api
  static const String _envApiUrl = String.fromEnvironment('API_URL');

  // Alamat HTTPS publik Cloudflare Tunnel default untuk aplikasi Android/iOS (tembus Wi-Fi kost & 4G/5G)
  static const String defaultPublicOrigin =
      'https://mixed-carolina-counting-camcorders.trycloudflare.com';

  // Fallback IP Wi-Fi LAN laptop Laragon
  static const String lanServerIp = '192.168.18.253';
  static const int serverPort = 8081;

  /// Normalisasi input user seperti "https://abc.trycloudflare.com",
  /// "https://abc.trycloudflare.com/api", atau "192.168.18.253:8081" -> origin bersih tanpa "/api"
  static String normalizeOriginInput(String raw) {
    var s = raw.trim();
    if (s.isEmpty) return '';
    if (!s.startsWith('http://') && !s.startsWith('https://')) {
      final isLocalIp =
          s.startsWith('192.168.') ||
          s.startsWith('10.') ||
          s.startsWith('127.') ||
          s.startsWith('localhost');
      s = '${isLocalIp ? 'http' : 'https'}://$s';
    }
    while (s.endsWith('/')) {
      s = s.substring(0, s.length - 1);
    }
    if (s.toLowerCase().endsWith('/api')) {
      s = s.substring(0, s.length - 4);
    }
    return s;
  }

  static void setCustomServerUrl(String raw) {
    final origin = normalizeOriginInput(raw);
    if (origin.isEmpty) {
      SessionStorage.clearServerUrl();
    } else {
      SessionStorage.saveServerUrl(origin);
    }
  }

  static void resetServerUrl() {
    SessionStorage.clearServerUrl();
  }

  static bool get hasCustomServerUrl {
    final saved = SessionStorage.loadServerUrl();
    return saved != null && saved.isNotEmpty;
  }

  /// Origin aktif tanpa akhiran `/api` (dipakai untuk request API dan perbaikan URL gambar/media)
  static String get serverOrigin {
    final saved = SessionStorage.loadServerUrl();
    if (saved != null && saved.isNotEmpty) {
      return normalizeOriginInput(saved);
    }
    if (_envApiUrl.isNotEmpty) {
      return normalizeOriginInput(_envApiUrl);
    }
    if (kIsWeb) {
      final host = Uri.base.host;
      if (host.isNotEmpty && host != 'localhost' && host != '127.0.0.1') {
        final scheme = Uri.base.scheme == 'https' ? 'https' : 'http';
        return Uri.base.hasPort && Uri.base.port != 80 && Uri.base.port != 443
            ? '$scheme://$host:$serverPort'
            : '$scheme://$host';
      }
      return 'http://127.0.0.1:$serverPort';
    }
    return defaultPublicOrigin;
  }

  static String get baseUrl => '$serverOrigin/api';

  /// Menyesuaikan URL foto/media dari server (misal 127.0.0.1:8081) ke origin aktif (HTTPS tunnel / LAN)
  static String? normalizeMediaUrl(String? rawUrl) {
    if (rawUrl == null) return null;
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.startsWith('/')) {
      return '$serverOrigin$trimmed';
    }
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme) return trimmed;
    final host = uri.host.toLowerCase();
    final isLocalOrigin =
        host == '127.0.0.1' ||
        host == 'localhost' ||
        host.startsWith('192.168.') ||
        host.startsWith('10.') ||
        host.endsWith('.trycloudflare.com');
    if (isLocalOrigin &&
        (uri.path.startsWith('/api/media') || uri.path.startsWith('/uploads'))) {
      final target = Uri.tryParse(serverOrigin);
      if (target != null && target.hasScheme && target.host.isNotEmpty) {
        return uri
            .replace(
              scheme: target.scheme,
              host: target.host,
              port: target.hasPort ? target.port : (target.scheme == 'https' ? 443 : 80),
            )
            .toString();
      }
    }
    return trimmed;
  }

  static String? authToken;

  // Minimal valid 1x1 PNG bytes untuk fallback upload bukti transfer
  static final Uint8List _samplePngBytes = Uint8List.fromList([
    0x89,
    0x50,
    0x4E,
    0x47,
    0x0D,
    0x0A,
    0x1A,
    0x0A,
    0x00,
    0x00,
    0x00,
    0x0D,
    0x49,
    0x48,
    0x44,
    0x52,
    0x00,
    0x00,
    0x00,
    0x01,
    0x00,
    0x00,
    0x00,
    0x01,
    0x08,
    0x02,
    0x00,
    0x00,
    0x00,
    0x90,
    0x77,
    0x53,
    0xDE,
    0x00,
    0x00,
    0x00,
    0x0C,
    0x49,
    0x44,
    0x41,
    0x54,
    0x08,
    0xD7,
    0x63,
    0xF8,
    0xCF,
    0xC0,
    0x00,
    0x00,
    0x03,
    0x01,
    0x01,
    0x00,
    0x18,
    0xDD,
    0x8D,
    0xB0,
    0x00,
    0x00,
    0x00,
    0x00,
    0x49,
    0x45,
    0x4E,
    0x44,
    0xAE,
    0x42,
    0x60,
    0x82,
  ]);

  static Map<String, String> _headers({bool json = true}) {
    final h = <String, String>{'Accept': 'application/json'};
    if (json) h['Content-Type'] = 'application/json';
    if (authToken != null && authToken!.isNotEmpty) {
      h['Authorization'] = 'Bearer $authToken';
    }
    return h;
  }

  static void logout() {
    authToken = null;
  }

  static int parseInt(dynamic v, [int fallback = 0]) {
    if (v == null) return fallback;
    if (v is int) return v;
    if (v is double) return v.round();
    final s = v.toString().trim();
    return int.tryParse(s) ?? double.tryParse(s)?.round() ?? fallback;
  }

  static DateTime parseDate(dynamic v) {
    if (v == null) return DateTime.now();
    final parsed = DateTime.tryParse(v.toString().trim());
    return parsed ?? DateTime.now();
  }

  static String formatSqlDate(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  static Map<String, dynamic> _decode(http.Response res) {
    try {
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {}
    return {
      'success': false,
      'message': 'Respons server tidak valid (HTTP ${res.statusCode})',
    };
  }

  static KamarModel _parseKamar(Map<String, dynamic> item) {
    final rawStatus =
        (item['status_efektif'] ??
                item['status_kamar'] ??
                item['status'] ??
                'kosong')
            .toString()
            .toLowerCase()
            .trim();
    final sisa = parseInt(item['sisa_unit'], 0);
    final statusNormal =
        (rawStatus == 'penuh' || rawStatus == 'terisi' || sisa <= 0)
        ? 'terisi'
        : 'kosong';

    String fasilitasStr = 'Kasur, Lemari, WiFi';
    final rawFas = item['fasilitas'];
    if (rawFas is List) {
      final joined = rawFas
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .join(', ');
      if (joined.isNotEmpty) fasilitasStr = joined;
    } else if (rawFas != null && rawFas.toString().trim().isNotEmpty) {
      fasilitasStr = rawFas.toString().trim();
    }

    return KamarModel(
      id: parseInt(item['id_kamar']),
      nomor: (item['nomor_kamar'] ?? '-').toString(),
      harga: parseInt(item['harga']),
      status: statusNormal,
      ukuran: (item['ukuran'] ?? '-').toString(),
      lantai: 'Lantai 1',
      sisaUnit: sisa,
      fasilitas: fasilitasStr,
      fotoUrl: item['foto_url']?.toString(),
    );
  }

  static PendaftaranModel _parsePendaftaranPenyewa(
    Map<String, dynamic> item,
    String username,
  ) {
    final kamar = KamarModel(
      id: parseInt(item['id_kamar']),
      nomor: (item['nomor_kamar'] ?? '-').toString(),
      harga: parseInt(item['harga']),
      status: item['disetujui'] == true ? 'terisi' : 'kosong',
      ukuran: (item['ukuran'] ?? '-').toString(),
      lantai: 'Lantai 1',
      sisaUnit: item['disetujui'] == true ? 0 : 1,
      fasilitas: (item['fasilitas'] ?? '').toString().trim().isNotEmpty
          ? item['fasilitas'].toString()
          : 'Kasur, Lemari, WiFi',
      fotoUrl: item['foto_url']?.toString(),
    );

    final rawPay = (item['pembayaran'] as List?) ?? [];
    final pembayaranList = rawPay.map((b) {
      final bm = Map<String, dynamic>.from(b as Map);
      return RiwayatPembayaranModel(
        idPembayaran: parseInt(bm['id_pembayaran']),
        idPendaftaran: parseInt(item['id_pendaftaran']),
        tglBayar: parseDate(bm['tgl_bayar']),
        jumlahBayar: parseInt(bm['jumlah_bayar']),
        buktiTransfer: (bm['bukti_transfer'] ?? bm['bukti_url'] ?? 'bukti.jpg')
            .toString(),
        statusBayar: (bm['status_bayar'] ?? 'Pending').toString(),
      );
    }).toList();

    return PendaftaranModel(
      idPendaftaran: parseInt(item['id_pendaftaran']),
      username: username,
      noReferensi: (item['no_referensi'] ?? '-').toString(),
      namaPenyewa: (item['nama'] ?? '-').toString(),
      telepon: (item['telepon'] ?? '-').toString(),
      email: (item['email'] ?? '').toString(),
      kamar: kamar,
      tanggalMasuk: parseDate(item['tanggal_masuk']),
      tanggalBerakhir: parseDate(item['tanggal_berakhir']),
      durasiSewa: parseInt(item['durasi_sewa'], 1),
      statusPendaftaran: (item['status_pendaftaran'] ?? 'pending')
          .toString()
          .toLowerCase(),
      riwayatPembayaran: pembayaranList,
    );
  }

  // ==================== 1. AUTH ====================

  static Future<ApiResult<UserAccount>> login({
    required String username,
    required String password,
    required String role,
  }) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: _headers(),
        body: jsonEncode({
          'username': username,
          'password': password,
          'role': role == 'admin' ? 'pemilik' : 'penyewa',
        }),
      );
      final body = _decode(res);
      if (body['success'] == true && body['data'] is Map) {
        final data = Map<String, dynamic>.from(body['data'] as Map);
        final token = (data['token'] ?? '').toString();
        final u = Map<String, dynamic>.from((data['user'] ?? {}) as Map);
        authToken = token;

        final apiRole = (u['role'] ?? role).toString().toLowerCase();
        final normalizedRole = (apiRole == 'pemilik' || apiRole == 'admin')
            ? 'admin'
            : 'penyewa';

        return ApiResult(
          success: true,
          message: (body['message'] ?? 'Login berhasil').toString(),
          data: UserAccount(
            id: (u['id'] ?? '').toString(),
            nama: (u['nama'] ?? username).toString(),
            username: (u['username'] ?? username).toString(),
            password: '',
            role: normalizedRole,
            token: token,
          ),
        );
      }
      return ApiResult(
        success: false,
        message: (body['message'] ?? 'Username atau Password salah').toString(),
      );
    } catch (e) {
      return ApiResult(
        success: false,
        message: 'Tidak dapat terhubung ke server Laragon ($baseUrl): $e',
      );
    }
  }

  static Future<ApiResult<UserAccount>> loginWithGoogle({
    required String email,
    required String nama,
  }) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/google-login'),
        headers: _headers(),
        body: jsonEncode({'email': email.trim(), 'nama': nama.trim()}),
      );
      final body = _decode(res);
      if (body['success'] == true && body['data'] is Map) {
        final data = Map<String, dynamic>.from(body['data'] as Map);
        final token = (data['token'] ?? '').toString();
        final u = Map<String, dynamic>.from((data['user'] ?? {}) as Map);
        authToken = token;

        return ApiResult(
          success: true,
          message: (body['message'] ?? 'Login Google berhasil').toString(),
          data: UserAccount(
            id: (u['id'] ?? '').toString(),
            nama: (u['nama'] ?? nama).toString(),
            username: (u['username'] ?? email.split('@').first).toString(),
            password: '',
            role: 'penyewa',
            token: token,
          ),
        );
      }
      return ApiResult(
        success: false,
        message: (body['message'] ?? 'Login Google gagal').toString(),
      );
    } catch (e) {
      return ApiResult(
        success: false,
        message: 'Tidak dapat terhubung ke server Laragon ($baseUrl): $e',
      );
    }
  }

  static Future<ApiResult<void>> register({
    required String nama,
    required String username,
    required String password,
  }) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: _headers(),
        body: jsonEncode({
          'nama_penyewa': nama,
          'username': username,
          'password': password,
        }),
      );
      final body = _decode(res);
      return ApiResult(
        success: body['success'] == true,
        message: (body['message'] ?? 'Registrasi gagal').toString(),
      );
    } catch (e) {
      return ApiResult(
        success: false,
        message: 'Tidak dapat terhubung ke server Laragon: $e',
      );
    }
  }

  // ==================== 2. KAMAR (PUBLIK) ====================

  static Future<List<KamarModel>> getDaftarKamar() async {
    final res = await http.get(
      Uri.parse('$baseUrl/kamar'),
      headers: _headers(json: false),
    );
    final body = _decode(res);
    if (res.statusCode == 200 &&
        body['success'] == true &&
        body['data'] is List) {
      return (body['data'] as List)
          .map((e) => _parseKamar(Map<String, dynamic>.from(e as Map)))
          .toList();
    }
    throw Exception(body['message'] ?? 'Gagal memuat data kamar dari Laragon');
  }

  // ==================== 3. PENYEWA ====================

  static Future<List<PendaftaranModel>> getPendaftaranPenyewa(
    String username,
  ) async {
    final res = await http.get(
      Uri.parse('$baseUrl/penyewa/pendaftaran'),
      headers: _headers(json: false),
    );
    final body = _decode(res);
    if (res.statusCode == 200 &&
        body['success'] == true &&
        body['data'] is List) {
      return (body['data'] as List)
          .map(
            (e) => _parsePendaftaranPenyewa(
              Map<String, dynamic>.from(e as Map),
              username,
            ),
          )
          .toList();
    }
    throw Exception(body['message'] ?? 'Gagal memuat data pendaftaran');
  }

  static Future<ApiResult<Map<String, dynamic>>> kirimPendaftaran({
    required int idKamar,
    required String nama,
    required String telepon,
    required String email,
    required String tanggalMasuk,
    required int durasiSewa,
  }) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/penyewa/pendaftaran'),
        headers: _headers(),
        body: jsonEncode({
          'id_kamar': idKamar,
          'nama': nama,
          'telepon': telepon,
          'email': email,
          'tanggal_masuk': tanggalMasuk,
          'durasi_sewa': durasiSewa,
        }),
      );
      final body = _decode(res);
      return ApiResult(
        success: body['success'] == true,
        message: (body['message'] ?? 'Gagal menyimpan pendaftaran').toString(),
        data: body['data'] is Map
            ? Map<String, dynamic>.from(body['data'] as Map)
            : null,
      );
    } catch (e) {
      return ApiResult(
        success: false,
        message: 'Gagal terhubung ke server Laragon: $e',
      );
    }
  }

  static Future<ApiResult<String>> kirimPembayaran({
    required int idPendaftaran,
    required String fileName,
    Uint8List? fileBytes,
  }) async {
    try {
      final req = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/penyewa/pembayaran'),
      );
      req.headers.addAll(_headers(json: false));
      req.fields['id_pendaftaran'] = idPendaftaran.toString();

      final safeName =
          fileName.endsWith('.png') ||
              fileName.endsWith('.jpg') ||
              fileName.endsWith('.jpeg') ||
              fileName.endsWith('.pdf')
          ? fileName
          : '$fileName.png';
      req.files.add(
        http.MultipartFile.fromBytes(
          'bukti_transfer',
          fileBytes ?? _samplePngBytes,
          filename: safeName,
        ),
      );

      final streamed = await req.send();
      final res = await http.Response.fromStream(streamed);
      final body = _decode(res);
      final trx = body['data'] is Map
          ? (body['data']['nomor_trx'] ?? '').toString()
          : '';
      return ApiResult(
        success: body['success'] == true,
        message: (body['message'] ?? 'Gagal mengirim bukti pembayaran')
            .toString(),
        data: trx,
      );
    } catch (e) {
      return ApiResult(
        success: false,
        message: 'Gagal mengunggah bukti pembayaran: $e',
      );
    }
  }

  static Future<ApiResult<void>> perpanjangSewa({
    required int idPendaftaran,
    required int durasiSewa,
    required String fileName,
    Uint8List? fileBytes,
  }) async {
    try {
      final req = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/penyewa/perpanjang'),
      );
      req.headers.addAll(_headers(json: false));
      req.fields['id_pendaftaran'] = idPendaftaran.toString();
      req.fields['durasi_sewa'] = durasiSewa.toString();

      final safeName =
          fileName.endsWith('.png') ||
              fileName.endsWith('.jpg') ||
              fileName.endsWith('.jpeg') ||
              fileName.endsWith('.pdf')
          ? fileName
          : '$fileName.png';
      req.files.add(
        http.MultipartFile.fromBytes(
          'bukti_transfer',
          fileBytes ?? _samplePngBytes,
          filename: safeName,
        ),
      );

      final streamed = await req.send();
      final res = await http.Response.fromStream(streamed);
      final body = _decode(res);
      return ApiResult(
        success: body['success'] == true,
        message: (body['message'] ?? 'Gagal mengirim perpanjangan').toString(),
      );
    } catch (e) {
      return ApiResult(
        success: false,
        message: 'Gagal terhubung ke server Laragon: $e',
      );
    }
  }

  static Future<ApiResult<void>> updateProfilPenyewa({
    required int idPendaftaran,
    required String nama,
    required String telepon,
    required String email,
  }) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/penyewa/profil'),
        headers: _headers(),
        body: jsonEncode({
          'id_pendaftaran': idPendaftaran,
          'nama': nama,
          'telepon': telepon,
          'email': email,
        }),
      );
      final body = _decode(res);
      return ApiResult(
        success: body['success'] == true,
        message: (body['message'] ?? 'Gagal memperbarui profil').toString(),
      );
    } catch (e) {
      return ApiResult(
        success: false,
        message: 'Gagal terhubung ke server Laragon: $e',
      );
    }
  }

  // ==================== 4. PEMILIK / ADMIN ====================

  static Future<ApiResult<PemilikDashboardData>> getPemilikDashboard({
    String range = '3-bulan',
  }) async {
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/pemilik/dashboard?range=$range'),
        headers: _headers(json: false),
      );
      final body = _decode(res);
      if (res.statusCode == 200 &&
          body['success'] == true &&
          body['data'] is Map) {
        final d = Map<String, dynamic>.from(body['data'] as Map);
        final grafikRaw = (d['grafik'] as List?) ?? [];
        return ApiResult(
          success: true,
          message: 'OK',
          data: PemilikDashboardData(
            sisaUnit: parseInt(d['sisa_unit']),
            kamarTerisi: parseInt(d['kamar_terisi']),
            menungguVerif: parseInt(d['menunggu_verif']),
            pendapatan: parseInt(d['pendapatan']),
            pendaftaranBaru: ((d['pendaftaran_baru'] as List?) ?? [])
                .map((e) => Map<String, dynamic>.from(e as Map))
                .toList(),
            pembayaranMenunggu: ((d['pembayaran_menunggu'] as List?) ?? [])
                .map((e) => Map<String, dynamic>.from(e as Map))
                .toList(),
            penyewaAktif: ((d['penyewa_aktif'] as List?) ?? [])
                .map((e) => Map<String, dynamic>.from(e as Map))
                .toList(),
            grafik: grafikRaw.map((g) {
              final gm = Map<String, dynamic>.from(g as Map);
              return GrafikBulananItem(
                bulan: (gm['bulan'] ?? '-').toString(),
                total: parseInt(gm['total']),
              );
            }).toList(),
          ),
        );
      }
      return ApiResult(
        success: false,
        message: (body['message'] ?? 'Gagal memuat dashboard pemilik')
            .toString(),
      );
    } catch (e) {
      return ApiResult(
        success: false,
        message: 'Gagal terhubung ke server Laragon: $e',
      );
    }
  }

  static Future<ApiResult<PemilikPenyewaData>> getPemilikPenyewa() async {
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/pemilik/penyewa'),
        headers: _headers(json: false),
      );
      final body = _decode(res);
      if (res.statusCode == 200 &&
          body['success'] == true &&
          body['data'] is Map) {
        final d = Map<String, dynamic>.from(body['data'] as Map);
        final st = Map<String, dynamic>.from((d['statistik'] ?? {}) as Map);
        return ApiResult(
          success: true,
          message: 'OK',
          data: PemilikPenyewaData(
            statistik: {
              'aktif': parseInt(st['aktif']),
              'menunggu': parseInt(st['menunggu']),
              'selesai': parseInt(st['selesai']),
              'semua': parseInt(st['semua']),
            },
            pendaftaranBaru: ((d['pendaftaran_baru'] as List?) ?? [])
                .map((e) => Map<String, dynamic>.from(e as Map))
                .toList(),
            penyewaAktif: ((d['penyewa_aktif'] as List?) ?? [])
                .map((e) => Map<String, dynamic>.from(e as Map))
                .toList(),
            riwayat: ((d['riwayat'] as List?) ?? [])
                .map((e) => Map<String, dynamic>.from(e as Map))
                .toList(),
            kamarKosong: ((d['kamar_kosong'] as List?) ?? [])
                .map((e) => Map<String, dynamic>.from(e as Map))
                .toList(),
          ),
        );
      }
      return ApiResult(
        success: false,
        message: (body['message'] ?? 'Gagal memuat data penyewa').toString(),
      );
    } catch (e) {
      return ApiResult(
        success: false,
        message: 'Gagal terhubung ke server Laragon: $e',
      );
    }
  }

  static Future<ApiResult<void>> _postAction(
    String path, [
    Map<String, dynamic>? payload,
  ]) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/$path'),
        headers: _headers(),
        body: payload != null ? jsonEncode(payload) : null,
      );
      final body = _decode(res);
      return ApiResult(
        success: body['success'] == true,
        message: (body['message'] ?? 'Aksi gagal').toString(),
      );
    } catch (e) {
      return ApiResult(
        success: false,
        message: 'Gagal terhubung ke server Laragon: $e',
      );
    }
  }

  static Future<ApiResult<void>> setujuiPendaftaran(int id) =>
      _postAction('pemilik/pendaftaran/$id/setujui');

  static Future<ApiResult<void>> tolakPendaftaran(int id) =>
      _postAction('pemilik/pendaftaran/$id/tolak');

  static Future<ApiResult<void>> verifikasiPembayaran(int id) =>
      _postAction('pemilik/pembayaran/$id/verifikasi');

  static Future<ApiResult<void>> tolakPembayaran(int id) =>
      _postAction('pemilik/pembayaran/$id/tolak');

  static Future<ApiResult<void>> akhiriSewa(int id) =>
      _postAction('pemilik/sewa/$id/akhiri');

  static Future<ApiResult<void>> tambahPenyewaManual({
    required String nama,
    required String telepon,
    required String email,
    required int idKamar,
    required int durasiSewa,
    required String tanggalMulai,
  }) => _postAction('pemilik/penyewa', {
    'nama': nama,
    'telepon': telepon,
    'email': email,
    'id_kamar': idKamar,
    'durasi_sewa': durasiSewa,
    'tanggal_mulai': tanggalMulai,
  });

  static Future<ApiResult<void>> updatePenyewa({
    required int idPendaftaran,
    required String nama,
    required String telepon,
    required String email,
  }) => _postAction('pemilik/penyewa/$idPendaftaran', {
    'nama': nama,
    'telepon': telepon,
    'email': email,
  });

  static Future<ApiResult<List<KamarModel>>> getPemilikKamarList() async {
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/pemilik/kamar'),
        headers: _headers(json: false),
      );
      final body = _decode(res);
      if (res.statusCode == 200 &&
          body['success'] == true &&
          body['data'] is List) {
        final list = (body['data'] as List)
            .map((e) => _parseKamar(Map<String, dynamic>.from(e as Map)))
            .toList();
        return ApiResult(success: true, message: 'OK', data: list);
      }
      return ApiResult(
        success: false,
        message: (body['message'] ?? 'Gagal memuat daftar kamar').toString(),
      );
    } catch (e) {
      return ApiResult(
        success: false,
        message: 'Gagal terhubung ke server Laragon: $e',
      );
    }
  }

  static Future<ApiResult<void>> tambahKamar({
    required String nomorKamar,
    required String ukuran,
    required int harga,
    required int sisaUnit,
    required String fasilitas,
    required String statusKamar,
    String? fotoFileName,
    Uint8List? fotoBytes,
  }) async {
    if (fotoBytes == null || fotoFileName == null) {
      return _postAction('pemilik/kamar', {
        'nomor_kamar': nomorKamar,
        'ukuran': ukuran,
        'harga': harga,
        'sisa_unit': sisaUnit,
        'fasilitas': fasilitas,
        'status_kamar': statusKamar,
      });
    }
    return _postKamarMultipart(
      path: 'pemilik/kamar',
      nomorKamar: nomorKamar,
      ukuran: ukuran,
      harga: harga,
      sisaUnit: sisaUnit,
      fasilitas: fasilitas,
      statusKamar: statusKamar,
      fotoFileName: fotoFileName,
      fotoBytes: fotoBytes,
    );
  }

  static Future<ApiResult<void>> updateKamar({
    required int idKamar,
    required String nomorKamar,
    required String ukuran,
    required int harga,
    required int sisaUnit,
    required String fasilitas,
    required String statusKamar,
    String? fotoFileName,
    Uint8List? fotoBytes,
  }) async {
    if (fotoBytes == null || fotoFileName == null) {
      return _postAction('pemilik/kamar/$idKamar', {
        'nomor_kamar': nomorKamar,
        'ukuran': ukuran,
        'harga': harga,
        'sisa_unit': sisaUnit,
        'fasilitas': fasilitas,
        'status_kamar': statusKamar,
      });
    }
    return _postKamarMultipart(
      path: 'pemilik/kamar/$idKamar',
      nomorKamar: nomorKamar,
      ukuran: ukuran,
      harga: harga,
      sisaUnit: sisaUnit,
      fasilitas: fasilitas,
      statusKamar: statusKamar,
      fotoFileName: fotoFileName,
      fotoBytes: fotoBytes,
    );
  }

  static Future<ApiResult<void>> _postKamarMultipart({
    required String path,
    required String nomorKamar,
    required String ukuran,
    required int harga,
    required int sisaUnit,
    required String fasilitas,
    required String statusKamar,
    required String fotoFileName,
    required Uint8List fotoBytes,
  }) async {
    try {
      final req = http.MultipartRequest('POST', Uri.parse('$baseUrl/$path'));
      req.headers.addAll(_headers(json: false));
      req.fields['nomor_kamar'] = nomorKamar;
      req.fields['ukuran'] = ukuran;
      req.fields['harga'] = harga.toString();
      req.fields['sisa_unit'] = sisaUnit.toString();
      req.fields['fasilitas'] = fasilitas;
      req.fields['status_kamar'] = statusKamar;
      req.files.add(
        http.MultipartFile.fromBytes('foto', fotoBytes, filename: fotoFileName),
      );
      final streamed = await req.send();
      final res = await http.Response.fromStream(streamed);
      final body = _decode(res);
      return ApiResult(
        success: body['success'] == true,
        message: (body['message'] ?? 'Gagal menyimpan kamar').toString(),
      );
    } catch (e) {
      return ApiResult(
        success: false,
        message: 'Gagal mengunggah foto kamar: $e',
      );
    }
  }

  static Future<ApiResult<void>> hapusKamar(int idKamar) =>
      _postAction('pemilik/kamar/$idKamar/hapus');

  // ==================== 5. BANNER / GALERI KOST ====================

  static Future<List<BannerFotoModel>> getBanners() async {
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/banner'),
        headers: _headers(json: false),
      );
      final body = _decode(res);
      if (res.statusCode == 200 &&
          body['success'] == true &&
          body['data'] is List) {
        return (body['data'] as List)
            .map((e) {
              final m = Map<String, dynamic>.from(e as Map);
              return BannerFotoModel(
                idBanner: parseInt(m['id_banner']),
                judul: (m['judul'] ?? 'Hanna Kost Pontianak').toString(),
                subjudul:
                    (m['subjudul'] ?? 'Gg. Usaha Maju 9b, Pontianak Selatan')
                        .toString(),
                fotoUrl: (m['foto_url'] ?? '').toString(),
              );
            })
            .where((b) => b.fotoUrl.isNotEmpty)
            .toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<ApiResult<void>> tambahBanner({
    required String fileName,
    required Uint8List fileBytes,
    String judul = 'Hanna Kost Pontianak',
    String subjudul = 'Gg. Usaha Maju 9b, Pontianak Selatan',
  }) async {
    try {
      final req = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/pemilik/banner'),
      );
      req.headers.addAll(_headers(json: false));
      req.fields['judul'] = judul;
      req.fields['subjudul'] = subjudul;
      req.files.add(
        http.MultipartFile.fromBytes('foto', fileBytes, filename: fileName),
      );
      final streamed = await req.send();
      final res = await http.Response.fromStream(streamed);
      final body = _decode(res);
      return ApiResult(
        success: body['success'] == true,
        message: (body['message'] ?? 'Gagal mengunggah foto banner').toString(),
      );
    } catch (e) {
      return ApiResult(
        success: false,
        message: 'Gagal mengunggah foto banner: $e',
      );
    }
  }

  static Future<ApiResult<void>> hapusBanner(int idBanner) =>
      _postAction('pemilik/banner/$idBanner/hapus');

  // ==================== 6. RIWAYAT & PETA LOKASI KOST ====================

  static Future<ApiResult<void>> hapusRiwayatPenyewa(int idPendaftaran) =>
      _postAction('pemilik/pendaftaran/$idPendaftaran/hapus');

  static Future<ApiResult<void>> bersihkanRiwayatDitolak() =>
      _postAction('pemilik/riwayat/bersihkan-ditolak');

  static Future<PetaLokasiData> getPetaLokasi() async {
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/peta'),
        headers: _headers(json: false),
      );
      final body = _decode(res);
      if (res.statusCode == 200 &&
          body['success'] == true &&
          body['data'] is Map) {
        final m = Map<String, dynamic>.from(body['data'] as Map);
        final rawUrl = (m['foto_url'] ?? '').toString().trim();
        return PetaLokasiData(
          fotoUrl: rawUrl.isNotEmpty ? rawUrl : null,
          alamat: (m['alamat'] ?? 'Gg. Usaha Maju 9b, Pontianak Selatan')
              .toString(),
          linkMaps: (m['link_maps'] ?? '').toString(),
          embedUrl: (m['embed_url'] ?? '').toString(),
        );
      }
    } catch (_) {}
    return const PetaLokasiData();
  }

  static Future<ApiResult<PetaLokasiData>> simpanPetaLokasi({
    required String alamat,
    required String linkMaps,
  }) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/pemilik/peta'),
        headers: _headers(),
        body: jsonEncode({
          'alamat': alamat.trim(),
          'link_maps': linkMaps.trim(),
        }),
      );
      final body = _decode(res);
      PetaLokasiData? data;
      if (body['data'] is Map) {
        final m = Map<String, dynamic>.from(body['data'] as Map);
        data = PetaLokasiData(
          fotoUrl: null,
          alamat: (m['alamat'] ?? alamat).toString(),
          linkMaps: (m['link_maps'] ?? linkMaps).toString(),
          embedUrl: (m['embed_url'] ?? '').toString(),
        );
      }
      return ApiResult(
        success: body['success'] == true,
        message: (body['message'] ?? 'Gagal menyimpan link Google Maps')
            .toString(),
        data: data,
      );
    } catch (e) {
      return ApiResult(
        success: false,
        message: 'Gagal menyimpan link Google Maps: $e',
      );
    }
  }

  static Future<ApiResult<void>> hapusPetaLokasi() =>
      _postAction('pemilik/peta/hapus');

  // ==================== 7. PENGUMUMAN & KELUHAN ====================

  static Future<List<PengumumanModel>> getPengumuman() async {
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/pengumuman'),
        headers: _headers(json: false),
      );
      final body = _decode(res);
      if (res.statusCode == 200 &&
          body['success'] == true &&
          body['data'] is List) {
        return (body['data'] as List).map((e) {
          final m = Map<String, dynamic>.from(e as Map);
          return PengumumanModel(
            id: parseInt(m['id_pengumuman']),
            judul: (m['judul'] ?? '').toString(),
            isi: (m['isi'] ?? '').toString(),
            kategori: (m['kategori'] ?? 'info').toString(),
            createdAt: (m['created_at'] ?? '').toString(),
          );
        }).toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<ApiResult<void>> tambahPengumuman({
    required String judul,
    required String isi,
    String kategori = 'info',
  }) => _postAction('pemilik/pengumuman', {
    'judul': judul.trim(),
    'isi': isi.trim(),
    'kategori': kategori,
  });

  static Future<ApiResult<void>> hapusPengumuman(int id) =>
      _postAction('pemilik/pengumuman/$id/hapus');

  static KeluhanModel _parseKeluhan(Map<String, dynamic> m) {
    final rawFoto = (m['foto_url'] ?? '').toString().trim();
    return KeluhanModel(
      id: parseInt(m['id_keluhan']),
      namaPenyewa: (m['nama_penyewa'] ?? '-').toString(),
      nomorKamar: (m['nomor_kamar'] ?? '-').toString(),
      kategori: (m['kategori'] ?? 'Fasilitas').toString(),
      judul: (m['judul'] ?? '').toString(),
      deskripsi: (m['deskripsi'] ?? '').toString(),
      fotoUrl: rawFoto.isNotEmpty ? rawFoto : null,
      status: (m['status_keluhan'] ?? 'menunggu').toString().toLowerCase(),
      tanggapanAdmin: (m['tanggapan_admin'] ?? '').toString(),
      createdAt: (m['created_at'] ?? '').toString(),
    );
  }

  static Future<List<KeluhanModel>> getKeluhanPenyewa() async {
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/penyewa/keluhan'),
        headers: _headers(json: false),
      );
      final body = _decode(res);
      if (res.statusCode == 200 &&
          body['success'] == true &&
          body['data'] is List) {
        return (body['data'] as List)
            .map((e) => _parseKeluhan(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<ApiResult<void>> kirimKeluhan({
    required String judul,
    required String deskripsi,
    required String kategori,
    String? fotoFileName,
    Uint8List? fotoBytes,
  }) async {
    try {
      final req = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/penyewa/keluhan'),
      );
      req.headers.addAll(_headers(json: false));
      req.fields['judul'] = judul.trim();
      req.fields['deskripsi'] = deskripsi.trim();
      req.fields['kategori'] = kategori.trim();
      if (fotoFileName != null && fotoBytes != null && fotoBytes.isNotEmpty) {
        req.files.add(
          http.MultipartFile.fromBytes(
            'foto',
            fotoBytes,
            filename: fotoFileName,
          ),
        );
      }
      final streamed = await req.send();
      final res = await http.Response.fromStream(streamed);
      final body = _decode(res);
      return ApiResult(
        success: body['success'] == true,
        message: (body['message'] ?? 'Gagal mengirim laporan keluhan')
            .toString(),
      );
    } catch (e) {
      return ApiResult(success: false, message: 'Gagal mengirim keluhan: $e');
    }
  }

  static Future<List<KeluhanModel>> getKeluhanPemilik() async {
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/pemilik/keluhan'),
        headers: _headers(json: false),
      );
      final body = _decode(res);
      if (res.statusCode == 200 &&
          body['success'] == true &&
          body['data'] is List) {
        return (body['data'] as List)
            .map((e) => _parseKeluhan(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<ApiResult<void>> updateStatusKeluhan({
    required int idKeluhan,
    required String status,
    String tanggapanAdmin = '',
  }) => _postAction('pemilik/keluhan/$idKeluhan/status', {
    'status_keluhan': status,
    'tanggapan_admin': tanggapanAdmin.trim(),
  });

  static Future<ApiResult<Map<String, dynamic>>> getPemilikLaporan({
    required String periode,
    required String tanggal,
    required String bulan,
  }) async {
    try {
      final query = periode == 'harian'
          ? 'periode=harian&tanggal=$tanggal'
          : 'periode=bulanan&bulan=$bulan';
      final res = await http.get(
        Uri.parse('$baseUrl/pemilik/laporan?$query'),
        headers: _headers(json: false),
      );
      final body = _decode(res);
      if (res.statusCode == 200 &&
          body['success'] == true &&
          body['data'] is Map) {
        return ApiResult(
          success: true,
          message: 'OK',
          data: Map<String, dynamic>.from(body['data'] as Map),
        );
      }
      return ApiResult(
        success: false,
        message: (body['message'] ?? 'Gagal memuat laporan').toString(),
      );
    } catch (e) {
      return ApiResult(
        success: false,
        message: 'Gagal terhubung ke server Laragon: $e',
      );
    }
  }
}
