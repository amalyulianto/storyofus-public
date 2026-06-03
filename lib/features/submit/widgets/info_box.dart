import 'package:flutter/cupertino.dart';
import 'package:pointofu_flutter/core/theme/theme.dart';
import 'package:pointofu_flutter/features/submit/widgets/glass_card.dart';

class SubmitInfoBox extends StatelessWidget {
  const SubmitInfoBox({super.key});

  @override
  Widget build(BuildContext context) {
    return const GlassCard(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(CupertinoIcons.mail, size: 16, color: AppColors.softGrey),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              "Stories that you share can not be removed. Please be kind and mindful of your words.",
              style: AppTextStyles.inter12Medium,
            ),
          ),
        ],
      ),
    );
  }
}
