import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:pointofu_flutter/core/theme/theme.dart';
import 'package:pointofu_flutter/core/constants/links.dart';
import 'package:pointofu_flutter/core/widgets/widgets.dart';
import 'package:pointofu_flutter/features/navigation/screens/main_navigation_screen.dart';

class WebNavigationSidebar extends ConsumerStatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onBranchSelected;

  const WebNavigationSidebar({
    super.key,
    required this.currentIndex,
    required this.onBranchSelected,
  });

  @override
  ConsumerState<WebNavigationSidebar> createState() =>
      _WebNavigationSidebarState();
}

class _WebNavigationSidebarState extends ConsumerState<WebNavigationSidebar> {
  bool _isSidebarCollapsed = false;

  @override
  Widget build(BuildContext context) {
    final bool collapsed = _isSidebarCollapsed;

    return Container(
      width: collapsed ? 76 : 240,
      decoration: const BoxDecoration(color: AppColors.white),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 32),
          // Sidebar top Mascot illustration
          Center(child: MascotBeanieBlob(size: collapsed ? 36 : 84)),
          if (!collapsed) ...[
            const SizedBox(height: 16),
            // Sidebar top logo motto
            Text(
              'STORY OF US',
              textAlign: TextAlign.center,
              style: AppTextStyles.editorialHeader18Bold.copyWith(
                color: AppColors.brandDeepPurple,
                fontSize: 24,
                height: 1.1,
              ),
            ),
          ],
          const SizedBox(height: 32),

          // Menu navigation options
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: collapsed ? 8 : 16),
              children: [
                _buildWebMenuItem(
                  icon: CupertinoIcons.compass,
                  activeIcon: CupertinoIcons.compass_fill,
                  label: "Explore",
                  isActive:
                      widget.currentIndex == 0 &&
                      ref.watch(activeWebOverlayProvider) ==
                          WebOverlayType.none,
                  onTap: () {
                    widget.onBranchSelected(0);
                    ref
                        .read(activeWebOverlayProvider.notifier)
                        .update(WebOverlayType.none);
                    ref.read(activeWebStoryProvider.notifier).update(null);
                  },
                ),
                _buildWebMenuItem(
                  icon: CupertinoIcons.book,
                  activeIcon: CupertinoIcons.book_fill,
                  label: "Feed",
                  isActive:
                      widget.currentIndex == 1 &&
                      ref.watch(activeWebOverlayProvider) ==
                          WebOverlayType.none,
                  onTap: () {
                    widget.onBranchSelected(1);
                    ref
                        .read(activeWebOverlayProvider.notifier)
                        .update(WebOverlayType.none);
                    ref.read(activeWebStoryProvider.notifier).update(null);
                  },
                ),
                _buildWebMenuItem(
                  icon: CupertinoIcons.mail,
                  activeIcon: CupertinoIcons.mail_solid,
                  label: "Write",
                  isActive:
                      widget.currentIndex == 2 &&
                      ref.watch(activeWebOverlayProvider) ==
                          WebOverlayType.none,
                  onTap: () {
                    widget.onBranchSelected(2);
                    ref
                        .read(activeWebOverlayProvider.notifier)
                        .update(WebOverlayType.none);
                    ref.read(activeWebStoryProvider.notifier).update(null);
                  },
                ),
                if (!collapsed) ...[
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8.0),
                    child: Divider(color: AppColors.lightBorder, height: 1.0),
                  ),
                ],
                _buildWebMenuItem(
                  icon: Icons.info_outline_rounded,
                  activeIcon: Icons.info_rounded,
                  label: "Info & Support",
                  isActive:
                      ref.watch(activeWebOverlayProvider) ==
                      WebOverlayType.info,
                  onTap: () {
                    ref
                        .read(activeWebOverlayProvider.notifier)
                        .update(WebOverlayType.info);
                    ref.read(activeWebStoryProvider.notifier).update(null);
                  },
                ),
                _buildWebMenuItem(
                  icon: Icons.favorite_border_rounded,
                  activeIcon: Icons.favorite_rounded,
                  label: "Send us a coffee",
                  isActive: false,
                  onTap: () async {
                    final url = Uri.parse(AppLinks.coffeeUrl);
                    if (await canLaunchUrl(url)) {
                      await launchUrl(url, mode: LaunchMode.externalApplication);
                    }
                  },
                ),
              ],
            ),
          ),

          // Sidebar Bottom decorative Box - hidden when collapsed
          if (!collapsed)
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: AppColors.brandLavender,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    Image.asset(
                      'assets/images/pou_message.png',
                      height: 70,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "Every place holds a story.\nWhat will you leave behind?",
                      textAlign: TextAlign.center,
                      style: AppTextStyles.inter11MediumDarkGrey.copyWith(
                        color: AppColors.brandDeepPurple,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text("💜", style: TextStyle(fontSize: 12)),
                  ],
                ),
              ),
            ),

          // Collapse/Expand toggle button
          Padding(
            padding: const EdgeInsets.only(bottom: 24.0, top: 8.0),
            child: Center(
              child: Container(
                width: collapsed ? 40 : 208,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.purpleBackground,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.lightBorder),
                ),
                child: Material(
                  color: AppColors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () {
                      setState(() {
                        _isSidebarCollapsed = !collapsed;
                      });
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          collapsed
                              ? Icons.chevron_right_rounded
                              : Icons.chevron_left_rounded,
                          color: AppColors.brandPurple,
                          size: 20,
                        ),
                        if (!collapsed) ...[
                          const SizedBox(width: 8),
                          Text(
                            "Collapse Sidebar",
                            style: AppTextStyles.inter12Medium.copyWith(
                              color: AppColors.brandDeepPurple,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWebMenuItem({
    required IconData icon,
    IconData? activeIcon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    final bool collapsed = _isSidebarCollapsed;

    return Container(
      margin: const EdgeInsets.only(bottom: 6.0),
      decoration: BoxDecoration(
        color: isActive
            ? (collapsed ? AppColors.brandLavender : AppColors.white)
            : AppColors.transparent,
        borderRadius: BorderRadius.circular(12),
        boxShadow: isActive && !collapsed
            ? [
                BoxShadow(
                  color: AppColors.brandDeepPurple.withAlpha(10),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Tooltip(
            message: collapsed ? label : "",
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: collapsed ? 0 : 16,
                vertical: 12,
              ),
              child: Row(
                mainAxisAlignment: collapsed
                    ? MainAxisAlignment.center
                    : MainAxisAlignment.start,
                children: [
                  Icon(
                    isActive ? (activeIcon ?? icon) : icon,
                    size: 20,
                    color: isActive
                        ? AppColors.brandDeepPurple
                        : AppColors.softGrey,
                  ),
                  if (!collapsed) ...[
                    const SizedBox(width: 12),
                    Text(
                      label,
                      style: AppTextStyles.inter13Medium.copyWith(
                        fontWeight: isActive
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: isActive
                            ? AppColors.brandDeepPurple
                            : AppColors.softGrey,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
