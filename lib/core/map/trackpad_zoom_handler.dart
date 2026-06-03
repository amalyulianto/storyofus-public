// Conditional export — imports the web implementation on web, stub elsewhere.
export 'trackpad_zoom_handler_web.dart'
    if (dart.library.io) 'trackpad_zoom_handler_stub.dart';
