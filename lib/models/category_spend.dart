import 'package:flutter/material.dart';

import 'bill_category.dart';

class CategorySpend {
  const CategorySpend({
    required this.category,
    required this.amount,
    required this.percent,
    required this.color,
  });

  final BillCategory category;
  final int amount;
  final int percent;
  final Color color;

  String get name => category.label;
}
