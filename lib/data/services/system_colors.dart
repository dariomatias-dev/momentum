import 'dart:async';
import 'dart:ui' show Color;

import 'package:dynamic_color/dynamic_color.dart';

/// Reads the system accent once, before the first frame: the wallpaper
/// palette on Android 12+, the accent color on desktop. Null when the
/// platform has none or does not answer quickly, so startup never waits on
/// it.
Future<Color?> loadSystemAccent({
  Duration timeout = const Duration(milliseconds: 300),
}) async {
  Future<Color?> read() async {
    final palette = await DynamicColorPlugin.getCorePalette();
    if (palette != null) return Color(palette.primary.get(40));
    return DynamicColorPlugin.getAccentColor();
  }

  try {
    return await read().timeout(timeout);
  } on Object {
    return null;
  }
}
