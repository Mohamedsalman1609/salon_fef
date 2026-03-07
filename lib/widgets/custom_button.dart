import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum ButtonVariant { primary, secondary, danger, ghost }
enum ButtonSize { sm, md, lg }

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final ButtonVariant variant;
  final ButtonSize size;
  final Widget? icon;
  final bool fullWidth;

  const CustomButton({
    Key? key,
    required this.text,
    this.onPressed,
    this.variant = ButtonVariant.primary,
    this.size = ButtonSize.md,
    this.icon,
    this.fullWidth = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color foregroundColor;
    
    switch (variant) {
      case ButtonVariant.primary:
        backgroundColor = AppTheme.primaryAccent;
        foregroundColor = Colors.black;
        break;
      case ButtonVariant.secondary:
        backgroundColor = AppTheme.cardBackground;
        foregroundColor = AppTheme.textPrimary;
        break;
      case ButtonVariant.danger:
        backgroundColor = AppTheme.errorColor;
        foregroundColor = Colors.white;
        break;
      case ButtonVariant.ghost:
        backgroundColor = Colors.transparent;
        foregroundColor = AppTheme.textSecondary;
        break;
    }
    
    double horizontalPadding;
    double verticalPadding;
    double fontSize;
    
    switch (size) {
      case ButtonSize.sm:
        horizontalPadding = 12;
        verticalPadding = 6;
        fontSize = 12;
        break;
      case ButtonSize.md:
        horizontalPadding = 16;
        verticalPadding = 10;
        fontSize = 14;
        break;
      case ButtonSize.lg:
        horizontalPadding = 20;
        verticalPadding = 12;
        fontSize = 14;
        break;
    }

    return SizedBox(
      width: fullWidth ? double.infinity : null,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: verticalPadding,
          ),
          elevation: variant == ButtonVariant.ghost ? 0 : 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: variant == ButtonVariant.ghost
                ? const BorderSide(color: AppTheme.cardBorder)
                : BorderSide.none,
          ),
        ),
        child: Row(
          mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              icon!,
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                text,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
