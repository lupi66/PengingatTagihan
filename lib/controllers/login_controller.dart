import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../services/auth_service.dart';
import 'auth_validators.dart';

class LoginController extends GetxController {
  LoginController({AuthService? service})
      : _service = service ?? Get.find<AuthService>();

  final AuthService _service;
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool _submitting = false;
  String? _error;

  bool get submitting => _submitting;
  String? get error => _error;

  static String? validateEmail(String? v) => AuthValidators.email(v);
  static String? validatePassword(String? v) => AuthValidators.loginPassword(v);

  Future<void> submit() async {
    if (_submitting) return;
    if (!(formKey.currentState?.validate() ?? false)) return;
    _submitting = true;
    _error = null;
    update();
    try {
      await _service.login(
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
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
