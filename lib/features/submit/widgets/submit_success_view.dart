import 'package:flutter/material.dart';
import 'package:pointofu_flutter/core/domain/models/story.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:pointofu_flutter/core/theme/theme.dart';
import 'package:pointofu_flutter/core/map/map_view.dart';
import 'package:pointofu_flutter/features/submit/widgets/glass_card.dart';
import 'package:pointofu_flutter/features/submit/widgets/submit_button.dart';

class SubmitSuccessView extends StatelessWidget {
  final StoryFeeling selectedFeeling;
  final double lat;
  final double lng;
  final VoidCallback onDismiss;

  const SubmitSuccessView({
    super.key,
    required this.selectedFeeling,
    required this.lat,
    required this.lng,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final MapController mapController = MapController();

    return Scaffold(
      backgroundColor: selectedFeeling.backgroundColor,
      body: Stack(
        children: [
          Positioned.fill(
            child: MapView(
              initialCenter: LatLng(lat, lng),
              initialZoom: 15.0,
              mapController: mapController,
            ),
          ),
          Positioned.fill(
            child: Container(
              color: selectedFeeling.backgroundColor.withAlpha(180),
            ),
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: GlassCard(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          'assets/images/pou_message.png',
                          height: 70,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "Story sent.",
                          style: AppTextStyles.playfair32Black,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          "Your story has been told. Someone may find it one day, entirely by chance.",
                          textAlign: TextAlign.center,
                          style: AppTextStyles.inter14Medium.copyWith(
                            color: AppColors.textBlack.withAlpha(150),
                          ),
                        ),
                        const SizedBox(height: 48),
                        SizedBox(
                          width: double.infinity,
                          child: SubmitAppButton(
                            label: "EXPLORE STORIES",
                            onPressed: onDismiss,
                          ),
                        ),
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
}
