import 'dart:async';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:pointofu_flutter/core/services/map_service.dart';
import 'package:pointofu_flutter/core/theme/theme.dart';

class LocationSearchBar extends StatefulWidget {
  final Function(LatLng coords, String name) onLocationSelected;
  final String hintText;
  final double? width;

  const LocationSearchBar({
    super.key,
    required this.onLocationSelected,
    this.hintText = "Search location",
    this.width,
  });

  @override
  State<LocationSearchBar> createState() => _LocationSearchBarState();
}

class _LocationSearchBarState extends State<LocationSearchBar> {
  TextEditingController? _textController;
  final FocusNode _focusNode = FocusNode();
  Timer? _debounce;
  String _latestQuery = "";
  bool _isLoading = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _performManualSearch(String query) async {
    final trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) return;

    setState(() {
      _isLoading = true;
    });

    // 1. Try to get autocomplete suggestions first
    try {
      final suggestions = await MapService.getSuggestions(trimmedQuery);
      if (suggestions.isNotEmpty) {
        final firstItem = suggestions.first;
        final latStr = firstItem['lat'];
        final lonStr = firstItem['lon'];
        if (latStr != null && lonStr != null) {
          final lat = double.tryParse(latStr.toString());
          final lon = double.tryParse(lonStr.toString());
          if (lat != null && lon != null) {
            final coords = LatLng(lat, lon);
            final String name = (firstItem['display_name'] ?? trimmedQuery)
                .toString();
            if (mounted) {
              setState(() {
                _isLoading = false;
              });
            }
            widget.onLocationSelected(coords, name);
            _textController?.text = name;
            _focusNode.unfocus();
            return;
          }
        }
      }
    } catch (_) {}

    // 2. Fallback: Direct geocoding lookup
    try {
      final result = await MapService.searchLocation(trimmedQuery);
      if (result != null) {
        final lat = double.tryParse(result['lat'] ?? '');
        final lon = double.tryParse(result['lon'] ?? '');
        if (lat != null && lon != null) {
          final coords = LatLng(lat, lon);
          final String name = result['display_name'] ?? trimmedQuery;
          if (mounted) {
            setState(() {
              _isLoading = false;
            });
          }
          widget.onLocationSelected(coords, name);
          _textController?.text = name;
          _focusNode.unfocus();
          return;
        }
      }
    } catch (_) {}

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.sizeOf(context).width < 600;
    final double buttonPadding = isMobile ? 16.0 : 36.0;

    Widget searchField = Autocomplete<Map<String, dynamic>>(
      optionsBuilder: (TextEditingValue textEditingValue) async {
        final text = textEditingValue.text.trim();
        _latestQuery = text;

        if (text.length < 3) {
          if (_isLoading) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                setState(() {
                  _isLoading = false;
                });
              }
            });
          }
          return const Iterable<Map<String, dynamic>>.empty();
        }

        // Trigger loading state!
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && !_isLoading) {
            setState(() {
              _isLoading = true;
            });
          }
        });

        if (_debounce?.isActive ?? false) _debounce!.cancel();

        final completer = Completer<Iterable<Map<String, dynamic>>>();
        _debounce = Timer(const Duration(milliseconds: 300), () async {
          if (text != _latestQuery) {
            if (mounted) {
              setState(() {
                _isLoading = false;
              });
            }
            completer.complete(const Iterable<Map<String, dynamic>>.empty());
            return;
          }

          try {
            final results = await MapService.getSuggestions(text);
            if (text != _latestQuery) {
              if (mounted) {
                setState(() {
                  _isLoading = false;
                });
              }
              completer.complete(const Iterable<Map<String, dynamic>>.empty());
              return;
            }

            final mapped = results.map((item) {
              final mapItem = item as Map;
              return mapItem.map(
                (key, value) => MapEntry(key.toString(), value),
              );
            }).toList();

            if (mounted) {
              setState(() {
                _isLoading = false;
              });
            }
            completer.complete(mapped);
          } catch (_) {
            if (mounted) {
              setState(() {
                _isLoading = false;
              });
            }
            completer.complete(const Iterable<Map<String, dynamic>>.empty());
          }
        });

        return completer.future;
      },
      displayStringForOption: (option) =>
          option['display_name']?.toString() ?? '',
      onSelected: (option) {
        final latStr = option['lat'];
        final lonStr = option['lon'];
        if (latStr != null && lonStr != null) {
          final lat = double.tryParse(latStr.toString());
          final lon = double.tryParse(lonStr.toString());
          if (lat != null && lon != null) {
            widget.onLocationSelected(
              LatLng(lat, lon),
              (option['display_name'] ?? '').toString(),
            );
          }
        }
      },
      fieldViewBuilder:
          (context, textEditingController, focusNode, onFieldSubmitted) {
            _textController = textEditingController;

            return Container(
              height: 45,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.lightBorder),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  const Icon(
                    Icons.search_rounded,
                    color: AppColors.softGrey,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: textEditingController,
                      focusNode: focusNode,
                      textAlignVertical: TextAlignVertical.center,
                      style: AppTextStyles.inter13Medium.copyWith(
                        color: AppColors.brandDeepPurple,
                      ),
                      decoration: InputDecoration(
                        isCollapsed: true,
                        hintText: widget.hintText,
                        hintStyle: AppTextStyles.inter14Medium.copyWith(
                          color: AppColors.softGrey,
                          fontWeight: FontWeight.w400,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                      ),
                      onSubmitted: (value) => _performManualSearch(value),
                    ),
                  ),
                  if (_isLoading) ...[
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.brandPurple,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                ],
              ),
            );
          },
      optionsViewBuilder: (context, onSelected, options) {
        return Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.only(top: 4.0),
            child: Material(
              elevation: 4.0,
              color: AppColors.white,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: const BorderSide(color: AppColors.lightBorder),
              ),
              child: Container(
                constraints: const BoxConstraints(maxHeight: 250),
                width:
                    widget.width ??
                    (MediaQuery.sizeOf(context).width - (isMobile ? 32 : 150)),
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  itemCount: options.length,
                  separatorBuilder: (context, index) => const Divider(
                    height: 1,
                    indent: 50,
                    color: AppColors.outlineLight,
                  ),
                  itemBuilder: (BuildContext context, int index) {
                    final option = options.elementAt(index);
                    final String name = (option['display_name'] ?? "")
                        .toString();
                    return ListTile(
                      leading: const Icon(
                        Icons.location_on_outlined,
                        color: AppColors.textGrey,
                      ),
                      title: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.inter14Medium.copyWith(
                          color: AppColors.brandDeepPurple,
                        ),
                      ),
                      subtitle: Text(
                        (option['type'] ?? 'Location').toString(),
                        style: AppTextStyles.inter11Medium.copyWith(
                          color: AppColors.textGrey,
                        ),
                      ),
                      onTap: () {
                        onSelected(option);
                      },
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );

    if (widget.width != null) {
      searchField = SizedBox(width: widget.width, child: searchField);
    } else {
      searchField = Expanded(child: searchField);
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        searchField,
        const SizedBox(width: 10),
        GestureDetector(
          onTap: () {
            if (_textController != null) {
              _performManualSearch(_textController!.text);
            }
          },
          child: Container(
            height: 45,
            padding: EdgeInsets.symmetric(horizontal: buttonPadding),
            decoration: BoxDecoration(
              color: AppColors.brandPurple,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                "Search",
                style: AppTextStyles.inter13SemiBold.copyWith(
                  color: AppColors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
