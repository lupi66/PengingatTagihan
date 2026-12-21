import 'package:flutter/material.dart';

class PaymentHistory {
  const PaymentHistory({
    required this.title,
    required this.date,
    required this.amount,
    this.icon = Icons.check_circle_outline,
  });

  final String title;
  final String date;
  final String amount;
  final IconData icon;
}
