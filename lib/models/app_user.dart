/// Data pengguna (PRD bagian 8.1).
class AppUser {
  const AppUser({required this.uid, required this.name, required this.email});

  final String uid;
  final String name;
  final String email;

  /// Nama depan untuk sapaan di Home.
  String get firstName {
    final n = name.trim();
    if (n.isEmpty) return email.split('@').first;
    return n.split(RegExp(r'\s+')).first;
  }

  /// Inisial untuk avatar, mis. "NK".
  String get initials {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return email.isEmpty ? '?' : email[0].toUpperCase();
    final first = parts.first[0];
    final second = parts.length > 1 ? parts[1][0] : '';
    return (first + second).toUpperCase();
  }

  Map<String, dynamic> toMap() => {'uid': uid, 'name': name, 'email': email};
}
