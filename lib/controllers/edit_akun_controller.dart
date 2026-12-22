import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../services/auth_service.dart';
import 'auth_validators.dart';

/// State halaman Edit akun.
///
/// Nama bisa diganti tanpa internet. Email dan kata sandi dikelola Firebase
/// Auth, jadi perlu internet dan kata sandi saat ini.
class EditAkunController extends GetxController {
  EditAkunController({AuthService? service})
      : _service = service ?? Get.find<AuthService>();

  final AuthService _service;
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmController = TextEditingController();
  final TextEditingController currentPasswordController =
      TextEditingController();

  bool _saving = false;
  bool _needsPassword = false;
  String? _error;

  bool get saving => _saving;
  String? get error => _error;

  String get _name => nameController.text.trim();
  String get _email => emailController.text.trim();
  bool get _nameChanged => _name != (_service.user.value?.name ?? '');
  bool get _emailChanged =>
      _email.toLowerCase() !=
      (_service.user.value?.email ?? '').toLowerCase();
  bool get _passwordChanged => newPasswordController.text.isNotEmpty;

  /// Kolom "Kata sandi saat ini" hanya tampil bila email/sandi diubah.
  bool get needsPassword => _needsPassword;

  @override
  void onInit() {
    super.onInit();
    nameController.text = _service.user.value?.name ?? '';
    emailController.text = _service.user.value?.email ?? '';
    emailController.addListener(_refreshNeedsPassword);
    newPasswordController.addListener(_refreshNeedsPassword);
  }

  void _refreshNeedsPassword() {
    final needs = _emailChanged || _passwordChanged;
    if (needs == _needsPassword) return;
    _needsPassword = needs;
    update();
  }

  static String? validateName(String? v) => AuthValidators.name(v);
  static String? validateEmail(String? v) => AuthValidators.email(v);
  static String? validateCurrentPassword(String? v) =>
      AuthValidators.loginPassword(v);

  /// Boleh kosong: artinya kata sandi tidak diganti.
  static String? validateNewPassword(String? v) =>
      (v?.isEmpty ?? true) ? null : AuthValidators.newPassword(v);

  String? validateConfirm(String? v) => (v ?? '') == newPasswordController.text
      ? null
      : 'Kata sandi tidak sama';

  /// Menyimpan perubahan. Mengembalikan pesan sukses, atau null bila gagal
  /// (alasannya ada di [error]).
  Future<String?> submit() async {
    if (_saving) return null;
    if (!(formKey.currentState?.validate() ?? false)) return null;
    final newEmail = _emailChanged ? _email : null;
    final newPassword = _passwordChanged ? newPasswordController.text : null;
    final done = <String>[];
    _saving = true;
    _error = null;
    update();
    try {
      if (_nameChanged) {
        await _service.updateName(_name);
        done.add('Nama diperbarui.');
      }
      if (newEmail != null || newPassword != null) {
        await _service.confirmPassword(currentPasswordController.text);
      }
      // Email lebih dulu: setelah sandi berganti, kolom sandi dikosongkan.
      if (newEmail != null) {
        await _service.requestEmailChange(newEmail);
        done.add('Buka tautan verifikasi di $newEmail, lalu masuk lagi '
            'dengan email baru.');
        emailController.text = _service.user.value?.email ?? '';
      }
      if (newPassword != null) {
        await _service.changePassword(newPassword);
        done.add('Kata sandi diganti.');
      }
      return done.isEmpty ? 'Tidak ada yang diubah.' : done.join(' ');
    } on AuthFailure catch (e) {
      _error = [...done, e.message].join(' ');
      return null;
    } finally {
      _saving = false;
      update();
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    newPasswordController.dispose();
    confirmController.dispose();
    currentPasswordController.dispose();
    super.onClose();
  }
}
