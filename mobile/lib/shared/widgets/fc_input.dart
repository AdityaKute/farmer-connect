import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/design/spacing.dart';
import '../../core/design/typography.dart';

class FcTextField extends StatelessWidget {
  const FcTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.errorText,
    this.keyboardType,
    this.inputFormatters,
    this.maxLines = 1,
    this.readOnly = false,
    this.enabled = true,
    this.prefixIcon,
    this.suffix,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? errorText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final int maxLines;
  final bool readOnly;
  final bool enabled;
  final Widget? prefixIcon;
  final Widget? suffix;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.caption(
            context,
            color: context.fcInk,
            weight: FontWeight.w700,
          ),
        ),
        AppSpacing.gapXs,
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSpacing.touchMin),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            inputFormatters: inputFormatters,
            maxLines: maxLines,
            readOnly: readOnly,
            enabled: enabled,
            onChanged: onChanged,
            style: AppTextStyles.body(context),
            decoration: InputDecoration(
              hintText: hint,
              errorText: errorText,
              prefixIcon: prefixIcon,
              suffixIcon: suffix,
            ),
          ),
        ),
      ],
    );
  }
}

class FcDropdownField<T> extends StatelessWidget {
  const FcDropdownField({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.caption(
            context,
            color: context.fcInk,
            weight: FontWeight.w700,
          ),
        ),
        AppSpacing.gapXs,
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSpacing.touchMin),
          child: DropdownButtonFormField<T>(
            initialValue: value,
            items: items,
            onChanged: onChanged,
            isExpanded: true,
            style: AppTextStyles.body(context),
          ),
        ),
      ],
    );
  }
}
