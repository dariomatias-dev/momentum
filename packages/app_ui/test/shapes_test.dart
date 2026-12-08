import 'dart:math' as math;

import 'package:app_ui/app_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('shapes', () {
    test('every shape is normalised to its bounding box and morphable', () {
      for (final s in MShape.values) {
        expect(s.radii, hasLength(kShapeSamples));
        var maxExtent = 0.0;
        for (var i = 0; i < kShapeSamples; i++) {
          final a = i / kShapeSamples * 2 * math.pi;
          maxExtent = math.max(
            maxExtent,
            math.max(
              (s.radii[i] * math.cos(a)).abs(),
              (s.radii[i] * math.sin(a)).abs(),
            ),
          );
        }
        expect(maxExtent, closeTo(1, 1e-9), reason: s.name);
        expect(s.radii.every((r) => r > 0.3), isTrue, reason: s.name);
      }
      final mid = lerpRadii(MShape.circle.radii, MShape.burst.radii, 0.5);
      expect(
        mid[0],
        closeTo((MShape.circle.radii[0] + MShape.burst.radii[0]) / 2, 1e-9),
      );
    });
  });
}
