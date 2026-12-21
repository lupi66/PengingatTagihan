import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../models/app_user.dart';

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
  AuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _auth = auth ?? FirebaseAuth.instance,
        _db = firestore ?? FirebaseFirestore.instance;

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
      : AppUser(uid: u.uid, name: u.displayName ?? '', email: u.email ?? '');

  Future<void> login(String email, String password) => _guard(() async {
        final cred = await _auth.signInWithEmailAndPassword(
            email: email, password: password);
        // Langsung diperbarui agar middleware rute sudah melihat status login.
        user.value = _map(cred.user);
      });

  Future<void> register(String name, String email, String password) =>
      _guard(() async {
        final cred = await _auth.createUserWithEmailAndPassword(
            email: email, password: password);
        final u = cred.user!;
        await u.updateDisplayName(name);
        await u.reload();
        user.value = AppUser(uid: u.uid, name: name, email: email);
        // Profil disimpan juga di Firestore (PRD 8.1). Tidak ditunggu agar
        // pendaftaran tidak tertahan bila koneksi lambat.
        unawaited(_db
            .collection('users')
            .doc(u.uid)
            .set(user.value!.toMap(), SetOptions(merge: true))
            .catchError((_) {}));
      });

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
