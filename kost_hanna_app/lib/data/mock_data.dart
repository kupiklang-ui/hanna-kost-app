class UserAccount {
  final String id;
  final String nama;
  final String username;
  final String password;
  final String role;
  final String token;

  UserAccount({
    this.id = '',
    required this.nama,
    required this.username,
    required this.password,
    required this.role,
    this.token = '',
  });
}

final List<UserAccount> registeredUsers = [
  UserAccount(
    nama: 'Aditya',
    username: 'aditya',
    password: '123',
    role: 'penyewa',
  ),
  UserAccount(
    nama: 'Budi Santoso',
    username: 'budi',
    password: '123',
    role: 'penyewa',
  ),
  UserAccount(
    nama: 'Siti Rahma',
    username: 'siti',
    password: '123',
    role: 'penyewa',
  ),
  UserAccount(
    nama: 'Administrator',
    username: 'admin',
    password: '123',
    role: 'admin',
  ),
];

class KamarModel {
  final int id;
  String nomor;
  int harga;
  String status; // 'kosong' atau 'terisi'
  String ukuran;
  String lantai;
  int sisaUnit;
  String fasilitas;
  String? fotoUrl;

  KamarModel({
    required this.id,
    required this.nomor,
    required this.harga,
    required this.status,
    required this.ukuran,
    required this.lantai,
    required this.sisaUnit,
    required this.fasilitas,
    this.fotoUrl,
  });
}

class BannerFotoModel {
  final int idBanner;
  final String judul;
  final String subjudul;
  final String fotoUrl;

  BannerFotoModel({
    required this.idBanner,
    required this.judul,
    required this.subjudul,
    required this.fotoUrl,
  });
}

final List<KamarModel> daftarKamarList = [
  KamarModel(
    id: 1,
    nomor: '101',
    harga: 850000,
    status: 'kosong',
    ukuran: '3 x 4 m',
    lantai: 'Lantai 1',
    sisaUnit: 1,
    fasilitas:
        'Kasur Springbed, Lemari Pakaian, Meja Belajar, AC, WiFi Cepat, Kamar Mandi Dalam',
  ),
  KamarModel(
    id: 2,
    nomor: '102',
    harga: 850000,
    status: 'terisi',
    ukuran: '3 x 4 m',
    lantai: 'Lantai 1',
    sisaUnit: 0,
    fasilitas:
        'Kasur Springbed, Lemari Pakaian, Meja Belajar, AC, WiFi Cepat, Kamar Mandi Dalam',
  ),
  KamarModel(
    id: 3,
    nomor: '103',
    harga: 900000,
    status: 'terisi',
    ukuran: '3.5 x 4 m',
    lantai: 'Lantai 1',
    sisaUnit: 0,
    fasilitas:
        'Kasur Springbed, Lemari Pakaian, Meja & Kursi, AC, WiFi Cepat, Kamar Mandi Dalam',
  ),
  KamarModel(
    id: 4,
    nomor: '104',
    harga: 900000,
    status: 'kosong',
    ukuran: 'VIP',
    lantai: 'Lantai 1',
    sisaUnit: 1,
    fasilitas:
        'Kasur Queen, Lemari Besar, Meja Kerja, AC, WiFi Cepat, Kamar Mandi Dalam, Water Heater',
  ),
  KamarModel(
    id: 5,
    nomor: '201',
    harga: 1100000,
    status: 'kosong',
    ukuran: '4 x 4 m',
    lantai: 'Lantai 2',
    sisaUnit: 1,
    fasilitas:
        'Kasur Queen, Lemari, Meja Belajar, AC, WiFi Cepat, Kamar Mandi Dalam, Balkon',
  ),
  KamarModel(
    id: 6,
    nomor: '202',
    harga: 1100000,
    status: 'kosong',
    ukuran: '4 x 4 m',
    lantai: 'Lantai 2',
    sisaUnit: 1,
    fasilitas:
        'Kasur Queen, Lemari, Meja Belajar, AC, WiFi Cepat, Kamar Mandi Dalam, Balkon',
  ),
  KamarModel(
    id: 7,
    nomor: '203',
    harga: 1200000,
    status: 'terisi',
    ukuran: '4 x 4.5 m',
    lantai: 'Lantai 2',
    sisaUnit: 0,
    fasilitas:
        'Kasur King, Lemari 2 Pintu, Meja Kerja, AC, WiFi Cepat, Kamar Mandi Dalam',
  ),
  KamarModel(
    id: 8,
    nomor: '204',
    harga: 1200000,
    status: 'kosong',
    ukuran: '4 x 4.5 m',
    lantai: 'Lantai 2',
    sisaUnit: 1,
    fasilitas:
        'Kasur King, Lemari 2 Pintu, Meja Kerja, AC, WiFi Cepat, Kamar Mandi Dalam',
  ),
];

