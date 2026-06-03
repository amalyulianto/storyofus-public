import 'package:flutter/material.dart';
import 'package:pointofu_flutter/core/theme/theme.dart';

class ExploreFilterButton extends StatelessWidget {
  const ExploreFilterButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandDeepPurple.withAlpha(10), // cozy shadow
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            final rootScaffold = context
                .findRootAncestorStateOfType<ScaffoldState>();
            if (rootScaffold != null && rootScaffold.hasEndDrawer) {
              rootScaffold.openEndDrawer();
            } else {
              Scaffold.of(context).openEndDrawer();
            }
          },
          child: const Center(
            child: Icon(
              Icons.tune_rounded,
              color: AppColors.brandDeepPurple,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }
}

// class MapMascotPin extends StatelessWidget {
//   final String imagePath;
//   final bool isSelected;

//   const MapMascotPin({
//     super.key,
//     required this.imagePath,
//     this.isSelected = false,
//   });

//   @override
//   Widget build(BuildContext context) {
//     const Color pinPurple = AppColors.brandPurple;
//     const Color bgLavender = AppColors.brandLavender;

//     return SizedBox(
//       width: 58,
//       height: 64,
//       child: Stack(
//         alignment: Alignment.topCenter,
//         children: [
//           // Pin tail (Triangle pointing down)
//           Positioned(
//             bottom: 0,
//             child: ClipPath(
//               clipper: PinTailClipper(),
//               child: Container(width: 14, height: 10, color: pinPurple),
//             ),
//           ),
//           // Circular Speech Bubble
//           Container(
//             width: 54,
//             height: 54,
//             decoration: BoxDecoration(
//               color: bgLavender,
//               shape: BoxShape.circle,
//               border: Border.all(color: pinPurple, width: 2.0),
//               boxShadow: [
//                 BoxShadow(
//                   color: pinPurple.withAlpha(50),
//                   blurRadius: 12,
//                   offset: const Offset(0, 4),
//                 ),
//               ],
//             ),
//             child: ClipOval(
//               child: Padding(
//                 padding: const EdgeInsets.all(4.0),
//                 child: Image.asset(imagePath, fit: BoxFit.contain),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class PinTailClipper extends CustomClipper<ui.Path> {
//   @override
//   ui.Path getClip(Size size) {
//     final path = ui.Path();
//     path.moveTo(0, 0);
//     path.lineTo(size.width, 0);
//     path.lineTo(size.width / 2, size.height);
//     path.close();
//     return path;
//   }

//   @override
//   bool shouldReclip(covariant CustomClipper<ui.Path> oldClipper) => false;
// }
