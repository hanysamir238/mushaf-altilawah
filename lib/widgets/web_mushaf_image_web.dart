import 'dart:ui_web' as ui_web;
import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;
import '../theme/app_theme.dart';

final Set<String> _registeredViews = {};

String _cssFilterFor(ReadingMode mode) {
  switch (mode) {
    case ReadingMode.light:
      return 'none';
    case ReadingMode.sepia:
      return 'sepia(0.28) contrast(0.96) brightness(0.95)';
    case ReadingMode.dark:
      return 'invert(0.86) hue-rotate(180deg) brightness(0.92) contrast(0.95)';
  }
}

/// Renders the original dar-elfajr.com Mushaf scan using a native HTML <img>
/// element so static hosts like GitHub Pages display all 604 pages directly
/// without requiring CORS headers or a proxy server.
Widget buildWebMushafImage({
  required String imageUrl,
  required ReadingMode mode,
  required int viewIdSuffix,
}) {
  final filter = _cssFilterFor(mode);
  final viewType = 'mushaf-img-$viewIdSuffix-${mode.index}-$imageUrl';

  if (!_registeredViews.contains(viewType)) {
    _registeredViews.add(viewType);
    ui_web.platformViewRegistry.registerViewFactory(viewType, (int _) {
      final wrapper = web.HTMLDivElement()
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.display = 'flex'
        ..style.alignItems = 'center'
        ..style.justifyContent = 'center'
        ..style.pointerEvents = 'none'
        ..style.overflow = 'hidden';

      final img = web.HTMLImageElement()
        ..src = imageUrl
        ..alt = 'صفحة المصحف'
        ..decoding = 'async'
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.objectFit = 'contain'
        ..style.pointerEvents = 'none'
        ..style.userSelect = 'none'
        ..style.filter = filter;

      wrapper.appendChild(img);
      return wrapper;
    });
  }

  return HtmlElementView(
    key: ValueKey(viewType),
    viewType: viewType,
  );
}