class RiwayatPembayaranModel {
  final int idPembayaran;
  final int idPendaftaran;
  final String noTransaksi;
  DateTime tglBayar;
  final int jumlahBayar;
  final String buktiTransfer;
  final String catatan;
  String statusBayar; // 'Lunas', 'Pending', 'Pending Perpanjangan', 'Ditolak'

  RiwayatPembayaranModel({
    int? idPembayaran,
    this.idPendaftaran = 0,
    String? noTransaksi,
    required this.tglBayar,
    required this.jumlahBayar,
    this.buktiTransfer = 'bukti_transfer.jpg',
    this.catatan = '',
    required this.statusBayar,
  })  : idPembayaran = idPembayaran ?? _nextPembayaranId++,
        noTransaksi = noTransaksi ??
            'HK-PAY-${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}';
}

int _nextPembayaranId = 500;
int _nextKamarId = 100;

class PendaftaranModel {
  final int idPendaftaran;
  final String username;
  final String noReferensi;
  String namaPenyewa;
  String telepon;
  String email;
  final KamarModel kamar;
  final DateTime tanggalMasuk;
  DateTime tanggalBerakhir;
  int durasiSewa;
  String statusPendaftaran; // 'disetujui', 'pending', 'ditolak', 'selesai'
  final DateTime createdAt;
  final List<RiwayatPembayaranModel> riwayatPembayaran;

  PendaftaranModel({
    required this.idPendaftaran,
    required this.username,
    required this.noReferensi,
    required this.namaPenyewa,
    required this.telepon,
    required this.email,
    required this.kamar,
    required this.tanggalMasuk,
    required this.tanggalBerakhir,
    required this.durasiSewa,
    required this.statusPendaftaran,
    DateTime? createdAt,
    required this.riwayatPembayaran,
  }) : createdAt = createdAt ?? DateTime.now();
}

