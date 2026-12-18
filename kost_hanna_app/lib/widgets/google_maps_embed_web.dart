import 'dart:ui_web' as ui_web;
import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

final Set<String> _registeredMapViewTypes = <String>{};

Widget buildGoogleMapsIframeImpl({
  required String embedUrl,
  required double height,
}) {
  final viewType = 'hanna-gmaps-${embedUrl.hashCode}-${embedUrl.length}';
  if (!_registeredMapViewTypes.contains(viewType)) {
    _registeredMapViewTypes.add(viewType);
    ui_web.platformViewRegistry.registerViewFactory(viewType, (int viewId) {
      final iframe = web.HTMLIFrameElement()
        ..src = embedUrl
        ..style.border = '0'
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.display = 'block'
        ..allowFullscreen = true
        ..loading = 'lazy'
        ..referrerPolicy = 'no-referrer-when-downgrade';
      return iframe;
    });
  }

  return SizedBox(
    width: double.infinity,
    height: height,
    child: HtmlElementView(
      key: ValueKey(viewType),
      viewType: viewType,
    ),
  );
}

void openExternalUrlImpl(String url) {
  final target = url.trim();
  if (target.isEmpty) return;
  web.window.open(target, '_blank');
}
