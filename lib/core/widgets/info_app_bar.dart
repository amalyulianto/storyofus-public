import 'package:flutter/cupertino.dart';
import 'package:pointofu_flutter/core/widgets/custom_app_bar_button.dart';
import 'hamburger_menu_button.dart';
import 'custom_app_bar.dart';

class InfoAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String fallbackPath;

  const InfoAppBar({
    super.key,
    required this.title,
    this.fallbackPath = '/explore',
  });

  @override
  Size get preferredSize => const Size.fromHeight(80);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: CustomAppBar(
        title: title.toUpperCase(),
        horizontalPadding: 20.0,
        topPadding: 16.0,
        bottomPadding: 0.0,
        leftButton: CustomAppBarButton(
          fallbackPath: fallbackPath,
          isCircle: false,
        ),
        rightButton: const HamburgerMenuButton(
          icon: CupertinoIcons.ellipsis,
          isCircle: false,
        ),
      ),
    );
  }
}