final List<PendaftaranModel> daftarPendaftaranList = [
  PendaftaranModel(
    idPendaftaran: 101,
    username: 'aditya',
    noReferensi: 'HK-2026-0101',
    namaPenyewa: 'Aditya',
    telepon: '0812-3456-7890',
    email: 'aditya@email.com',
    kamar: daftarKamarList[1], // Kamar 102
    tanggalMasuk: DateTime.now().subtract(const Duration(days: 29)),
    tanggalBerakhir: DateTime.now().add(const Duration(days: 1)),
    durasiSewa: 1,
    statusPendaftaran: 'disetujui',
    createdAt: DateTime.now().subtract(const Duration(days: 29)),
    riwayatPembayaran: [
      RiwayatPembayaranModel(
        idPembayaran: 1,
        idPendaftaran: 101,
        noTransaksi: 'HK-PAY-2026001',
        tglBayar: DateTime.now().subtract(const Duration(days: 10)),
        jumlahBayar: 850000,
        buktiTransfer: 'bukti_aditya_102.jpg',
        catatan: 'Transfer BCA m-banking',
        statusBayar: 'Lunas',
      ),
    ],
  ),
  PendaftaranModel(
    idPendaftaran: 102,
    username: 'budi',
    noReferensi: 'HK-2026-0102',
    namaPenyewa: 'Budi Santoso',
    telepon: '0852-4511-2233',
    email: 'budi@email.com',
    kamar: daftarKamarList[2], // Kamar 103
    tanggalMasuk: DateTime.now().subtract(const Duration(days: 45)),
    tanggalBerakhir: DateTime.now().add(const Duration(days: 45)),
    durasiSewa: 3,
    statusPendaftaran: 'disetujui',
    createdAt: DateTime.now().subtract(const Duration(days: 45)),
    riwayatPembayaran: [
      RiwayatPembayaranModel(
        idPembayaran: 2,
        idPendaftaran: 102,
        noTransaksi: 'HK-PAY-2026002',
        tglBayar: DateTime.now().subtract(const Duration(days: 45)),
        jumlahBayar: 2700000,
        buktiTransfer: 'bukti_budi_103.jpg',
        catatan: 'Bayar 3 bulan langsung',
        statusBayar: 'Lunas',
      ),
    ],
  ),
  PendaftaranModel(
    idPendaftaran: 103,
    username: 'siti',
    noReferensi: 'HK-2026-0103',
    namaPenyewa: 'Siti Rahma',
    telepon: '0813-9876-5432',
    email: 'siti.rahma@email.com',
    kamar: daftarKamarList[0], // Kamar 101
    tanggalMasuk: DateTime.now().add(const Duration(days: 2)),
    tanggalBerakhir: DateTime.now().add(const Duration(days: 32)),
    durasiSewa: 1,
    statusPendaftaran: 'pending',
    createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    riwayatPembayaran: [
      RiwayatPembayaranModel(
        idPembayaran: 3,
        idPendaftaran: 103,
        noTransaksi: 'HK-PAY-2026003',
        tglBayar: DateTime.now(),
        jumlahBayar: 850000,
        buktiTransfer: 'bukti_siti_101.png',
        catatan: 'Transfer via Livin Mandiri ke BCA',
        statusBayar: 'Pending',
      ),
    ],
  ),
];

class PembayaranVerifikasiItem {
  final PendaftaranModel pendaftaran;
  final RiwayatPembayaranModel pembayaran;

  PembayaranVerifikasiItem({
    required this.pendaftaran,
    required this.pembayaran,
  });

  bool get isPerpanjangan =>
      pembayaran.statusBayar.toLowerCase().trim() == 'pending perpanjangan';

  String get jenisLabel =>
      isPerpanjangan ? 'Perpanjangan Sewa' : 'Pembayaran Awal';
}

class GrafikBulananItem {
  final String bulan;
  final int total;

  GrafikBulananItem({required this.bulan, required this.total});
}

class LaporanDataModel {
  final int totalPendapatan;
  final int penyewaAktif;
  final int penyewaBerakhir;
  final int kamarTerisi;
  final int kamarKosong;
  final List<PendaftaranModel> selesaiSewa;

  LaporanDataModel({
    required this.totalPendapatan,
    required this.penyewaAktif,
    required this.penyewaBerakhir,
    required this.kamarTerisi,
    required this.kamarKosong,
    required this.selesaiSewa,
  });
}

/// Helper logika bisnis terpadu antara Penyewa & Panel Pemilik
/// (Mengikuti logika PemilikModel.php dari proyek CodeIgniter 4)
class KostDataService {
  static const List<String> _approvedStatuses = [
    'disetujui',
    'approved',
    'aktif',
    'active',
    'diterima',
    'sudah disetujui',
  ];

  static const List<String> _pendingStatuses = [
    'pending',
    'menunggu',
    'menunggu verifikasi',
    'menunggu_verifikasi',
    'pengajuan',
    'diproses',
  ];

