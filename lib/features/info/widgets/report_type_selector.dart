import 'package:flutter/material.dart';
import '../../../../core/theme/theme.dart';

class ReportTypeSelector extends StatelessWidget {
  final List<String> reportTypes;
  final String selectedReportType;
  final ValueChanged<String> onSelected;

  const ReportTypeSelector({
    super.key,
    required this.reportTypes,
    required this.selectedReportType,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: reportTypes.map((type) {
        bool isSelected = selectedReportType == type;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10.0),
          child: InkWell(
            onTap: () => onSelected(type),
            borderRadius: BorderRadius.circular(10),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.brandPurple : AppColors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected
                      ? AppColors.brandPurple
                      : AppColors.lightBorder,
                  width: 1.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.brandDeepPurple.withAlpha(
                      isSelected ? 20 : 6,
                    ),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      type,
                      style: AppTextStyles.inter13Medium.copyWith(
                        fontSize: 13,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.w600,
                        color: isSelected
                            ? AppColors.white
                            : AppColors.brandDeepPurple,
                      ),
                    ),
                  ),
                  if (isSelected)
                    const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.white,
                      size: 20,
                    ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
