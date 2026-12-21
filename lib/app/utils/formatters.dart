/// Sumber "hari ini" untuk seluruh aplikasi. Bisa diganti di tes
/// (mis. `AppClock.now = () => DateTime(2026, 12, 17);`).
class AppClock {
  AppClock._();

  static DateTime Function() now = DateTime.now;

  /// Tanggal hari ini tanpa jam.
  static DateTime get today {
    final n = now();
    return DateTime(n.year, n.month, n.day);
  }
}

class Fmt {
  Fmt._();

  static const List<String> monthShort = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  static const List<String> monthLong = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  static const List<String> dayLong = [
    'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu',
  ];

  /// 385000 → "Rp 385.000"
  static String rupiah(int value) {
    final digits = value.abs().toString();
    final out = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) out.write('.');
      out.write(digits[i]);
    }
    final sign = value < 0 ? '-' : '';
    return 'Rp $sign$out';
  }

  /// Versi ringkas untuk kartu kecil: 1620000 → "Rp 1,62 jt", 830000 → "Rp 830 rb".
  static String rupiahCompact(int value) {
    if (value >= 1000000) {
      final jt = (value / 1000000).toStringAsFixed(2).replaceAll('.', ',');
      return 'Rp $jt jt';
    }
    if (value >= 1000) return 'Rp ${(value / 1000).round()} rb';
    return rupiah(value);
  }

  /// "18 Des" (hari dua digit, sesuai desain: "08 Des").
  static String dayMonth(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')} ${monthShort[d.month - 1]}';

  /// "18 Des 2026"
  static String dateShort(DateTime d) => '${dayMonth(d)} ${d.year}';

  /// "Kamis, 17 Des 2026"
  static String dateWithDay(DateTime d) =>
      '${dayLong[d.weekday - 1]}, ${d.day} ${monthShort[d.month - 1]} ${d.year}';

  /// "Desember 2026"
  static String monthYear(int year, int month) =>
      '${monthLong[month - 1]} $year';

  /// "Des 2026"
  static String monthYearShort(int year, int month) =>
      '${monthShort[month - 1]} $year';

  /// Sapaan sesuai jam: pagi / siang / sore / malam.
  static String greeting(DateTime t) {
    final h = t.hour;
    if (h < 11) return 'Selamat pagi';
    if (h < 15) return 'Selamat siang';
    if (h < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  /// Selisih hari dari [AppClock.today] ke [due] (negatif = lewat).
  static int daysUntil(DateTime due) {
    final a = DateTime.utc(due.year, due.month, due.day);
    final t = AppClock.today;
    final b = DateTime.utc(t.year, t.month, t.day);
    return a.difference(b).inDays;
  }
}
