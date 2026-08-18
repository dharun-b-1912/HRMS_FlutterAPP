import 'package:flutter/material.dart';

abstract class AppColors {
  // Deep Forest Green Palette
  static const Color primary = Color(0xFF14532D); // Deep Forest Green — main brand/CTA color
  static const Color primaryDark = Color(0xFF0B3D23); // Dark Forest — hero background / header pairing
  static const Color primaryMedium = Color(0xFF1E6845); // Medium Forest — secondary brand accent
  static const Color primaryLight = Color(0xFFDCFCE7); // Light Forest — subtle badges / backgrounds
  static const Color primarySurface = Color(0xFFECF7F0); // Forest Tint Surface
  static const Color accent = Color(0xFF14532D); // Forest Green — primary interactive CTA accent
  static const Color accentMint = Color(0xFF1E6845);

  // Neutral System
  static const Color scaffoldBg = Color(0xFFF6F7F9); // App Background
  static const Color secondaryBg = Color(0xFFF1F3F2); // Secondary Background
  static const Color surfaceWhite = Color(0xFFFFFFFF); // Surface
  static const Color surfaceSubtle = Color(0xFFE6E9E6); // Subtle Surface
  static const Color sidebarBg = Color(0xFFFFFFFF);

  // Typography & Content Colors
  static const Color textPrimary = Color(0xFF1C2822); // Primary Text (No pure black)
  static const Color textSecondary = Color(0xFF47524D); // Secondary Text
  static const Color textMuted = Color(0xFFA8B2AD); // Disabled / Muted Text
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnDark = Color(0xFFFFFFFF);
  static const Color textOnDarkMuted = Color(0xFFDCFCE7); // Secondary text on dark forest surfaces

  // Borders & Dividers
  static const Color borderLight = Color(0xFFE6E9E6); // Subtle Border
  static const Color borderStrong = Color(0xFFA8B2AD); // Stronger Border
  static const Color dividerLight = Color(0xFFE6E9E6);

  // Semantic Status Colors (Used strictly for meaning)
  static const Color statusGreen = Color(0xFF16A34A); // Success
  static const Color statusRed = Color(0xFFDC2626); // Danger / Error
  static const Color statusOrange = Color(0xFFD97706); // Warning
  static const Color statusBlue = Color(0xFF2563EB); // Info
  static const Color statusPink = Color(0xFFBE5985);

  // Hero Card Gradients (135° Dark Forest Gradient)
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryDark],
  );

  // Muted Avatar Color Presets
  static const List<Color> avatarMutedColors = [
    Color(0xFF14532D),
    Color(0xFF0B3D23),
    Color(0xFF1E6845),
    Color(0xFF47524D),
    Color(0xFF2563EB),
  ];

  // Backwards Compatibility Tokens & Aliases
  static const Color accentLight = primaryLight;
  static const Color secondary = primaryMedium;

  static const Color backgroundLight = scaffoldBg;
  static const Color surfaceLight = surfaceWhite;
  static const Color cardLight = surfaceWhite;

  static const Color backgroundDark = Color(0xFF0B3D23);
  static const Color surfaceDark = Color(0xFF14532D);
  static const Color cardDark = Color(0xFF14532D);

  static const Color textPrimaryLight = textPrimary;
  static const Color textSecondaryLight = textSecondary;
  static const Color textMutedLight = textMuted;

  static const Color textPrimaryDark = Color(0xFFFFFFFF);
  static const Color textSecondaryDark = Color(0xFFDCFCE7);
  static const Color textMutedDark = Color(0xFFA8B2AD);

  static const Color success = statusGreen;
  static const Color successBg = Color(0xFFDCFCE7);

  static const Color warning = statusOrange;
  static const Color warningBg = Color(0xFFFEF3C7);

  static const Color error = statusRed;
  static const Color errorBg = Color(0xFFFEE2E2);

  static const Color info = statusBlue;
  static const Color infoBg = Color(0xFFDBEAFE);

  static const Color borderDark = Color(0xFF1E6845);
  static const Color dividerDark = Color(0xFF14532D);
}
