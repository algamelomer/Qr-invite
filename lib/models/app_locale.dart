import 'package:flutter/material.dart';

class AppLocal{
  final Locale local;
  final String name;
  final Color? textColor;
  final Color? btnColor;
  const AppLocal({
    required this.name,
    required this.local,
    this.btnColor,
    this.textColor
  });
}