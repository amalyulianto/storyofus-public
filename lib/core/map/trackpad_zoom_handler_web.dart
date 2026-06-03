// Web implementation: intercepts trackpad pinch (WheelEvent + ctrlKey=true)
// at the DOM capture phase, BEFORE Flutter's canvas event listener fires.
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

/// Registers a DOM-level capture-phase listener for trackpad pinch-to-zoom.
///
/// [isActive] is an optional predicate — when provided, zoom handling only
/// fires if it returns true (e.g. the pointer is currently over the map).
/// When not active, the event is NOT consumed so the page can scroll normally.
///
/// Returns a cleanup function that removes the listener.
void Function()? setupTrackpadPinchZoom(
  void Function(double zoomDelta) onZoomDelta, {
  bool Function()? isActive,
}) {
  void handler(html.Event rawEvent) {
    if (rawEvent is! html.WheelEvent) return;
    final e = rawEvent;

    final bool isPinch = e.ctrlKey == true; // trackpad pinch (Chrome/Windows)
    // Mouse scroll wheel: line-delta mode (deltaMode=1) OR pixel mode with a
    // large step (|deltaY| >= 40). Excludes smooth trackpad pan (small deltaY).
    final double absY = (e.deltaY).toDouble().abs();
    final bool isMouseWheel = !isPinch && (e.deltaMode == 1 || absY >= 40);

    if (!isPinch && !isMouseWheel) {
      return; // let flutter_map handle trackpad pan
    }

    // If a scope guard is provided and the pointer is outside the map, bail out
    // so the browser's default scroll behaviour (page scrolling) still works.
    if (isActive != null && !isActive()) return;

    e.preventDefault(); // belt-and-suspenders; index.html does the real blocking

    double zoomDelta;
    if (isPinch) {
      // Typical pinch deltaY range: -10 to +10. Scale to a reasonable zoom delta.
      zoomDelta = -(e.deltaY).toDouble() * 0.20;
    } else {
      // Mouse wheel: deltaY is ~100px/tick (pixel mode) or ~3 lines/tick (line mode).
      // Normalise to ≈0.5 zoom levels per tick regardless of mode.
      final rawDelta = (e.deltaY).toDouble();
      final normalised = e.deltaMode == 1 ? rawDelta * 33.0 : rawDelta;
      zoomDelta = -normalised * 0.005;
    }
    onZoomDelta(zoomDelta);
  }

  // CAPTURE phase (third arg = true) fires BEFORE any child element (including
  // Flutter's canvas) has a chance to see the event.
  html.window.addEventListener('wheel', handler, true);

  return () => html.window.removeEventListener('wheel', handler, true);
}
