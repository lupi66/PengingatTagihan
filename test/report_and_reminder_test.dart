import 'package:flutter_test/flutter_test.dart';
import 'package:uasmobile/controllers/add_bill_controller.dart';
import 'package:uasmobile/controllers/auth_validators.dart';
import 'package:uasmobile/models/bill_category.dart';
import 'package:uasmobile/services/reminder_planner.dart';
import 'package:uasmobile/services/report_service.dart';
import 'package:uasmobile/services/riwayat_service.dart';

import 'fakes.dart';

void main() {
  group('ReportService', () {
    const service = ReportService();
    final bills = [
      bill('kos', amount: 1090000, cat: BillCategory.hunian,
          due: DateTime(2026, 12, 1), paidAt: DateTime(2026, 12, 1)),
      bill('wifi', amount: 385000, due: DateTime(2026, 12, 18)),
      bill('pln', amount: 250000, cat: BillCategory.utilitas,
          due: DateTime(2026, 12, 20)),
      bill('nov', amount: 500000, due: DateTime(2026, 11, 20),
          paidAt: DateTime(2026, 11, 19)),
    ];

    test('statistik bulan dipilih', () {
      final s = service.statsFor(bills, 2026, 12);
      expect(s.paidAmount, 1090000);
      expect(s.unpaidAmount, 635000);
      expect(s.totalAmount, 1725000);
      expect(s.progressPercent, 63);
      expect(service.statsFor(bills, 2026, 11).progressPercent, 100);
      expect(service.statsFor(bills, 2026, 1).isEmpty, isTrue);
    });

    test('pengeluaran per kategori, terbesar dulu', () {
      final c = service.categoriesFor(bills, 2026, 12);
      expect(c.map((e) => e.category), [
        BillCategory.hunian,
        BillCategory.internet,
        BillCategory.utilitas,
      ]);
      expect(c.first.percent, 63);
      expect(service.categoriesFor(bills, 2026, 1), isEmpty);
    });
  });

  test('riwayat dikelompokkan per bulan tanggal bayar', () {
    const s = RiwayatService();
    final bills = [
      bill('a', paidAt: DateTime(2026, 12, 3)),
      bill('b', paidAt: DateTime(2026, 12, 9)),
      bill('c'),
    ];
    final dec = s.forPeriod(bills, const RiwayatPeriod(2026, 12))!;
    expect(dec.payments.map((p) => p.title), ['Tagihan b', 'Tagihan a']);
    expect(dec.totalPaid, 'Rp 200.000');
    expect(s.forPeriod(bills, const RiwayatPeriod(2026, 11)), isNull);

    final periods = RiwayatService.recentPeriods(DateTime(2026, 2, 10), count: 3);
    expect(periods.map((p) => p.label),
        ['Februari 2026', 'Januari 2026', 'Desember 2025']);
  });

  group('ReminderPlanner', () {
    const planner = ReminderPlanner();
    final now = DateTime(2026, 12, 17, 8);

    test('H-3 dan hari H pukul 09:00 untuk tagihan belum lunas', () {
      final r = planner.plan([bill('a', due: DateTime(2026, 12, 25))], now);
      expect(r.map((e) => e.at),
          [DateTime(2026, 12, 22, 9), DateTime(2026, 12, 25, 9)]);
      expect(r.first.id + 1, r.last.id);
    });

    test('tidak ada pengingat untuk yang lunas atau dimatikan', () {
      final r = planner.plan([
        bill('lunas', due: DateTime(2026, 12, 25), paidAt: DateTime(2026, 12, 1)),
        bill('mati', due: DateTime(2026, 12, 25), reminder: false),
      ], now);
      expect(r, isEmpty);
    });

    test('waktu yang sudah lewat dilewati', () {
      final r = planner.plan([bill('a', due: DateTime(2026, 12, 18))], now);
      expect(r.map((e) => e.at), [DateTime(2026, 12, 18, 9)]);
    });
  });

  group('Validasi form', () {
    test('email & kata sandi', () {
      expect(AuthValidators.email(''), isNotNull);
      expect(AuthValidators.email('salah'), isNotNull);
      expect(AuthValidators.email('a@b.co'), isNull);
      expect(AuthValidators.newPassword('1234567'), isNotNull);
      expect(AuthValidators.newPassword('12345678'), isNull);
    });

    test('nominal tagihan wajib positif', () {
      expect(AddBillController.validateAmount(''), isNotNull);
      expect(AddBillController.validateAmount('0'), isNotNull);
      expect(AddBillController.validateAmount('abc'), isNotNull);
      expect(AddBillController.validateAmount('385000'), isNull);
      expect(AddBillController.validateName('  '), isNotNull);
    });
  });
}
