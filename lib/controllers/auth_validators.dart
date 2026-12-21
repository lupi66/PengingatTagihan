/// Validasi input form autentikasi (PRD FR-03).
class AuthValidators {
  AuthValidators._();

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email wajib diisi';
    if (!_emailPattern.hasMatch(v)) return 'Format email tidak valid';
    return null;
  }

  static String? loginPassword(String? v) =>
      (v?.isEmpty ?? true) ? 'Kata sandi wajib diisi' : null;

  static String? newPassword(String? v) {
    if (v == null || v.isEmpty) return 'Kata sandi wajib diisi';
    if (v.length < 8) return 'Minimal 8 karakter';
    return null;
  }

  static String? name(String? v) {
    final s = v?.trim() ?? '';
    if (s.isEmpty) return 'Nama lengkap wajib diisi';
    if (s.length < 2) return 'Nama terlalu pendek';
    return null;
  }
}
