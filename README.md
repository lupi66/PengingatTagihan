# MoneyMate – Pengingat Tagihan dan Langganan

Aplikasi Flutter untuk mencatat tagihan dan langganan pribadi, memantau status
bayar, menerima pengingat jatuh tempo, dan melihat laporan pengeluaran bulanan.
Tugas Akhir Pemrograman Mobile, tema **Pengingat tagihan dan langganan**.

## Fitur (sesuai PRD)

| Fitur | Keterangan |
|---|---|
| Autentikasi | Daftar, masuk, lupa kata sandi, keluar (Firebase Auth). Sesi bertahan setelah aplikasi ditutup. |
| Dashboard | Total tagihan bulan berjalan, jumlah lunas/belum, 3 jatuh tempo terdekat. |
| Kelola tagihan | Tambah, lihat, ubah, hapus. Nama, kategori, nominal, jatuh tempo, catatan, pengingat. Pencarian & filter kategori. |
| Status bayar | Tandai lunas (tanggal bayar tersimpan) dan batalkan bila salah catat. |
| Notifikasi | Notifikasi lokal terjadwal pukul 09:00 pada H-3 dan hari jatuh tempo, hanya untuk tagihan belum lunas yang pengingatnya aktif. Opsi ringkasan harian. |
| Riwayat | Daftar pembayaran per bulan (6 bulan terakhir). |
| Laporan bulanan | Pilih bulan & tahun, total terbayar/belum, progres, grafik donat per kategori. |
| Profil | Data akun, pengaturan pengingat, logout. |
| Offline | Data tagihan di-cache di SQLite, tetap bisa dibuka tanpa internet. Perubahan saat offline dikirim ke server ketika online lagi. |

## Pemenuhan ketentuan teknis brief

| Ketentuan | Implementasi |
|---|---|
| Flutter + APK rilis | `flutter build apk --release` |
| GetX (controller, binding, route) | `GetxController` di `lib/controllers`, binding per halaman di `lib/app/bindings`, `GetPage` + middleware di `lib/app/routes` dan `lib/app/middlewares` |
| Firebase + CRUD lengkap | Cloud Firestore `users/{uid}/bills/{billId}` (`lib/services/data/firestore_bill_source.dart`) |
| Penyimpanan lokal | SQLite via `sqflite` (`lib/services/data/sqlite_bill_source.dart`), preferensi via `shared_preferences` |
| Autentikasi + sesi bertahan | Firebase Auth (`lib/services/auth_service.dart`), rute awal otomatis ke Home bila sesi masih ada |
| Fitur perangkat | Notifikasi lokal terjadwal (`lib/services/notification_service.dart`) |
| ≥ 5 halaman, validasi, loading/kosong/gagal | 12 halaman. Validasi form di controller, `DataStateView` menampilkan loading, galat + coba lagi, dan pita offline |
| Pemisahan model/controller/view/service | `lib/models`, `lib/controllers`, `lib/views` (+ `lib/widgets`), `lib/services` |

## Struktur folder

```
lib/
  app/
    bindings/      InitialBinding (service global) + binding per halaman
    middlewares/   AuthMiddleware, GuestMiddleware
    routes/        AppRoutes (nama rute), AppPages (GetPage)
    theme/         warna, teks, jarak
    utils/         format rupiah/tanggal, teks tagihan
  controllers/     GetxController per halaman (logika & state)
  models/          Bill, AppUser, BillSummary, MonthStats, ...
  services/        AuthService, BillRepository, NotificationService,
                   SettingsService, ReportService, RiwayatService,
                   ReminderPlanner, data/ (Firestore & SQLite)
  views/           halaman (GetView + GetBuilder, tanpa logika bisnis)
  widgets/         komponen UI yang dipakai ulang
test/              tes unit repository, laporan, pengingat, validasi
firestore.rules    aturan keamanan Firestore
```

Alur data: `View → Controller → BillRepository → (SQLite cache + Firestore)`.
Saat login, cache SQLite dimuat lebih dulu, lalu repository berlangganan ke
Firestore. Setiap perubahan langsung tersimpan di memori dan SQLite, lalu
dikirim ke Firestore. `NotificationService` menjadwalkan ulang notifikasi
setiap kali data tagihan berubah.

## Cara menjalankan

Prasyarat: Flutter 3.47 atau lebih baru (Dart ≥ 3.14), Android SDK, akun Firebase.

### 1. Siapkan Firebase (sekali saja)

1. Buka <https://console.firebase.google.com>, buat project baru.
2. **Authentication → Sign-in method** → aktifkan **Email/Password**.
3. **Firestore Database → Create database** (mode production).
4. **Firestore → Rules**: salin isi `firestore.rules` dari repo ini, lalu **Publish**.
5. Hubungkan aplikasi (pilih salah satu):
   - **Disarankan:** pasang FlutterFire CLI lalu jalankan di folder proyek:
     ```bash
     dart pub global activate flutterfire_cli
     flutterfire configure --platforms=android
     ```
     Perintah ini menimpa `lib/firebase_options.dart` dengan konfigurasi project kalian.
   - **Manual:** Project settings → Your apps → tambah aplikasi Android dengan
     package `com.example.uasmobile`, lalu salin `apiKey`, `appId`,
     `messagingSenderId`, dan `projectId` ke `lib/firebase_options.dart`.

Jika langkah 5 belum dilakukan, aplikasi menampilkan layar "Firebase belum dikonfigurasi".

### 2. Jalankan

```bash
flutter pub get
flutter run                 # debug di emulator / HP
flutter test                # tes unit
flutter build apk --release # APK di build/app/outputs/flutter-apk/app-release.apk
```

## Skenario uji manual

1. Daftar akun baru → otomatis masuk ke Home. Tutup aplikasi, buka lagi → tetap masuk.
2. Tambah tagihan dengan nama kosong / nominal 0 → muncul pesan validasi.
3. Tambah tagihan jatuh tempo 3 hari lagi dengan pengingat aktif → notifikasi muncul H-3 pukul 09:00.
4. Tandai lunas di Detail → Home, Daftar, Riwayat, dan Laporan ikut berubah.
5. Matikan internet → buka aplikasi → data tetap tampil dengan pita "Offline". Tambah tagihan, nyalakan internet → data tersinkron ke Firestore.
6. Login dengan akun lain → tagihan akun pertama tidak terlihat.

## Sumber & pustaka pihak ketiga

`get`, `firebase_core`, `firebase_auth`, `cloud_firestore`, `sqflite`, `path`,
`shared_preferences`, `flutter_local_notifications`, `timezone`,
`flutter_timezone`, `fl_chart`, `google_fonts`. Sebagian kode disusun dengan
bantuan AI (Claude), sesuai ketentuan brief yang mewajibkan pencatatan sumber.
