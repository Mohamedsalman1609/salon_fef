import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class CustomInput extends StatelessWidget {
  final String? label;
  final String? hint;
  final String value;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final ValueChanged<String> onChanged;
  final TextInputType? keyboardType;
  final Widget? prefixIcon;
  final String? errorText;
  final bool enabled;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;

  const CustomInput({
    Key? key,
    this.label,
    this.hint,
    required this.value,
    this.controller,
    this.focusNode,
    required this.onChanged,
    this.keyboardType,
    this.prefixIcon,
    this.errorText,
    this.enabled = true,
    this.maxLength,
    this.inputFormatters,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
        ],
        TextField(
          controller: controller ?? TextEditingController.fromValue(
            TextEditingValue(
              text: value,
              selection: TextSelection.collapsed(offset: value.length),
            ),
          ),
          focusNode: focusNode,
          onChanged: onChanged,
          enabled: enabled,
          keyboardType: keyboardType,
          maxLength: maxLength,
          inputFormatters: inputFormatters,
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 14,
          ),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: prefixIcon,
            errorText: errorText,
            counterText: '',
            filled: true,
            fillColor: enabled ? AppTheme.cardBackground : AppTheme.darkGray.withOpacity(0.3),
          ),
        ),
      ],
    );
  }
}
