import '../widgets/google_maps_embed.dart';

/// Helper membuka WhatsApp sungguhan (`wa.me`) dengan template pesan otomatis
class WhatsAppHelper {
  const WhatsAppHelper._();

  static const String pemilikPhone = '085191996103';

  static String normalizePhone(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return '';
    if (digits.startsWith('0')) {
      return '62${digits.substring(1)}';
    }
    if (digits.startsWith('62')) {
      return digits;
    }
    return '62$digits';
  }

  static bool openChat({
    required String phone,
    required String message,
  }) {
    final normalized = normalizePhone(phone);
    if (normalized.isEmpty) return false;
    final url =
        'https://wa.me/$normalized?text=${Uri.encodeComponent(message)}';
    openGoogleMapsUrl(url);
    return true;
  }

  /// Template pengingat tagihan jatuh tempo dari Admin ke Penyewa
  static bool kirimPengingatTagihan({
    required String telepon,
    required String nama,
    required String nomorKamar,
    required String tanggalBerakhir,
    required String nominal,
    required int sisaHari,
  }) {
    final statusWaktu = sisaHari < 0
        ? 'sudah melewati jatuh tempo (${sisaHari.abs()} hari yang lalu pada $tanggalBerakhir)'
        : sisaHari == 0
            ? 'jatuh tempo HARI INI ($tanggalBerakhir)'
            : 'akan berakhir $sisaHari hari lagi ($tanggalBerakhir)';

    final msg = 'Halo Kak $nama,\n\n'
        'Pengingat sewa *Hanna Kost Pontianak*:\n'
        '• Kamar: Kamar $nomorKamar\n'
        '• Status: Masa sewa $statusWaktu\n'
        '• Biaya Perpanjangan: $nominal / bulan\n\n'
        'Silakan lakukan perpanjangan & unggah bukti transfer melalui menu *Kamar Saya* di aplikasi Hanna Kost. Terima kasih!';

    return openChat(phone: telepon, message: msg);
  }
}
