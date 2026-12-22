import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:get/get.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../app/routes/app_routes.dart';
import '../app/utils/formatters.dart';
import '../models/bill.dart';
import 'bill_repository.dart';
import 'reminder_planner.dart';
import 'settings_service.dart';

/// Fitur perangkat: notifikasi lokal terjadwal untuk jatuh tempo tagihan.
/// Jadwal dihitung ulang setiap kali data tagihan atau pengaturan berubah.
class NotificationService extends GetxService {
  static const int _morningId = 1;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final ReminderPlanner _planner = const ReminderPlanner();
  final List<Worker> _workers = [];
  bool _ready = false;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'bill_reminders',
      'Pengingat tagihan',
      channelDescription: 'Pengingat sebelum dan saat tagihan jatuh tempo',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  Future<NotificationService> init() async {
    try {
      tzdata.initializeTimeZones();
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (e) {
      debugPrint('Zona waktu tidak terbaca, memakai Asia/Jakarta: $e');
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    }
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(),
        ),
        onDidReceiveNotificationResponse: _onTap,
      );
      _ready = true;
    } catch (e) {
      debugPrint('Notifikasi tidak tersedia: $e');
    }
    return this;
  }

  /// Mulai mendengarkan perubahan tagihan & pengaturan.
  void bind(BillRepository repo, SettingsService settings) {
    void resync() => reschedule(repo.bills, settings);
    _workers
      ..add(debounce(repo.bills, (_) => resync(),
          time: const Duration(milliseconds: 400)))
      ..add(ever(settings.autoReminder, (_) => resync()))
      ..add(ever(settings.morningSummary, (_) => resync()));
  }

  /// Minta izin notifikasi (Android 13+). Dipanggil setelah login.
  Future<void> requestPermission() async {
    if (!_ready) return;
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  Future<void> reschedule(List<Bill> bills, SettingsService settings) async {
    if (!_ready) return;
    try {
      await _plugin.cancelAll();
      if (settings.autoReminder.value) {
        for (final r in _planner.plan(bills, AppClock.now())) {
          await _plugin.zonedSchedule(
            id: r.id,
            title: r.title,
            body: r.body,
            scheduledDate: tz.TZDateTime.from(r.at, tz.local),
            notificationDetails: _details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            payload: r.billId,
          );
        }
      }
      final unpaid = bills.where((b) => !b.isPaid).toList();
      if (settings.morningSummary.value && unpaid.isNotEmpty) {
        final total = unpaid.fold<int>(0, (a, b) => a + b.amount);
        await _plugin.zonedSchedule(
          id: _morningId,
          title: 'Ringkasan tagihan pagi ini',
          body: '${unpaid.length} tagihan belum lunas • ${Fmt.rupiah(total)}',
          scheduledDate: _next9am(),
          notificationDetails: _details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      }
    } catch (e) {
      debugPrint('Gagal menjadwalkan notifikasi: $e');
    }
  }

  Future<void> cancelAll() async {
    if (_ready) await _plugin.cancelAll();
  }

  tz.TZDateTime _next9am() {
    final now = tz.TZDateTime.now(tz.local);
    var t = tz.TZDateTime(tz.local, now.year, now.month, now.day, 9);
    if (!t.isAfter(now)) t = t.add(const Duration(days: 1));
    return t;
  }

  static void _onTap(NotificationResponse r) {
    final billId = r.payload;
    if (billId == null || billId.isEmpty) return;
    Get.toNamed(AppRoutes.billDetail, arguments: billId);
  }

  @override
  void onClose() {
    for (final w in _workers) {
      w.dispose();
    }
    super.onClose();
  }
}
