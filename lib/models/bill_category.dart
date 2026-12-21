import 'package:flutter/material.dart';

enum BillCategory {
  internet('Internet', Icons.wifi),
  utilitas('Utilitas', Icons.bolt),
  langganan('Langganan', Icons.subscriptions_outlined),
  pulsaData('Pulsa & Data', Icons.smartphone),
  hunian('Hunian', Icons.apartment_outlined),
  lainnya('Lainnya', Icons.receipt_long_outlined);

  const BillCategory(this.label, this.icon);

  final String label;
  final IconData icon;

  static BillCategory fromName(String? name) => BillCategory.values
      .firstWhere((c) => c.name == name, orElse: () => BillCategory.lainnya);
}
