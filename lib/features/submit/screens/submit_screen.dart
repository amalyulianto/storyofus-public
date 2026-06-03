import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pointofu_flutter/core/constants/width.dart';
import 'package:pointofu_flutter/core/widgets/widgets.dart';
import 'package:pointofu_flutter/core/theme/theme.dart';
import 'package:pointofu_flutter/features/submit/providers/submission_provider.dart';
import 'package:pointofu_flutter/features/submit/widgets/submit_form_view.dart';
import 'package:pointofu_flutter/features/submit/widgets/submit_preview_view.dart';
import 'package:pointofu_flutter/features/submit/widgets/submit_success_view.dart';

class SubmitScreen extends ConsumerStatefulWidget {
  const SubmitScreen({super.key});

  @override
  ConsumerState<SubmitScreen> createState() => _SubmitScreenState();
}

class _SubmitScreenState extends ConsumerState<SubmitScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final submissionState = ref.watch(submissionProvider);

    // Listen for error messages from the provider and show appropriate SnackBars
    ref.listen<SubmissionState>(submissionProvider, (previous, next) {
      if (next.errorMessage != null && next.errorMessage != previous?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            backgroundColor: next.errorMessage!.contains("wait")
                ? AppColors.orange
                : AppColors.red,
          ),
        );
      }
    });

    final status = submissionState.status;
    final submittedData = submissionState.submittedData;
    final isLoading = submissionState.isLoading;

    if (status == SubmissionStatus.success && submittedData != null) {
      return SubmitSuccessView(
        selectedFeeling: submittedData.feeling,
        lat: submittedData.lat,
        lng: submittedData.lng,
        onDismiss: () {
          ref.read(submissionProvider.notifier).reset();
          context.go('/explore');
        },
      );
    }

    final bool isWeb = MediaQuery.sizeOf(context).width >= 960;
    final double horizontalPadding = isWeb
        ? AppDimensions.space18
        : math.max(0, (MediaQuery.sizeOf(context).width - mobileMaxWidth) / 2) +
            AppDimensions.space18;

    return Scaffold(
      backgroundColor: AppColors.white,
      endDrawer: const CustomSideDrawer(),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: mobileMaxWidth),
              child: Padding(
                padding: EdgeInsets.only(
                  left: horizontalPadding,
                  right: horizontalPadding,
                  top: AppDimensions.space12,
                  bottom: AppDimensions.space16,
                ),
                child: Column(
                  children: [
                    CustomAppBar(
                      title: status == SubmissionStatus.confirming
                          ? "PREVIEW"
                          : "WRITE",
                      leftButton: status == SubmissionStatus.confirming
                          ? CustomAppBarButton(
                              isCircle: false,
                              onPressed: () => ref
                                  .read(submissionProvider.notifier)
                                  .setTyping(),
                            )
                          : null,
                      rightButton: const HamburgerMenuButton(
                        icon: CupertinoIcons.ellipsis,
                        isCircle: false,
                      ),
                      horizontalPadding: 0.0,
                      topPadding: 0.0,
                      bottomPadding: AppDimensions.space12,
                    ),
                    status == SubmissionStatus.confirming &&
                            submittedData != null
                        ? SubmitPreviewView(
                            recipient: submittedData.recipient,
                            message: submittedData.message,
                            feeling: submittedData.feeling,
                            locationName: submittedData.locationName,
                            useCustomLocationTag:
                                submittedData.useCustomLocationTag,
                            customLocationText:
                                submittedData.customLocationText,
                            lat: submittedData.lat,
                            lng: submittedData.lng,
                            isLoadingAddress: isLoading,
                            onEdit: () => ref
                                .read(submissionProvider.notifier)
                                .setTyping(),
                            onSend: () => ref
                                .read(submissionProvider.notifier)
                                .submitStory(),
                          )
                        : SubmitFormView(
                            initialData: submittedData,
                            onSubmit: (data) {
                              ref
                                  .read(submissionProvider.notifier)
                                  .setConfirming(data);
                            },
                          ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
