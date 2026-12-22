// Tes logika halaman Edit akun dengan AuthService palsu (tanpa Firebase).
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uasmobile/controllers/edit_akun_controller.dart';
import 'package:uasmobile/models/app_user.dart';
import 'package:uasmobile/services/auth_service.dart';
import 'package:uasmobile/views/edit_akun.dart';

class FakeAuth extends GetxService implements AuthService {
  @override
  final Rxn<AppUser> user = Rxn(
      const AppUser(uid: 'u1', name: 'Nadia Kusuma', email: 'nadia@mail.com'));
  final List<String> calls = [];
  bool offline = false;

  @override
  Future<void> updateName(String name) async {
    calls.add('nama:$name');
    user.value = AppUser(uid: 'u1', name: name, email: user.value!.email);
  }

  @override
  Future<void> confirmPassword(String password) async {
    if (offline) throw const AuthFailure('Tidak ada koneksi internet.');
    calls.add('konfirmasi:$password');
  }

  @override
  Future<void> changePassword(String newPassword) async =>
      calls.add('sandi:$newPassword');

  @override
  Future<void> requestEmailChange(String newEmail) async =>
      calls.add('email:$newEmail');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late FakeAuth auth;
  late EditAkunController c;

  Future<void> open(WidgetTester tester) async {
    auth = FakeAuth();
    c = Get.put(EditAkunController(service: auth));
    await tester.pumpWidget(const GetMaterialApp(home: EditAkunPage()));
    // Tunggu font selesai dimuat supaya tidak ada animasi tersisa.
    await tester.runAsync(GoogleFonts.pendingFonts);
    await tester.pump();
  }

  tearDown(Get.reset);

  testWidgets('ganti nama saja tidak meminta kata sandi', (tester) async {
    await open(tester);
    expect(find.text('Kata sandi saat ini'), findsNothing);
    c.nameController.text = 'Nadia K';
    expect(await c.submit(), 'Nama diperbarui.');
    expect(auth.calls, ['nama:Nadia K']);
  });

  testWidgets('ganti email dan sandi meminta kata sandi lama', (tester) async {
    await open(tester);
    c.emailController.text = 'baru@mail.com';
    c.newPasswordController.text = 'rahasia99';
    c.confirmController.text = 'rahasia99';
    await tester.pump();
    expect(find.text('Kata sandi saat ini'), findsOneWidget);
    expect(await c.submit(), isNull); // sandi lama masih kosong
    c.currentPasswordController.text = 'lama1234';
    expect(await c.submit(), contains('baru@mail.com'));
    expect(auth.calls,
        ['konfirmasi:lama1234', 'email:baru@mail.com', 'sandi:rahasia99']);
  });

  testWidgets('validasi nama kosong dan sandi tidak sama', (tester) async {
    await open(tester);
    c.nameController.text = '';
    c.newPasswordController.text = 'rahasia99';
    c.confirmController.text = 'beda';
    expect(await c.submit(), isNull);
    await tester.pump();
    expect(find.text('Nama lengkap wajib diisi'), findsOneWidget);
    expect(find.text('Kata sandi tidak sama'), findsOneWidget);
    expect(auth.calls, isEmpty);
  });

  testWidgets('offline: nama tersimpan, ganti email memberi pesan galat',
      (tester) async {
    await open(tester);
    auth.offline = true;
    c.nameController.text = 'Nadia K';
    c.emailController.text = 'baru@mail.com';
    await tester.pump();
    c.currentPasswordController.text = 'lama1234';
    expect(await c.submit(), isNull);
    expect(auth.user.value!.name, 'Nadia K');
    expect(c.error, contains('Tidak ada koneksi internet'));
  });
}
