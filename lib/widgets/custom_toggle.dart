import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CustomToggle extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const CustomToggle({
    Key? key,
    required this.label,
    required this.value,
    required this.onChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 14,
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: AppTheme.primaryAccent,
          activeTrackColor: AppTheme.primaryAccent.withOpacity(0.5),
          inactiveThumbColor: AppTheme.textSecondary,
          inactiveTrackColor: AppTheme.cardBorder,
        ),
      ],
    );
  }
}
