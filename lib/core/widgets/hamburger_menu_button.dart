import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:pointofu_flutter/core/theme/theme.dart';
import 'package:pointofu_flutter/core/constants/width.dart';
import 'package:pointofu_flutter/core/widgets/custom_side_drawer.dart';
import 'custom_app_bar_button.dart';

class HamburgerMenuButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool isCircle;
  final IconData icon;

  const HamburgerMenuButton({
    super.key,
    this.onPressed,
    this.isCircle = true,
    this.icon = CupertinoIcons.bars,
  });

  @override
  Widget build(BuildContext context) {
    return CustomAppBarButton(
      isCircle: isCircle,
      customIcon: icon,
      onPressed:
          onPressed ??
          () {
            if (MediaQuery.of(context).size.width > mobileMaxWidth) {
              showModalBottomSheet(
                context: context,
                useRootNavigator: true,
                backgroundColor: AppColors.transparent,
                isScrollControlled: true,
                constraints: const BoxConstraints(maxWidth: mobileMaxWidth),
                builder: (context) => Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(AppDimensions.radius20),
                    ),
                  ),
                  padding: const EdgeInsets.only(bottom: AppDimensions.space20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: AppDimensions.space12),
                      // Grabber
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.outlineLight,
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radius4,
                          ),
                        ),
                      ),
                      const CustomMenuContent(),
                    ],
                  ),
                ),
              );
            } else {
              final rootScaffold = context
                  .findRootAncestorStateOfType<ScaffoldState>();
              if (rootScaffold != null && rootScaffold.hasEndDrawer) {
                rootScaffold.openEndDrawer();
              } else {
                Scaffold.of(context).openEndDrawer();
              }
            }
          },
    );
  }
}
