import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../services/auth_service.dart';
import 'auth_validators.dart';

class RegisterController extends GetxController {
  RegisterController({AuthService? service})
      : _service = service ?? Get.find<AuthService>();

  final AuthService _service;
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmController = TextEditingController();

  bool _submitting = false;
  String? _error;

  bool get submitting => _submitting;
  String? get error => _error;

  String? validateName(String? v) => AuthValidators.name(v);
  String? validateEmail(String? v) => AuthValidators.email(v);
  String? validatePassword(String? v) => AuthValidators.newPassword(v);

  String? validateConfirm(String? v) {
    if (v == null || v.isEmpty) return 'Konfirmasi kata sandi wajib diisi';
    if (v != passwordController.text) return 'Kata sandi tidak sama';
    return null;
  }

  Future<void> submit() async {
    if (_submitting) return;
    if (!(formKey.currentState?.validate() ?? false)) return;
    _submitting = true;
    _error = null;
    update();
    try {
      await _service.register(nameController.text.trim(),
          emailController.text.trim(), passwordController.text);
      AppRoutes.offAll(AppRoutes.home);
    } on AuthFailure catch (e) {
      _error = e.message;
    } finally {
      _submitting = false;
      update();
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.onClose();
  }
}
