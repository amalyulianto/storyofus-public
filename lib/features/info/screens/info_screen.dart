import 'package:flutter/material.dart';
import '../../../../core/constants/width.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../core/theme/theme.dart';
import '../widgets/about_content.dart';
import '../widgets/how_to_use_content.dart';
import '../widgets/terms_content.dart';
import '../widgets/report_content.dart';

enum InfoSection {
  about,
  help,
  terms,
  report;

  String get title {
    switch (this) {
      case InfoSection.about:
        return "About";
      case InfoSection.help:
        return "Help";
      case InfoSection.terms:
        return "Legal";
      case InfoSection.report:
        return "Report";
    }
  }
}

class InfoScreen extends StatelessWidget {
  final InfoSection section;
  final String? prefilledType;
  final String? prefilledMessage;

  const InfoScreen({
    super.key,
    required this.section,
    this.prefilledType,
    this.prefilledMessage,
  });

  @override
  Widget build(BuildContext context) {
    Widget content;
    switch (section) {
      case InfoSection.about:
        content = const AboutContent();
        break;
      case InfoSection.help:
        content = const HowToUseContent();
        break;
      case InfoSection.terms:
        content = const TermsContent();
        break;
      case InfoSection.report:
        content = ReportContent(
          prefilledType: prefilledType,
          prefilledMessage: prefilledMessage,
        );
        break;
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: mobileMaxWidth),
        child: Scaffold(
          backgroundColor: AppColors.white,
          endDrawer: const CustomSideDrawer(),
          appBar: InfoAppBar(title: section.title),
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.space24,
              vertical: AppDimensions.space32,
            ),
            child: content,
          ),
        ),
      ),
    );
  }
}
