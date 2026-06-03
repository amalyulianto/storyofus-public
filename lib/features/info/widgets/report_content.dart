import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../providers/report_provider.dart';
import 'report_type_selector.dart';
import 'report_form.dart';
import 'report_contact_info.dart';

class ReportContent extends ConsumerStatefulWidget {
  final VoidCallback? onSubmitted;
  final String? prefilledType;
  final String? prefilledMessage;

  const ReportContent({
    super.key,
    this.onSubmitted,
    this.prefilledType,
    this.prefilledMessage,
  });

  @override
  ConsumerState<ReportContent> createState() => _ReportContentState();
}

class _ReportContentState extends ConsumerState<ReportContent> {
  final TextEditingController _reportController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final List<String> _reportTypes = [
    'Bug',
    'Inappropriate Content',
    'Feature Request',
    'General Inquiry',
  ];
  String _selectedReportType = 'Bug';

  @override
  void initState() {
    super.initState();
    if (widget.prefilledMessage != null) {
      _reportController.text = widget.prefilledMessage!;
    }
    if (widget.prefilledType != null &&
        _reportTypes.contains(widget.prefilledType)) {
      _selectedReportType = widget.prefilledType!;
    }
  }

  @override
  void dispose() {
    _reportController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    ref
        .read(reportProvider.notifier)
        .submitReport(
          type: _selectedReportType,
          message: _reportController.text,
          email: _emailController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final reportState = ref.watch(reportProvider);
    final isSubmitting = reportState.isSubmitting;

    // Listen to changes in the reportProvider state
    ref.listen<ReportState>(reportProvider, (previous, next) {
      if (next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(
                  Icons.error_outline,
                  color: AppColors.white,
                  size: 20,
                ),
                const SizedBox(width: AppDimensions.space8),
                Expanded(
                  child: Text(
                    next.errorMessage!,
                    style: AppTextStyles.inter12SemiBold.copyWith(
                      color: AppColors.white,
                    ),
                  ),
                ),
              ],
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.redAccent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radius12),
            ),
            duration: const Duration(seconds: 3),
          ),
        );
      }

      if (next.isSuccess && !(previous?.isSuccess ?? false)) {
        _reportController.clear();
        _emailController.clear();

        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: AppColors.white,
            surfaceTintColor: AppColors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radius24),
            ),
            title: Text(
              "Thank you!",
              textAlign: TextAlign.center,
              style: AppTextStyles.editorialHeader18Bold.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 26,
                color: AppColors.brandPurple,
              ),
            ),
            content: Text(
              "Your report has been received. We'll look into it as soon as possible.",
              textAlign: TextAlign.center,
              style: AppTextStyles.inter13Medium.copyWith(
                fontSize: 14,
                color: AppColors.brandDarkGrey,
                height: 1.5,
              ),
            ),
            actionsPadding: const EdgeInsets.only(
              bottom: AppDimensions.space20,
              left: AppDimensions.space20,
              right: AppDimensions.space20,
            ),
            actions: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // Close dialog
                    ref.read(reportProvider.notifier).reset();
                    if (widget.onSubmitted != null) {
                      widget.onSubmitted!();
                    } else {
                      context.pop(); // Pop screen
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandPurple,
                    foregroundColor: AppColors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radius12,
                      ),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    "OK",
                    style: AppTextStyles.inter13SemiBold.copyWith(
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Report Something",
          style: AppTextStyles.editorialHeader34.copyWith(
            fontSize: 36,
            fontWeight: FontWeight.bold,
            color: AppColors.brandDeepPurple,
            height: 1.1,
          ),
        ),
        const SizedBox(height: AppDimensions.space12),
        Text(
          "Help us improve Story of Us by reporting bugs or content that shouldn't be here.",
          style: AppTextStyles.inter13Medium.copyWith(
            fontSize: 14,
            color: AppColors.brandDarkGrey,
            height: 1.6,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: AppDimensions.space48),

        Text(
          "CATEGORY",
          style: AppTextStyles.editorialHeader13Tracking.copyWith(
            fontSize: 13,
            letterSpacing: 3.0,
            fontWeight: FontWeight.bold,
            color: AppColors.brandDeepPurple,
          ),
        ),
        const SizedBox(height: AppDimensions.space16),
        ReportTypeSelector(
          reportTypes: _reportTypes,
          selectedReportType: _selectedReportType,
          onSelected: (type) => setState(() => _selectedReportType = type),
        ),
        if (_selectedReportType == 'Inappropriate Content') ...[
          const SizedBox(height: AppDimensions.space12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.space16,
              vertical: AppDimensions.space12,
            ),
            decoration: BoxDecoration(
              color: AppColors.brandPurple.withAlpha(15),
              borderRadius: BorderRadius.circular(AppDimensions.radius12),
              border: Border.all(
                color: AppColors.brandPurple.withAlpha(38),
                width: 1.0,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  CupertinoIcons.info_circle_fill,
                  color: AppColors.brandPurple,
                  size: 16,
                ),
                const SizedBox(width: AppDimensions.space8),
                Expanded(
                  child: Text(
                    "Please include the link to the story you want to report in the description below so we can find it quickly.",
                    style: AppTextStyles.inter12Medium.copyWith(
                      color: AppColors.brandDeepPurple,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppDimensions.space32),

        Text(
          "EMAIL (OPTIONAL)",
          style: AppTextStyles.editorialHeader13Tracking.copyWith(
            fontSize: 13,
            letterSpacing: 3.0,
            fontWeight: FontWeight.bold,
            color: AppColors.brandDeepPurple,
          ),
        ),
        const SizedBox(height: AppDimensions.space16),
        Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppDimensions.radius16),
            boxShadow: [
              BoxShadow(
                color: AppColors.brandDeepPurple.withAlpha(6),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            inputFormatters: [LengthLimitingTextInputFormatter(100)],
            style: AppTextStyles.inter13Medium.copyWith(
              color: AppColors.brandDeepPurple,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: "example@domain.com",
              hintStyle: AppTextStyles.inter13Medium.copyWith(
                color: AppColors.softGrey,
              ),
              filled: true,
              fillColor: AppColors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.space20,
                vertical: AppDimensions.space18,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: AppColors.lightBorder,
                  width: 1.0,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: AppColors.lightBorder,
                  width: 1.0,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: AppColors.brandPurple,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppDimensions.space32),

        Text(
          "DESCRIPTION",
          style: AppTextStyles.editorialHeader13Tracking.copyWith(
            fontSize: 13,
            letterSpacing: 3.0,
            fontWeight: FontWeight.bold,
            color: AppColors.brandDeepPurple,
          ),
        ),
        const SizedBox(height: AppDimensions.space16),
        ReportForm(controller: _reportController),
        const SizedBox(height: AppDimensions.space32),

        ElevatedButton(
          onPressed: isSubmitting ? null : _handleSubmit,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.brandPurple,
            foregroundColor: AppColors.white,
            disabledBackgroundColor: AppColors.brandPurple.withAlpha(128),
            minimumSize: const Size(double.infinity, 60),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radius16),
            ),
            elevation: 0,
          ),
          child: isSubmitting
              ? const CupertinoActivityIndicator(color: AppColors.white)
              : Text(
                  "Submit Report",
                  style: AppTextStyles.inter14SemiBold.copyWith(
                    color: AppColors.white,
                    letterSpacing: 0.5,
                  ),
                ),
        ),
        const SizedBox(height: AppDimensions.space48),
        const ReportContactInfo(),
        const SizedBox(height: AppDimensions.space64),
        const AppFooter(),
      ],
    );
  }
}
