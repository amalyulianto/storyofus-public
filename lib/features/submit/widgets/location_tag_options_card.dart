import 'package:flutter/material.dart';
import 'package:pointofu_flutter/core/theme/theme.dart';
import 'package:pointofu_flutter/features/submit/widgets/glass_card.dart';
import 'package:pointofu_flutter/features/submit/widgets/submit_text_field.dart';

class LocationTagOptionsCard extends StatelessWidget {
  final bool useCustomLocationTag;
  final TextEditingController locationNameController;
  final bool mapMovedSinceCustom;
  final ValueChanged<bool> onToggleUseCustomLocationTag;
  final ValueChanged<String>? onChangedCustomLocationText;

  const LocationTagOptionsCard({
    super.key,
    required this.useCustomLocationTag,
    required this.locationNameController,
    required this.mapMovedSinceCustom,
    required this.onToggleUseCustomLocationTag,
    this.onChangedCustomLocationText,
  });

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(
        top: AppDimensions.space16,
        bottom: AppDimensions.space8,
      ),
      child: Text(
        text.toUpperCase(),
        style: AppTextStyles.editorialHeader13Tracking,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Name this location uniquely?',
                style: AppTextStyles.inter13Medium.copyWith(
                  color: AppColors.textBlack,
                ),
              ),
              Switch(
                value: useCustomLocationTag,
                activeThumbColor: AppColors.white,
                activeTrackColor: AppColors.brandPurple,
                onChanged: onToggleUseCustomLocationTag,
              ),
            ],
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            child: useCustomLocationTag
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 0.0),
                        child: Divider(
                          color: AppColors.lightBorder,
                          thickness: 1.0,
                        ),
                      ),
                      const SizedBox(height: AppDimensions.space8),
                      _buildLabel("Custom Location Tag"),
                      SubmitTextField(
                        controller: locationNameController,
                        hint: "e.g. My Favorite Bench, Under the Tree",
                        maxLength: 40,
                        validator: (v) {
                          if (useCustomLocationTag &&
                              (v == null || v.trim().isEmpty)) {
                            return "Required when enabled";
                          }
                          return null;
                        },
                        onChanged: onChangedCustomLocationText,
                      ),
                      if (mapMovedSinceCustom)
                        Padding(
                          padding: const EdgeInsets.only(top: AppDimensions.space4),
                          child: Text(
                            "* Map moved. Central location updated, but custom tag will be used.",
                            style: AppTextStyles.interCaption.copyWith(
                              color: AppColors.brandPurple,
                              fontSize: 10,
                            ),
                          ),
                        ),
                    ],
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
