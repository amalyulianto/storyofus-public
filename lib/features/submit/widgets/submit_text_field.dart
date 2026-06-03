import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pointofu_flutter/core/theme/theme.dart';

class SubmitTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int? minLines;
  final int? maxLines;
  final int? maxLength;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;

  const SubmitTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.minLines,
    this.maxLines = 1,
    this.maxLength,
    this.validator,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radius10),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandDeepPurple.withAlpha(5),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        minLines: minLines,
        maxLines: maxLines,
        maxLength: maxLength,
        validator: validator,
        cursorColor: AppColors.brandPurple,
        style: AppTextStyles.editorialHeader16Bold,
        keyboardType: maxLines == 1 ? TextInputType.text : TextInputType.multiline,
        textInputAction: maxLines == 1 ? TextInputAction.next : null,
        inputFormatters: [
          if (maxLines == 1)
            FilteringTextInputFormatter.deny(
              RegExp(r'[\u0000-\u001F\u007F-\u009F]'),
            ),
        ],
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: AppTextStyles.editorialHeader16Italic,
          filled: true,
          fillColor: AppColors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.space20,
            vertical: AppDimensions.space18,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radius10),
            borderSide: const BorderSide(
              color: AppColors.lightBorder,
              width: 1.0,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radius10),
            borderSide: const BorderSide(
              color: AppColors.lightBorder,
              width: 1.0,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radius10),
            borderSide: const BorderSide(
              color: AppColors.brandPurple,
              width: 1.5,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radius10),
            borderSide: const BorderSide(
              color: AppColors.redAccent,
              width: 1.0,
            ),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radius10),
            borderSide: const BorderSide(
              color: AppColors.redAccent,
              width: 1.5,
            ),
          ),
          errorStyle: AppTextStyles.interCaption.copyWith(
            color: AppColors.redAccent,
          ),
          counterText: "",
        ),
        onChanged: (v) {
          if (maxLength != null && v.length >= maxLength!) {
            HapticFeedback.lightImpact();
          }
          onChanged?.call(v);
        },
        buildCounter:
            (context, {required currentLength, required isFocused, maxLength}) {
              if (maxLength == null || !isFocused) return null;
              return Transform.translate(
                offset: const Offset(0, -6),
                child: Padding(
                  padding: const EdgeInsets.only(right: AppDimensions.space16),
                  child: Text(
                    "$currentLength / $maxLength",
                    style: AppTextStyles.interCaption.copyWith(
                      fontWeight: FontWeight.bold,
                      color: currentLength >= maxLength
                          ? AppColors.red
                          : AppColors.unfocused,
                    ),
                  ),
                ),
              );
            },
      ),
    );
  }
}
