/// Keadaan pemuatan data tagihan.
enum LoadStatus {
  /// Belum ada pengguna yang masuk.
  idle,

  /// Sedang mengambil data pertama kali.
  loading,

  /// Data siap dipakai (dari SQLite, lalu diperbarui dari server).
  ready,

  /// Server tidak bisa dihubungi; data dari cache SQLite (jika ada).
  offline,

  /// Penyimpanan lokal dan server sama-sama gagal dibaca.
  error,
}