  static const List<String> _paidStatuses = [
    'lunas',
    'paid',
    'sudah dibayar',
    'dibayar',
    'settled',
    'complete',
    'terverifikasi',
    'verified',
  ];

  static const List<String> _pendingPayStatuses = [
    'pending',
    'pending perpanjangan',
    'menunggu',
    'menunggu verifikasi',
  ];

  static const List<String> _endedStatuses = [
    'selesai',
    'ditolak',
    'done',
    'rejected',
  ];

  static bool isApprovedStatus(String status) =>
      _approvedStatuses.contains(status.toLowerCase().trim());

  static bool isPendingStatus(String status) =>
      _pendingStatuses.contains(status.toLowerCase().trim());

  static bool isPaidStatus(String status) =>
      _paidStatuses.contains(status.toLowerCase().trim());

  static bool isPendingPayStatus(String status) =>
      _pendingPayStatuses.contains(status.toLowerCase().trim());

  static bool isEndedStatus(String status) =>
      _endedStatuses.contains(status.toLowerCase().trim());

  static bool isKamarOccupiedEffective(KamarModel k) {
    final st = k.status.toLowerCase().trim();
    if (st == 'terisi' || st == 'penuh' || k.sisaUnit <= 0) return true;
    return daftarPendaftaranList.any(
      (p) => p.kamar.id == k.id && isApprovedStatus(p.statusPendaftaran),
    );
  }

  static int getSisaUnit() {
    int total = 0;
    for (final k in daftarKamarList) {
      if (k.status.toLowerCase() == 'kosong' || k.sisaUnit > 0) {
        total += k.sisaUnit;
      }
    }
    return total;
  }

  static int getKamarTerisi() {
    return getPenyewaAktif().length;
  }

  static List<PendaftaranModel> getPendaftaranBaru() {
    return daftarPendaftaranList
        .where((p) => isPendingStatus(p.statusPendaftaran))
        .toList()
      ..sort((a, b) => b.idPendaftaran.compareTo(a.idPendaftaran));
  }

  static List<PembayaranVerifikasiItem> getPembayaranMenunggu() {
    final items = <PembayaranVerifikasiItem>[];
    for (final p in daftarPendaftaranList) {
      for (final pay in p.riwayatPembayaran) {
        if (isPendingPayStatus(pay.statusBayar)) {
          items.add(PembayaranVerifikasiItem(pendaftaran: p, pembayaran: pay));
        }
      }
    }
    items.sort(
        (a, b) => b.pembayaran.idPembayaran.compareTo(a.pembayaran.idPembayaran));
    return items;
  }

  static int getMenungguVerifikasi() {
    return getPendaftaranBaru().length + getPembayaranMenunggu().length;
  }

