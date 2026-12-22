import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/utils/formatters.dart';
import '../models/bill.dart';
import '../models/bill_category.dart';
import '../services/bill_repository.dart';
import 'bill_repo_listener.dart';

/// State Daftar Tagihan: pencarian + filter kategori.
class BillsController extends GetxController with BillRepoListener {
  BillsController({BillRepository? repository})
      : repo = repository ?? Get.find<BillRepository>();

  @override
  final BillRepository repo;
  final TextEditingController searchController = TextEditingController();

  String _query = '';
  BillCategory? _category; // null = Semua

  /// Tagihan yang statusnya diubah lewat tombol di halaman ini. Kartunya
  /// tetap berlayout "footer" supaya tombol "Batalkan" masih ada.
  final Set<String> _toggled = <String>{};

  String get periodLabel {
    final t = AppClock.today;
    return Fmt.monthYear(t.year, t.month);
  }

  BillCategory? get category => _category;
  bool get hasQuery => _query.isNotEmpty || _category != null;
  bool get hasAnyBill => repo.bills.isNotEmpty;

  /// Kartu berfooter (pengingat + tombol): belum lunas, atau baru diubah di sini.
  bool showsFooter(Bill b) => !b.isPaid || _toggled.contains(b.id);

  List<Bill> get visible {
    final list = repo.bills.where((b) {
      final matchCat = _category == null || b.category == _category;
      final matchQuery = _query.isEmpty || b.searchKey.contains(_query);
      return matchCat && matchQuery;
    }).toList();

    list.sort((a, b) {
      final ga = showsFooter(a) ? 0 : 1;
      final gb = showsFooter(b) ? 0 : 1;
      if (ga != gb) return ga.compareTo(gb);
      if (ga == 0) return a.dueDate.compareTo(b.dueDate);
      return b.paidAt!.compareTo(a.paidAt!);
    });
    return list;
  }

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(_onSearchChanged);
  }

  void setCategory(BillCategory? value) {
    if (_category == value) return;
    _category = value;
    update();
  }

  void clearSearch() => searchController.clear();

  void resetFilters() {
    clearSearch();
    setCategory(null);
  }

  Future<void> toggleStatus(Bill bill) async {
    _toggled.add(bill.id);
    if (bill.isPaid) {
      await repo.markUnpaid(bill.id);
    } else {
      await repo.markPaid(bill.id);
    }
  }

  void _onSearchChanged() {
    final q = searchController.text.trim().toLowerCase();
    if (q == _query) return;
    _query = q;
    update();
  }

  @override
  void onClose() {
    searchController
      ..removeListener(_onSearchChanged)
      ..dispose();
    super.onClose();
  }
}
