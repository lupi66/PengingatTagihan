import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../services/auth_service.dart';
import 'auth_validators.dart';

/// State halaman Lupa Kata Sandi: form → terkirim.
class LupaSandiController extends GetxController {
  LupaSandiController({AuthService? service})
      : _service = service ?? Get.find<AuthService>();

  final AuthService _service;
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();

  bool _sent = false;
  bool _submitting = false;
  String _sentEmail = '';
  String? _error;

  bool get sent => _sent;
  bool get submitting => _submitting;
  String get sentEmail => _sentEmail;
  String? get error => _error;

  static String? validateEmail(String? v) => AuthValidators.email(v);

  Future<void> submit() async {
    if (_submitting) return;
    if (!(formKey.currentState?.validate() ?? false)) return;
    final email = emailController.text.trim();
    _submitting = true;
    _error = null;
    update();
    try {
      await _service.requestPasswordReset(email);
      _sentEmail = email;
      _sent = true;
    } on AuthFailure catch (e) {
      _error = e.message;
    } finally {
      _submitting = false;
      update();
    }
  }

  /// "Gunakan email lain": kembali ke form.
  void reset() {
    _sent = false;
    _error = null;
    update();
  }

  @override
  void onClose() {
    emailController.dispose();
    super.onClose();
  }
}