  static List<PendaftaranModel> getPenyewaAktif() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return daftarPendaftaranList.where((p) {
      if (!isApprovedStatus(p.statusPendaftaran)) return false;
      final end = DateTime(
        p.tanggalBerakhir.year,
        p.tanggalBerakhir.month,
        p.tanggalBerakhir.day,
      );
      return !end.isBefore(today);
    }).toList()
      ..sort((a, b) => b.tanggalMasuk.compareTo(a.tanggalMasuk));
  }

  static List<PendaftaranModel> getRiwayatPenyewa() {
    return daftarPendaftaranList
        .where((p) => isEndedStatus(p.statusPendaftaran))
        .toList()
      ..sort((a, b) => b.idPendaftaran.compareTo(a.idPendaftaran));
  }

  static List<KamarModel> getKamarKosong() {
    return daftarKamarList
        .where((k) => k.status.toLowerCase() == 'kosong' || k.sisaUnit > 0)
        .toList()
      ..sort((a, b) => a.nomor.compareTo(b.nomor));
  }

  static int getTotalBayarLunas(PendaftaranModel p) {
    int sum = 0;
    for (final pay in p.riwayatPembayaran) {
      if (isPaidStatus(pay.statusBayar)) {
        sum += pay.jumlahBayar;
      }
    }
    return sum;
  }

  static int getPendapatanBulanIni() {
    final now = DateTime.now();
    int total = 0;
    for (final p in daftarPendaftaranList) {
      if (isEndedStatus(p.statusPendaftaran)) continue;
      for (final pay in p.riwayatPembayaran) {
        if (isPaidStatus(pay.statusBayar) &&
            pay.tglBayar.year == now.year &&
            pay.tglBayar.month == now.month) {
          total += pay.jumlahBayar;
        }
      }
    }
    return total;
  }

  static List<GrafikBulananItem> getGrafikPendapatan(String range) {
    final months = switch (range.toLowerCase()) {
      '1-bulan' => 1,
      '1-tahun' || '12-bulan' => 12,
      _ => 3,
    };

    final now = DateTime.now();
    final hasil = <GrafikBulananItem>[];
    const namaBulan = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];

    for (int i = months - 1; i >= 0; i--) {
      final target = DateTime(now.year, now.month - i, 1);
      int sum = 0;
      for (final p in daftarPendaftaranList) {
        if (isEndedStatus(p.statusPendaftaran)) continue;
        for (final pay in p.riwayatPembayaran) {
          if (isPaidStatus(pay.statusBayar) &&
              pay.tglBayar.year == target.year &&
              pay.tglBayar.month == target.month) {
            sum += pay.jumlahBayar;
          }
        }
      }
      hasil.add(
        GrafikBulananItem(
          bulan: '${namaBulan[target.month]} ${target.year}',
          total: sum,
        ),
      );
    }

    return hasil;
  }

  static bool setujuiPendaftaran(int idPendaftaran) {
    final idx = daftarPendaftaranList
        .indexWhere((p) => p.idPendaftaran == idPendaftaran);
    if (idx == -1) return false;
    final p = daftarPendaftaranList[idx];
    p.statusPendaftaran = 'disetujui';
    p.kamar.status = 'terisi';
    p.kamar.sisaUnit = 0;
    return true;
  }

  static bool tolakPendaftaran(int idPendaftaran) {
    final idx = daftarPendaftaranList
        .indexWhere((p) => p.idPendaftaran == idPendaftaran);
    if (idx == -1) return false;
    final p = daftarPendaftaranList[idx];
    p.statusPendaftaran = 'ditolak';
    for (final pay in p.riwayatPembayaran) {
      if (isPendingPayStatus(pay.statusBayar)) {
        pay.statusBayar = 'Ditolak';
      }
    }
    p.kamar.status = 'kosong';
    p.kamar.sisaUnit = 1;
    return true;
  }

  static bool verifikasiPembayaran(int idPembayaran) {
    for (final p in daftarPendaftaranList) {
      for (final pay in p.riwayatPembayaran) {
        if (pay.idPembayaran == idPembayaran) {
          final isPerpanjangan =
              pay.statusBayar.toLowerCase().trim() == 'pending perpanjangan';
          pay.statusBayar = 'Lunas';
          pay.tglBayar = DateTime.now();

          if (isPerpanjangan) {
            final harga = p.kamar.harga;
            final tambahanBulan =
                harga > 0 ? (pay.jumlahBayar / harga).round().clamp(1, 24) : 1;
            p.durasiSewa += tambahanBulan;
            p.tanggalBerakhir = DateTime(
              p.tanggalMasuk.year,
              p.tanggalMasuk.month + p.durasiSewa,
              p.tanggalMasuk.day,
            );
          }
          return true;
        }
      }
    }
    return false;
  }

  static bool tolakPembayaran(int idPembayaran) {
    for (final p in daftarPendaftaranList) {
      for (final pay in p.riwayatPembayaran) {
        if (pay.idPembayaran == idPembayaran) {
          pay.statusBayar = 'Ditolak';
          return true;
        }
      }
    }
    return false;
  }

  static bool akhiriSewa(int idPendaftaran) {
    final idx = daftarPendaftaranList
        .indexWhere((p) => p.idPendaftaran == idPendaftaran);
    if (idx == -1) return false;
    final p = daftarPendaftaranList[idx];
    p.statusPendaftaran = 'selesai';
    p.kamar.status = 'kosong';
    p.kamar.sisaUnit = 1;
    return true;
  }

  static bool updatePenyewa(
    int idPendaftaran, {
    required String nama,
    required String telepon,
    required String email,
  }) {
    final idx = daftarPendaftaranList
        .indexWhere((p) => p.idPendaftaran == idPendaftaran);
    if (idx == -1) return false;
    final p = daftarPendaftaranList[idx];
    p.namaPenyewa = nama.trim();
    p.telepon = telepon.trim();
    p.email = email.trim();
    return true;
  }

  static KamarModel tambahKamar({
    required String nomor,
    required String ukuran,
    required int harga,
    required int sisaUnit,
    required String fasilitas,
    required String status,
    String lantai = 'Lantai 1',
  }) {
    final kamarBaru = KamarModel(
      id: _nextKamarId++,
      nomor: nomor.trim(),
      ukuran: ukuran.trim(),
      harga: harga,
      sisaUnit: sisaUnit,
      fasilitas: fasilitas.trim().isEmpty
          ? 'Kasur, Lemari, WiFi'
          : fasilitas.trim(),
      status: status,
      lantai: lantai,
    );
    daftarKamarList.add(kamarBaru);
    return kamarBaru;
  }

  static bool updateKamar(
    int idKamar, {
    required String nomor,
    required String ukuran,
    required int harga,
    required int sisaUnit,
    required String fasilitas,
    required String status,
  }) {
    final idx = daftarKamarList.indexWhere((k) => k.id == idKamar);
    if (idx == -1) return false;
    final k = daftarKamarList[idx];
    k.nomor = nomor.trim();
    k.ukuran = ukuran.trim();
    k.harga = harga;
    k.sisaUnit = sisaUnit;
    k.fasilitas = fasilitas.trim();
    k.status = status;
    return true;
  }

  static String? hapusKamar(int idKamar) {
    final hasActive = daftarPendaftaranList.any(
      (p) =>
          p.kamar.id == idKamar &&
          (isPendingStatus(p.statusPendaftaran) ||
              isApprovedStatus(p.statusPendaftaran)),
    );
    if (hasActive) {
      return 'Kamar ini masih terhubung dengan pendaftaran aktif, tidak bisa dihapus.';
    }
    daftarKamarList.removeWhere((k) => k.id == idKamar);
    return null;
  }

  static Map<String, int> getStatPenyewa() {
    final aktif = daftarPendaftaranList
        .where((p) => isApprovedStatus(p.statusPendaftaran))
        .length;
    final menunggu = daftarPendaftaranList
        .where((p) => isPendingStatus(p.statusPendaftaran))
        .length;
    final selesai = daftarPendaftaranList
        .where((p) => isEndedStatus(p.statusPendaftaran))
        .length;
    return {
      'aktif': aktif,
      'menunggu': menunggu,
      'selesai': selesai,
      'semua': daftarPendaftaranList.length,
    };
  }

  static bool tambahPenyewaManual({
    required String nama,
    required String telepon,
    required String email,
    required KamarModel kamar,
    required DateTime tanggalMulai,
    required int durasiSewa,
  }) {
    final now = DateTime.now();
    final tglBerakhir = DateTime(
      tanggalMulai.year,
      tanggalMulai.month + durasiSewa,
      tanggalMulai.day,
    );
    final noRef =
        'HK-${now.year % 100}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}${(now.millisecondsSinceEpoch % 9000) + 1000}';
    final username = nama.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '_');
    final idBaru = now.millisecondsSinceEpoch;

    daftarPendaftaranList.add(
      PendaftaranModel(
        idPendaftaran: idBaru,
        username: username,
        noReferensi: noRef,
        namaPenyewa: nama.trim(),
        telepon: telepon.trim(),
        email: email.trim().isEmpty ? '$username@email.com' : email.trim(),
        kamar: kamar,
        tanggalMasuk: tanggalMulai,
        tanggalBerakhir: tglBerakhir,
        durasiSewa: durasiSewa,
        statusPendaftaran: 'disetujui',
        riwayatPembayaran: [
          RiwayatPembayaranModel(
            idPendaftaran: idBaru,
            tglBayar: tanggalMulai,
            jumlahBayar: kamar.harga * durasiSewa,
            buktiTransfer: 'tunai_pemilik.jpg',
            catatan: 'Ditambahkan langsung oleh pemilik',
            statusBayar: 'Lunas',
          ),
        ],
      ),
    );
    kamar.status = 'terisi';
    kamar.sisaUnit = 0;
    return true;
  }

  static LaporanDataModel getLaporanData({
    required String periode,
    required DateTime selectedDate,
    required DateTime selectedMonth,
  }) {
    final isHarian = periode.toLowerCase() == 'harian';
    final startDate = isHarian
        ? DateTime(selectedDate.year, selectedDate.month, selectedDate.day)
        : DateTime(selectedMonth.year, selectedMonth.month, 1);
    final endDate = isHarian
        ? DateTime(selectedDate.year, selectedDate.month, selectedDate.day)
        : DateTime(selectedMonth.year, selectedMonth.month + 1, 0);
    final asOf = endDate;

    int aktif = 0;
    int berakhir = 0;
    final selesaiSewa = <PendaftaranModel>[];

    for (final p in daftarPendaftaranList) {
      if (!isApprovedStatus(p.statusPendaftaran)) continue;
      final end = DateTime(
        p.tanggalBerakhir.year,
        p.tanggalBerakhir.month,
        p.tanggalBerakhir.day,
      );
      if (!end.isBefore(asOf)) {
        aktif++;
      } else {
        berakhir++;
        selesaiSewa.add(p);
      }
    }
    selesaiSewa.sort((a, b) => b.tanggalBerakhir.compareTo(a.tanggalBerakhir));

    int pendapatan = 0;
    for (final p in daftarPendaftaranList) {
      if (isEndedStatus(p.statusPendaftaran)) continue;
      for (final pay in p.riwayatPembayaran) {
        if (!isPaidStatus(pay.statusBayar)) continue;
        final d = DateTime(
          pay.tglBayar.year,
          pay.tglBayar.month,
          pay.tglBayar.day,
        );
        if (!d.isBefore(startDate) && !d.isAfter(endDate)) {
          pendapatan += pay.jumlahBayar;
        }
      }
    }

    final totalKamar = daftarKamarList.length;
    final terisi =
        daftarKamarList.where((k) => isKamarOccupiedEffective(k)).length;
    final kosong = (totalKamar - terisi).clamp(0, totalKamar);

    return LaporanDataModel(
      totalPendapatan: pendapatan,
      penyewaAktif: aktif,
      penyewaBerakhir: berakhir,
      kamarTerisi: terisi,
      kamarKosong: kosong,
      selesaiSewa: selesaiSewa,
    );
  }
}

String formatRupiah(int amount) {
  final str = amount.toString();
  final buffer = StringBuffer();
  for (int i = 0; i < str.length; i++) {
    if (i > 0 && (str.length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(str[i]);
  }
  return 'Rp ${buffer.toString()}';
}

String formatTanggalIndo(DateTime date) {
  const bulan = [
    '',
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];
  final d = date.day.toString().padLeft(2, '0');
  return '$d ${bulan[date.month]} ${date.year}';
}

String formatTanggalLengkapIndo(DateTime date) {
  const bulan = [
    '',
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];
  final d = date.day.toString().padLeft(2, '0');
  return '$d ${bulan[date.month]} ${date.year}';
}
