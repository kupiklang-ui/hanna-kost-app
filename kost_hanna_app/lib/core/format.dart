/// Helper formatting terpusat (Rupiah, Tanggal Indonesia, Inisial Nama, Parsing)
class AppFormat {
  const AppFormat._();

  static const List<String> _bulanSingkat = [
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

  static const List<String> _bulanLengkap = [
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

  static String rupiah(num amount) {
    final isNeg = amount < 0;
    final str = amount.abs().round().toString();
    final buf = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) {
        buf.write('.');
      }
      buf.write(str[i]);
    }
    return '${isNeg ? '-' : ''}Rp ${buf.toString()}';
  }

  static String tanggalPendek(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    return '$d ${_bulanSingkat[date.month]} ${date.year}';
  }

  static String tanggalLengkap(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    return '$d ${_bulanLengkap[date.month]} ${date.year}';
  }

  static String bulanTahun(DateTime date) =>
      '${_bulanLengkap[date.month]} ${date.year}';

  static String sqlDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String sqlMonth(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$y-$m';
  }

  static int toInt(dynamic value, {int fallback = 0}) {
    if (value == null) return fallback;
    if (value is int) return value;
    if (value is double) return value.round();
    return int.tryParse(value.toString().replaceAll(RegExp(r'[^0-9\-]'), '')) ??
        fallback;
  }

  static DateTime toDate(dynamic value) {
    if (value is DateTime) return value;
    final raw = (value ?? '').toString().trim();
    if (raw.isEmpty) return DateTime.now();
    return DateTime.tryParse(raw.replaceAll(' ', 'T')) ?? DateTime.now();
  }

  static String initials(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return trimmed.substring(0, trimmed.length >= 2 ? 2 : 1).toUpperCase();
  }
}
