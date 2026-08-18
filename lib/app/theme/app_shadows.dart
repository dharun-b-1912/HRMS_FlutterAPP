import 'package:flutter/material.dart';

abstract class AppShadows {
  // Ultra-subtle corporate card shadow
  static const BoxShadow card = BoxShadow(
    color: Color(0x0A1C2822), // ~4% opacity neutral forest-tinted shadow
    blurRadius: 12,
    offset: Offset(0, 3),
  );

  static const BoxShadow level1 = card;

  static const BoxShadow level2 = BoxShadow(
    color: Color(0x121C2822),
    blurRadius: 16,
    offset: Offset(0, 4),
  );

  // Hero card shadow: blurRadius 20, opacity 0.10, tinted dark forest
  static const BoxShadow hero = BoxShadow(
    color: Color(0x1A0B3D23),
    blurRadius: 20,
    offset: Offset(0, 6),
  );

  static const List<BoxShadow> cardShadows = [card];
  static const List<BoxShadow> heroShadows = [hero];
}
