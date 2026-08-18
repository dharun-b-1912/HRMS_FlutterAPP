import 'package:flutter/material.dart';
import 'app_button.dart';

enum PillButtonVariant { solid, outline, mint }

class PillButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final PillButtonVariant variant;

  const PillButton({
    super.key,
    required this.text,
    this.onPressed,
    this.icon,
    this.variant = PillButtonVariant.solid,
  });

  @override
  Widget build(BuildContext context) {
    AppButtonVariant appVariant;
    switch (variant) {
      case PillButtonVariant.solid:
        appVariant = AppButtonVariant.primary;
        break;
      case PillButtonVariant.outline:
        appVariant = AppButtonVariant.outline;
        break;
      case PillButtonVariant.mint:
        appVariant = AppButtonVariant.secondary;
        break;
    }

    return AppButton(
      text: text,
      onPressed: onPressed,
      icon: icon,
      variant: appVariant,
      shape: AppButtonShape.pill,
      height: 36.0,
    );
  }
}
