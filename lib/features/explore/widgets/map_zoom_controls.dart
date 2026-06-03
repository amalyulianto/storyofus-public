import 'package:flutter/material.dart';
import 'package:pointofu_flutter/core/theme/theme.dart';

class MapZoomControls extends StatelessWidget {
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onResetBearing;

  const MapZoomControls({
    super.key,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onResetBearing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withAlpha(30),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildMapControlButton(
            icon: Icons.add,
            isTop: true,
            onPressed: onZoomIn,
          ),
          Container(height: 1, width: 25, color: AppColors.white.withAlpha(60)),
          _buildMapControlButton(
            icon: Icons.remove,
            onPressed: onZoomOut,
          ),
          Container(height: 1, width: 25, color: AppColors.white.withAlpha(60)),
          _buildMapControlButton(
            icon: Icons.explore_outlined,
            isBottom: true,
            onPressed: onResetBearing,
          ),
        ],
      ),
    );
  }

  Widget _buildMapControlButton({
    required IconData icon,
    required VoidCallback onPressed,
    bool isTop = false,
    bool isBottom = false,
  }) {
    return Container(
      width: 25,
      height: 25,
      decoration: BoxDecoration(
        color: AppColors.softGrey,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(isTop ? 8 : 0),
          topRight: Radius.circular(isTop ? 8 : 0),
          bottomLeft: Radius.circular(isBottom ? 8 : 0),
          bottomRight: Radius.circular(isBottom ? 8 : 0),
        ),
      ),
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(isTop ? 8 : 0),
            topRight: Radius.circular(isTop ? 8 : 0),
            bottomLeft: Radius.circular(isBottom ? 8 : 0),
            bottomRight: Radius.circular(isBottom ? 8 : 0),
          ),
          onTap: onPressed,
          child: Center(child: Icon(icon, color: AppColors.white, size: 16)),
        ),
      ),
    );
  }
}
