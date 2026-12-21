/// Keadaan pemuatan data dari server.
enum LoadStatus {
  /// Belum ada pengguna yang masuk.
  idle,

  /// Sedang mengambil data pertama kali.
  loading,

  /// Data tersinkron dengan server.
  ready,

  /// Server tidak bisa dihubungi; data dari cache SQLite (jika ada).
  offline,

  /// Gagal memuat dan tidak ada cache.
  error,
}
