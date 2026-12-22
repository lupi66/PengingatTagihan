// Tes unit logika inti (tanpa UI dan tanpa Firebase). Jalankan: flutter test
import 'package:flutter_test/flutter_test.dart';
import 'package:uasmobile/app/utils/formatters.dart';
import 'package:uasmobile/models/bill.dart';
import 'package:uasmobile/models/bill_category.dart';
import 'package:uasmobile/models/load_status.dart';
import 'package:uasmobile/services/bill_repository.dart';

import 'fakes.dart';

void main() {
  setUp(() => AppClock.now = () => DateTime(2026, 12, 17, 8));
  tearDown(() => AppClock.now = DateTime.now);

  group('Fmt', () {
    test('rupiah memberi pemisah ribuan', () {
      expect(Fmt.rupiah(0), 'Rp 0');
      expect(Fmt.rupiah(49000), 'Rp 49.000');
      expect(Fmt.rupiah(1090000), 'Rp 1.090.000');
      expect(Fmt.rupiahCompact(1620000), 'Rp 1,62 jt');
      expect(Fmt.rupiahCompact(830000), 'Rp 830 rb');
    });

    test('tanggal & selisih hari dari AppClock', () {
      expect(Fmt.dateShort(DateTime(2026, 12, 5)), '05 Des 2026');
      expect(Fmt.dateWithDay(DateTime(2026, 12, 17)), 'Kamis, 17 Des 2026');
      expect(Fmt.daysUntil(DateTime(2026, 12, 18)), 1);
      expect(Fmt.daysUntil(DateTime(2026, 12, 10)), -7);
    });
  });

  group('Bill', () {
    test('toMap/fromMap bolak-balik tanpa kehilangan data', () {
      final b = bill('a', paidAt: DateTime(2026, 12, 3), reminder: false)
          .copyWith(notes: 'catatan');
      expect(Bill.fromMap(b.toMap()), b);
    });

    test('kategori tidak dikenal jatuh ke Lainnya', () {
      expect(BillCategory.fromName('aneh'), BillCategory.lainnya);
    });
  });

  group('BillRepository', () {
    late FakeLocal local;
    late FakeRemote remote;
    late BillRepository repo;

    setUp(() {
      local = FakeLocal();
      remote = FakeRemote();
      repo = BillRepository(
          local: local, remote: remote, offlineDelay: Duration.zero);
    });

    Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 5));

    /// Aplikasi ditutup lalu dibuka lagi dengan SQLite yang sama.
    Future<void> reopen() async {
      await repo.stop();
      remote = FakeRemote();
      repo = BillRepository(
          local: local, remote: remote, offlineDelay: Duration.zero);
      await repo.start('u1');
      await settle();
    }

    test('data SQLite langsung siap, lalu diperbarui dari server', () async {
      local.rows['lama'] = bill('lama');
      await repo.start('u1');
      expect(repo.bills.map((b) => b.id), ['lama']);
      expect(repo.status.value, LoadStatus.ready);

      remote.emit([bill('baru')]);
      await settle();
      expect(repo.bills.map((b) => b.id), ['baru']);
      expect(repo.connected.value, isTrue);
      expect(local.rows.keys, ['baru']);
    });

    test('login pertama menunggu server, pembukaan berikutnya tidak', () async {
      await repo.start('u1');
      expect(repo.status.value, LoadStatus.loading);
      remote.emit([]);
      await settle();
      expect(repo.status.value, LoadStatus.ready);

      await reopen();
      expect(repo.status.value, LoadStatus.ready);
    });

    test('offline tidak mengubah data SQLite', () async {
      local.rows['lama'] = bill('lama');
      await repo.start('u1');
      remote.emit([], fromCache: true);
      await settle();
      expect(repo.bills.length, 1);
      expect(repo.status.value, LoadStatus.offline);
      expect(repo.connected.value, isFalse);
    });

    test('server gagal → tetap bisa dipakai; error hanya bila SQLite rusak',
        () async {
      await repo.start('u1');
      remote.controller.addError(Exception('offline'));
      await settle();
      expect(repo.status.value, LoadStatus.offline);

      local.broken = true;
      await repo.stop();
      await repo.start('u1');
      remote.controller.addError(Exception('offline'));
      await settle();
      expect(repo.status.value, LoadStatus.error);
      expect(repo.errorMessage.value, isNotNull);
    });

    test('perubahan offline bertahan dan dikirim ulang saat dibuka lagi',
        () async {
      local.rows['hapus'] = bill('hapus');
      await repo.start('u1');
      remote.offline = true;
      await repo.add(bill('baru'));
      await repo.delete('hapus');
      await settle();
      expect(local.unsent, {'baru'});
      expect(local.deleted, {'hapus'});

      await reopen();
      expect(repo.bills.map((b) => b.id), ['baru']);
      expect(remote.upserts.map((b) => b.id), ['baru']);
      expect(remote.deletes, ['hapus']);
      expect(local.unsent, isEmpty);
      expect(local.deleted, isEmpty);
    });

    test('data server tidak menimpa perubahan yang belum terkirim', () async {
      local.rows['a'] = bill('a');
      local.rows['b'] = bill('b');
      await repo.start('u1');
      remote.offline = true;
      await repo.update(bill('a', amount: 777));
      await repo.delete('b');
      remote.emit([bill('a', amount: 1), bill('b'), bill('c')]);
      await settle();
      expect(repo.byId('a')!.amount, 777);
      expect(repo.byId('b'), isNull);
      expect(repo.byId('c'), isNotNull);
      expect(local.rows['a']!.amount, 777);
    });

    test('tambah, ubah, hapus tersimpan lokal dan dikirim ke server', () async {
      await repo.start('u1');
      final b = bill('x');
      await repo.add(b);
      expect(repo.bills, [b]);
      expect(local.rows['x'], b);

      await repo.update(b.copyWith(amount: 350000));
      expect(repo.byId('x')!.amount, 350000);

      await repo.delete('x');
      expect(repo.byId('x'), isNull);
      expect(local.rows, isEmpty);
      await Future<void>.delayed(Duration.zero);
      expect(remote.upserts.length, 2);
      expect(remote.deletes, ['x']);
    });

    test('tandai lunas menyimpan tanggal bayar, bisa dibatalkan', () async {
      await repo.start('u1');
      await repo.add(bill('x'));
      await repo.markPaid('x');
      expect(repo.byId('x')!.isPaid, isTrue);
      expect(repo.byId('x')!.paidAt, DateTime(2026, 12, 17, 8));

      await repo.markUnpaid('x');
      expect(repo.byId('x')!.isPaid, isFalse);
      expect(repo.byId('x')!.paidAt, isNull);
    });

    test('logout mengosongkan data', () async {
      await repo.start('u1');
      await repo.add(bill('x'));
      await repo.stop();
      expect(repo.bills, isEmpty);
      expect(repo.status.value, LoadStatus.idle);
    });
  });

  test('ringkasan dashboard: bulan berjalan + tunggakan', () {
    final s = BillRepository.summarize([
      bill('a', amount: 385000, due: DateTime(2026, 12, 18)),
      bill('b', amount: 145000, due: DateTime(2026, 12, 8),
          paidAt: DateTime(2026, 12, 8)),
      bill('c', amount: 50000, due: DateTime(2026, 11, 28)), // menunggak
      bill('d', amount: 99000, due: DateTime(2026, 11, 2),
          paidAt: DateTime(2026, 11, 2)), // bulan lalu, lunas → tidak dihitung
      bill('e', amount: 70000, due: DateTime(2027, 1, 5)), // bulan depan
    ], DateTime(2026, 12, 17));
    expect(s.total, 580000);
    expect(s.activeCount, 3);
    expect(s.unpaidCount, 2);
    expect(s.unpaid, 435000);
    expect(s.paidCount, 1);
    expect(s.paid, 145000);
    expect(s.paidPercent, 33);
  });
}
