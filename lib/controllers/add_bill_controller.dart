import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/utils/formatters.dart';
import '../models/bill.dart';
import '../models/bill_category.dart';
import '../services/bill_repository.dart';

/// State form Tambah/Ubah Tagihan. Jika [editId] diisi → mode ubah.
class AddBillController extends GetxController {
  AddBillController({String? editId, BillRepository? repository})
      : _repo = repository ?? Get.find<BillRepository>() {
    _original = editId == null ? null : _repo.byId(editId);
    final o = _original;
    if (o != null) {
      nameController.text = o.title;
      amountController.text = o.amount.toString();
      notesController.text = o.notes;
      _category = o.category;
      _dueDate = o.dueDate;
      _reminder = o.reminderEnabled;
    }
    dateController.text = Fmt.dateShort(_dueDate);
  }

  final BillRepository _repo;
  Bill? _original;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController amountController = TextEditingController();
  final TextEditingController notesController = TextEditingController();
  final TextEditingController dateController = TextEditingController();

  DateTime _dueDate = AppClock.today;
  BillCategory _category = BillCategory.internet;
  bool _reminder = true;
  bool _saving = false;
  String? _error;

  bool get isEdit => _original != null;
  BillCategory get category => _category;
  DateTime get dueDate => _dueDate;
  bool get reminder => _reminder;
  bool get saving => _saving;
  String? get error => _error;

  void setCategory(BillCategory c) {
    if (c == _category) return;
    _category = c;
    update();
  }

  void setReminder(bool v) {
    if (v == _reminder) return;
    _reminder = v;
    update();
  }

  void setDueDate(DateTime d) {
    _dueDate = DateTime(d.year, d.month, d.day);
    dateController.text = Fmt.dateShort(_dueDate);
    update();
  }

  static String? validateName(String? v) {
    final s = v?.trim() ?? '';
    if (s.isEmpty) return 'Nama tagihan wajib diisi';
    if (s.length > 60) return 'Maksimal 60 karakter';
    return null;
  }

  /// Nominal wajib bernilai positif (PRD 8.3 no. 4).
  static String? validateAmount(String? v) {
    final s = v?.trim() ?? '';
    if (s.isEmpty) return 'Nominal wajib diisi';
    final n = int.tryParse(s);
    if (n == null) return 'Nominal harus berupa angka';
    if (n <= 0) return 'Nominal harus lebih dari 0';
    if (n > 1000000000) return 'Nominal terlalu besar';
    return null;
  }

  static String? validateDate(String? v) =>
      (v?.trim().isEmpty ?? true) ? 'Tanggal jatuh tempo wajib diisi' : null;

  /// Validasi lalu simpan. Mengembalikan tagihan tersimpan, atau null jika
  /// form tidak valid / gagal.
  Future<Bill?> submit() async {
    if (_saving) return null;
    if (!(formKey.currentState?.validate() ?? false)) return null;
    final uid = _repo.userId;
    if (uid == null) {
      _error = 'Sesi berakhir. Silakan masuk kembali.';
      update();
      return null;
    }

    _saving = true;
    _error = null;
    update();
    try {
      final bill = _build(uid);
      if (isEdit) {
        await _repo.update(bill);
      } else {
        await _repo.add(bill);
      }
      return bill;
    } catch (e) {
      _error = 'Gagal menyimpan tagihan. Coba lagi.';
      return null;
    } finally {
      _saving = false;
      update();
    }
  }

  Bill _build(String uid) {
    final amount = int.parse(amountController.text.trim());
    final notes = notesController.text.trim();
    final title = nameController.text.trim();
    final o = _original;
    if (o != null) {
      return o.copyWith(
        title: title,
        category: _category,
        amount: amount,
        dueDate: _dueDate,
        reminderEnabled: _reminder,
        notes: notes,
      );
    }
    // Status awal tagihan baru: belum dibayar (aturan bisnis no. 3).
    return Bill(
      id: _repo.nextId(),
      userId: uid,
      title: title,
      category: _category,
      amount: amount,
      dueDate: _dueDate,
      reminderEnabled: _reminder,
      notes: notes,
    );
  }

  @override
  void onClose() {
    nameController.dispose();
    amountController.dispose();
    notesController.dispose();
    dateController.dispose();
    super.onClose();
  }
}
