import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:pointofu_flutter/core/domain/models/story.dart';
import 'package:pointofu_flutter/core/theme/theme.dart';
import 'package:pointofu_flutter/core/services/map_service.dart';
import 'package:pointofu_flutter/core/map/trackpad_zoom_handler.dart';
import 'package:pointofu_flutter/features/submit/providers/submission_provider.dart';
import 'package:pointofu_flutter/features/submit/widgets/info_box.dart';
import 'package:pointofu_flutter/features/submit/widgets/emoji_selector.dart';
import 'package:pointofu_flutter/features/submit/widgets/verification_checkbox.dart';
import 'package:pointofu_flutter/features/submit/widgets/location_picker_map.dart';
import 'package:pointofu_flutter/features/submit/widgets/submit_button.dart';
import 'package:pointofu_flutter/features/submit/widgets/submit_text_field.dart';
import 'package:pointofu_flutter/features/submit/widgets/location_tag_options_card.dart';

class SubmitFormView extends StatefulWidget {
  final SubmitFormData? initialData;
  final ValueChanged<SubmitFormData> onSubmit;

  const SubmitFormView({super.key, this.initialData, required this.onSubmit});

  @override
  State<SubmitFormView> createState() => _SubmitFormViewState();
}

class _SubmitFormViewState extends State<SubmitFormView>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  // Text Controllers
  late TextEditingController _locationNameController;
  late TextEditingController _recipientController;
  late TextEditingController _messageController;
  final SearchController _searchController = SearchController();

  // Map
  final MapController _mapController = MapController();
  double _lat = 0;
  double _lng = 0;
  bool _isPointerOverMap = false;

  // Smooth zoom animation
  late AnimationController _zoomAnimController;
  double _zoomAnimStart = 13.0;
  double _zoomAnimTarget = 13.0;

  void Function()? _trackpadCleanup;

  // Form State
  StoryFeeling _selectedFeeling = StoryFeeling.fun;
  bool _useCustomLocationTag = false;
  bool _mapMovedSinceCustom = false;
  bool _isHumanVerified = false;
  String _selectedLocationName = "";

  @override
  void initState() {
    super.initState();

    // Initialize fields with initial data if present
    _recipientController = TextEditingController(
      text: widget.initialData?.recipient ?? "",
    );
    _messageController = TextEditingController(
      text: widget.initialData?.message ?? "",
    );
    _locationNameController = TextEditingController(
      text: widget.initialData?.customLocationText ?? "",
    );

    if (widget.initialData != null) {
      _selectedFeeling = widget.initialData!.feeling;
      _useCustomLocationTag = widget.initialData!.useCustomLocationTag;
      _selectedLocationName = widget.initialData!.locationName;
      _lat = widget.initialData!.lat;
      _lng = widget.initialData!.lng;
      if (!_useCustomLocationTag) {
        _locationNameController.text = _selectedLocationName;
      }
    }

    _zoomAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _zoomAnimController.addListener(() {
      final t = Curves.fastOutSlowIn.transform(_zoomAnimController.value);
      final zoom = _zoomAnimStart + (_zoomAnimTarget - _zoomAnimStart) * t;
      _mapController.move(_mapController.camera.center, zoom);
    });

    _trackpadCleanup = setupTrackpadPinchZoom(
      _smoothZoomBy,
      isActive: () => _isPointerOverMap,
    );
  }

  @override
  void dispose() {
    _zoomAnimController.dispose();
    _trackpadCleanup?.call();
    _locationNameController.dispose();
    _recipientController.dispose();
    _messageController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _smoothZoomBy(double delta) {
    _zoomAnimStart = _mapController.camera.zoom;
    _zoomAnimTarget = (_zoomAnimStart + delta).clamp(2.0, 18.0);
    _zoomAnimController.forward(from: 0);
  }

  void _animatedMapMove(LatLng destLocation, double destZoom) {
    final latTween = Tween<double>(
      begin: _mapController.camera.center.latitude,
      end: destLocation.latitude,
    );
    final lngTween = Tween<double>(
      begin: _mapController.camera.center.longitude,
      end: destLocation.longitude,
    );
    final zoomTween = Tween<double>(
      begin: _mapController.camera.zoom,
      end: destZoom,
    );

    final controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    final animation = CurvedAnimation(
      parent: controller,
      curve: Curves.fastOutSlowIn,
    );

    controller.addListener(() {
      _mapController.move(
        LatLng(latTween.evaluate(animation), lngTween.evaluate(animation)),
        zoomTween.evaluate(animation),
      );
    });

    animation.addStatusListener((status) {
      if (status == AnimationStatus.completed ||
          status == AnimationStatus.dismissed) {
        controller.dispose();
      }
    });

    controller.forward();
  }

  void _handleMapCameraChange(LatLng center) async {
    if (!mounted) return;
    setState(() {
      _lat = center.latitude;
      _lng = center.longitude;
      if (_useCustomLocationTag) {
        _mapMovedSinceCustom = true;
      }
    });

    final address = await MapService.getAddressFromCoords(
      center.latitude,
      center.longitude,
    );

    if (mounted) {
      setState(() {
        _selectedLocationName = address;
        if (!_useCustomLocationTag) {
          _locationNameController.text = address;
        }
      });
    }
  }

  void _moveToLocation(LatLng coords, String displayName) {
    _animatedMapMove(coords, 15.0);
    setState(() {
      _lat = coords.latitude;
      _lng = coords.longitude;
      _selectedLocationName = displayName;
      _locationNameController.text = displayName;
      _searchController.text = displayName;
    });
    FocusScope.of(context).unfocus();
  }

  void _handleSearch(String query) async {
    if (query.isEmpty) return;
    try {
      final result = await MapService.searchLocation(query);
      if (result != null) {
        final coords = LatLng(
          double.parse(result['lat']),
          double.parse(result['lon']),
        );
        _moveToLocation(coords, result['display_name']);
      }
    } catch (_) {}
  }

  void _handleReCenter() async {
    final location = await MapService.getCurrentLocationWithPrompt(context);
    if (location != null && mounted) {
      setState(() {
        _lat = location.latitude;
        _lng = location.longitude;
      });
      _animatedMapMove(location, 15.0);
    }
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(
        top: AppDimensions.space16,
        bottom: AppDimensions.space8,
      ),
      child: Text(
        text.toUpperCase(),
        style: AppTextStyles.editorialHeader13Tracking,
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SubmitAppButton(
      label: "Send Story",
      icon: CupertinoIcons.paperplane,
      backgroundColor: AppColors.brandPurple,
      onPressed: () {
        if (_formKey.currentState!.validate()) {
          if (_selectedLocationName.isEmpty && !_useCustomLocationTag) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Please pick a location on the map first"),
                backgroundColor: AppColors.redAccent,
              ),
            );
            return;
          }

          if (_isHumanVerified) {
            widget.onSubmit(
              SubmitFormData(
                recipient: _recipientController.text,
                message: _messageController.text,
                feeling: _selectedFeeling,
                locationName: _selectedLocationName,
                useCustomLocationTag: _useCustomLocationTag,
                customLocationText: _locationNameController.text,
                lat: _lat,
                lng: _lng,
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Please verify your story")),
            );
          }
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Poetic Introduction
          const SubmitInfoBox(),

          _buildLabel("to"),
          SubmitTextField(
            controller: _recipientController,
            hint: "Who is this for?",
            maxLength: 20,
            validator: (v) => v!.isEmpty ? "Required" : null,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppDimensions.space8),
          _buildLabel("the story"),
          SubmitTextField(
            controller: _messageController,
            hint: "What do you want to say?",
            minLines: 4,
            maxLines: 20,
            maxLength: 400,
            validator: (v) {
              if (v == null || v.length < 10) return "Too short";
              final lineCount = v.split('\n').length;
              if (lineCount > 20) return "Maximum 20 lines allowed";
              return null;
            },
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppDimensions.space16),

          // Feeling Glass Card
          _buildLabel("the feeling"),
          EmojiSelector(
            selectedFeeling: _selectedFeeling,
            onFeelingSelected: (feeling) {
              setState(() {
                _selectedFeeling = feeling;
              });
            },
          ),
          const SizedBox(height: AppDimensions.space16),

          // Map Glass Card
          _buildLabel("the place"),
          MouseRegion(
            onEnter: (_) => setState(() => _isPointerOverMap = true),
            onExit: (_) => setState(() => _isPointerOverMap = false),
            child: LocationPickerMap(
              mapController: _mapController,
              selectedFeeling: _selectedFeeling,
              selectedLocationName: _selectedLocationName,
              onMapMoveEnd: _handleMapCameraChange,
              onLocationSelected: (coords, name) {
                if (coords.latitude == 0 && coords.longitude == 0) {
                  _handleSearch(name);
                } else {
                  _moveToLocation(coords, name);
                }
              },
              onReCenter: _handleReCenter,
              onZoomIn: () => _smoothZoomBy(0.5),
              onZoomOut: () => _smoothZoomBy(-0.5),
            ),
          ),
          const SizedBox(height: AppDimensions.space16),

          // Options Card
          LocationTagOptionsCard(
            useCustomLocationTag: _useCustomLocationTag,
            locationNameController: _locationNameController,
            mapMovedSinceCustom: _mapMovedSinceCustom,
            onToggleUseCustomLocationTag: (val) {
              setState(() {
                _useCustomLocationTag = val;
                _mapMovedSinceCustom = false;
                if (val) {
                  _locationNameController.clear();
                } else {
                  _locationNameController.text = _selectedLocationName;
                }
              });
            },
            onChangedCustomLocationText: (_) => setState(() {}),
          ),
          const SizedBox(height: AppDimensions.space24),

          // Verify Human
          VerificationCheckbox(
            isHumanVerified: _isHumanVerified,
            onChanged: (val) {
              setState(() {
                _isHumanVerified = val;
              });
            },
          ),
          const SizedBox(height: AppDimensions.space24),

          // Submit Button
          _buildSubmitButton(),
          const SizedBox(height: AppDimensions.space100),
        ],
      ),
    );
  }
}
