// Stub for non-web platforms (mobile, desktop).
// Returns null — no-op.

void Function()? setupTrackpadPinchZoom(
  void Function(double zoomDelta) onZoomDelta, {
  bool Function()? isActive,
}) {
  return null;
}
