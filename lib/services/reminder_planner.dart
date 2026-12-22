import '../app/utils/formatters.dart';
import '../models/bill.dart';

/// Satu notifikasi yang akan dijadwalkan.
class PlannedReminder {
  const PlannedReminder({
    required this.id,
    required this.billId,
    required this.at,
    required this.title,
    required this.body,
  });

  final int id;
  final String billId;
  final DateTime at;
  final String title;
  final String body;
}

/// Logika murni (tanpa plugin) untuk menentukan kapan pengingat dikirim,
/// supaya bisa diuji. Aturan (PRD FR-24 s.d. FR-26, aturan bisnis 8):
/// - hanya tagihan yang belum dibayar dan pengingatnya aktif;
/// - H-3 dan hari H pukul [hour]:00;
/// - waktu yang sudah lewat dilewati.
class ReminderPlanner {
  const ReminderPlanner({this.hour = 9, this.daysBefore = 3});

  final int hour;
  final int daysBefore;

  List<PlannedReminder> plan(Iterable<Bill> bills, DateTime now) {
    final out = <PlannedReminder>[];
    for (final b in bills) {
      if (b.isPaid || !b.reminderEnabled) continue;
      final due = DateTime(b.dueDate.year, b.dueDate.month, b.dueDate.day, hour);
      final before = due.subtract(Duration(days: daysBefore));
      final base = _baseId(b.id);
      if (before.isAfter(now)) {
        out.add(PlannedReminder(
          id: base,
          billId: b.id,
          at: before,
          title: '${b.title} jatuh tempo $daysBefore hari lagi',
          body: '${b.amountLabel} • jatuh tempo ${Fmt.dateShort(b.dueDate)}',
        ));
      }
      if (due.isAfter(now)) {
        out.add(PlannedReminder(
          id: base + 1,
          billId: b.id,
          at: due,
          title: '${b.title} jatuh tempo hari ini',
          body: 'Jangan lupa bayar ${b.amountLabel}, lalu tandai lunas.',
        ));
      }
    }
    return out;
  }

  /// ID notifikasi stabil dari id tagihan (genap; +1 untuk hari H).
  static int _baseId(String billId) {
    var h = 0;
    for (final c in billId.codeUnits) {
      h = (h * 31 + c) & 0x3fffffff;
    }
    return (h & ~1) + 10; // 0–9 dicadangkan untuk notifikasi umum
  }
}
