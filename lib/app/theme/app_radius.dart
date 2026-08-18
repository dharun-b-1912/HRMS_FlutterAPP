import 'package:flutter/material.dart';

abstract class AppRadius {
  // Deep Forest Green Radius Scale
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double full = 999.0;

  // Functional Aliases
  static const double card = 12.0;
  static const double toggleSegment = 8.0;
  static const double input = 12.0;
  static const double button = 8.0;
  static const double pill = 999.0;
  static const double chip = 8.0;
  static const double modal = 24.0;

  // BorderRadius Presets
  static const BorderRadius borderXs = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius borderSm = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius borderMd = BorderRadius.all(Radius.circular(md));
  static const BorderRadius borderLg = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius borderXl = BorderRadius.all(Radius.circular(xl));

  static const BorderRadius borderCard = BorderRadius.all(Radius.circular(card));
  static const BorderRadius borderToggleSegment = BorderRadius.all(Radius.circular(toggleSegment));
  static const BorderRadius borderInput = BorderRadius.all(Radius.circular(input));
  static const BorderRadius borderButton = BorderRadius.all(Radius.circular(button));
  static const BorderRadius borderChip = BorderRadius.all(Radius.circular(chip));
  static const BorderRadius borderModal = BorderRadius.all(Radius.circular(modal));
  static const BorderRadius borderPill = BorderRadius.all(Radius.circular(pill));
  static const BorderRadius borderFull = BorderRadius.all(Radius.circular(full));
}
