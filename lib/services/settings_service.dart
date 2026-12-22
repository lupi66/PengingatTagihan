import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Preferensi pengingat dan perubahan nama yang disimpan di perangkat.
class SettingsService extends GetxService {
  static const _kAutoReminder = 'auto_reminder';
  static const _kMorningSummary = 'morning_summary';

  late SharedPreferences _prefs;

  /// Pengingat H-3 dan hari H untuk tagihan yang pengingatnya aktif.
  final RxBool autoReminder = true.obs;

  /// Ringkasan harian pukul 09:00 bila masih ada tagihan belum lunas.
  final RxBool morningSummary = false.obs;

  Future<SettingsService> init() async {
    _prefs = await SharedPreferences.getInstance();
    autoReminder.value = _prefs.getBool(_kAutoReminder) ?? true;
    morningSummary.value = _prefs.getBool(_kMorningSummary) ?? false;
    return this;
  }

  Future<void> setAutoReminder(bool v) async {
    autoReminder.value = v;
    await _prefs.setBool(_kAutoReminder, v);
  }

  Future<void> setMorningSummary(bool v) async {
    morningSummary.value = v;
    await _prefs.setBool(_kMorningSummary, v);
  }

  static String _kPendingName(String uid) => 'pending_name_$uid';

  /// Nama baru yang belum terkirim ke server (null = tidak ada).
  String? pendingName(String uid) => _prefs.getString(_kPendingName(uid));

  Future<void> setPendingName(String uid, String name) =>
      _prefs.setString(_kPendingName(uid), name);

  Future<void> clearPendingName(String uid) =>
      _prefs.remove(_kPendingName(uid));
}
