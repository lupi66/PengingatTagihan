import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../models/app_user.dart';
import 'settings_service.dart';

/// Galat autentikasi dengan pesan berbahasa Indonesia untuk ditampilkan.
class AuthFailure implements Exception {
  const AuthFailure(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Autentikasi dengan Firebase Auth. Sesi otomatis bertahan setelah
/// aplikasi ditutup (Firebase menyimpan token di perangkat).
class AuthService extends GetxService {
  AuthService({
    required SettingsService settings,
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _settings = settings,
        _auth = auth ?? FirebaseAuth.instance,
        _db = firestore ?? FirebaseFirestore.instance;

  final SettingsService _settings;
  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  /// Pengguna yang sedang masuk (null = belum login).
  final Rxn<AppUser> user = Rxn<AppUser>();
  StreamSubscription<User?>? _sub;

  bool get isLoggedIn => user.value != null;

  @override
  void onInit() {
    super.onInit();
    user.value = _map(_auth.currentUser);
    _sub = _auth.userChanges().listen((u) => user.value = _map(u));
  }

  AppUser? _map(User? u) => u == null
      ? null
      : AppUser(
          uid: u.uid,
          // Nama yang diubah saat offline didahulukan sampai terkirim.
          name: _settings.pendingName(u.uid) ?? u.displayName ?? '',
          email: u.email ?? '',
        );

  Future<void> login(String email, String password) => _guard(() async {
        final cred = await _auth.signInWithEmailAndPassword(
            email: email, password: password);
        // Langsung diperbarui agar middleware rute sudah melihat status login.
        user.value = _map(cred.user);
        // Email bisa baru saja diganti, jadi profil di Firestore disamakan.
        _saveProfile(user.value!);
      });

  Future<void> register(String name, String email, String password) =>
      _guard(() async {
        final cred = await _auth.createUserWithEmailAndPassword(
            email: email, password: password);
        final u = cred.user!;
        await u.updateDisplayName(name);
        await u.reload();
        user.value = AppUser(uid: u.uid, name: name, email: email);
        _saveProfile(user.value!);
      });

  /// Profil disimpan juga di Firestore (PRD 8.1). Tidak ditunggu agar
  /// halaman tidak tertahan bila koneksi lambat.
  void _saveProfile(AppUser u) {
    unawaited(_db
        .collection('users')
        .doc(u.uid)
        .set(u.toMap(), SetOptions(merge: true))
        .catchError((_) {}));
  }

  /// Ganti nama. Bisa tanpa internet: disimpan di HP dulu, lalu dikirim ke
  /// server di latar belakang.
  Future<void> updateName(String name) async {
    final u = user.value;
    if (u == null) return;
    await _settings.setPendingName(u.uid, name);
    user.value = AppUser(uid: u.uid, name: name, email: u.email);
    unawaited(syncProfile());
  }

  bool _syncingProfile = false;

  /// Kirim nama yang belum tersinkron. Jika gagal (offline), nama tetap
  /// tersimpan di HP dan dicoba lagi saat server terjangkau.
  Future<void> syncProfile() async {
    if (_syncingProfile) return;
    _syncingProfile = true;
    try {
      while (true) {
        final u = _auth.currentUser;
        final name = u == null ? null : _settings.pendingName(u.uid);
        if (u == null || name == null) return;
        await u.updateDisplayName(name);
        _saveProfile(AppUser(uid: u.uid, name: name, email: u.email ?? ''));
        // Nama bisa diubah lagi selama pengiriman; kalau begitu, ulangi.
        if (_settings.pendingName(u.uid) == name) {
          await _settings.clearPendingName(u.uid);
        }
      }
    } catch (_) {
      // Dicoba lagi saat koneksi kembali atau aplikasi dibuka lagi.
    } finally {
      _syncingProfile = false;
    }
  }

  /// Firebase mewajibkan kata sandi lama sebelum email/kata sandi diganti.
  /// Perlu internet.
  Future<void> confirmPassword(String password) async {
    try {
      final u = _auth.currentUser!;
      await u.reauthenticateWithCredential(
          EmailAuthProvider.credential(email: u.email!, password: password));
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(
          e.code == 'wrong-password' || e.code == 'invalid-credential'
              ? 'Kata sandi saat ini salah.'
              : _message(e.code));
    } catch (_) {
      throw const AuthFailure('Terjadi kesalahan. Coba lagi.');
    }
  }

  /// Panggil [confirmPassword] lebih dulu. Perlu internet.
  Future<void> changePassword(String newPassword) =>
      _guard(() => _auth.currentUser!.updatePassword(newPassword));

  /// Mengirim tautan verifikasi ke [newEmail]. Email akun baru berganti
  /// setelah tautan itu dibuka. Panggil [confirmPassword] lebih dulu.
  Future<void> requestEmailChange(String newEmail) =>
      _guard(() => _auth.currentUser!.verifyBeforeUpdateEmail(newEmail));

  Future<void> requestPasswordReset(String email) =>
      _guard(() => _auth.sendPasswordResetEmail(email: email));

  Future<void> logout() async {
    await _auth.signOut();
    user.value = null;
  }

  Future<void> _guard(Future<void> Function() op) async {
    try {
      await op();
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_message(e.code));
    } catch (_) {
      throw const AuthFailure('Terjadi kesalahan. Coba lagi.');
    }
  }

  static String _message(String code) => switch (code) {
        'invalid-email' => 'Format email tidak valid.',
        'user-disabled' => 'Akun ini dinonaktifkan.',
        'user-not-found' ||
        'wrong-password' ||
        'invalid-credential' =>
          'Email atau kata sandi salah.',
        'email-already-in-use' => 'Email sudah terdaftar. Silakan masuk.',
        'weak-password' => 'Kata sandi terlalu lemah (minimal 8 karakter).',
        'too-many-requests' =>
          'Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.',
        'network-request-failed' =>
          'Tidak ada koneksi internet. Periksa jaringan lalu coba lagi.',
        _ => 'Gagal memproses permintaan ($code).',
      };

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}
