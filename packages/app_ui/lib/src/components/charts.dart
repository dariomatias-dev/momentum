import 'dart:math' as math;

import 'package:app_ui/src/feedback/haptics.dart';
import 'package:app_ui/src/motion/motion.dart';
import 'package:app_ui/src/theme/app_theme.dart';
import 'package:app_ui/src/utils/calendar.dart';
import 'package:material_ui/material_ui.dart';

/// Pill-shaped bar chart whose bars grow in with a staggered spring.
class SpringBarChart extends StatefulWidget {
  const SpringBarChart({
    super.key,
    required this.values,
    required this.labels,
    this.highlight,
    this.height = 160,
    this.semanticsLabel,
    this.onSelected,
  });

  final List<int> values;
  final List<String> labels;

  /// Emphasized bar (e.g. today, or the bar the user picked).
  final int? highlight;
  final double height;
  final String? semanticsLabel;

  /// Makes bars tappable; the parent moves [highlight] to the tapped index.
  final ValueChanged<int>? onSelected;

  @override
  State<SpringBarChart> createState() => _SpringBarChartState();
}

class _SpringBarChartState extends State<SpringBarChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _c.value = 1;
    } else if (_c.value == 0) {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final maxV = math.max(1, widget.values.fold<int>(0, math.max));
    final n = widget.values.length;
    final stagger = 0.4 / n;

    return Semantics(
      label: widget.semanticsLabel,
      value: [
        for (var i = 0; i < n; i++) '${widget.labels[i]}: ${widget.values[i]}',
      ].join(', '),
      child: ExcludeSemantics(
        child: SizedBox(
          height: widget.height,
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, _) => Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < n; i++)
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: widget.onSelected == null
                            ? null
                            : () {
                                context.haptic(HapticKind.selection);
                                widget.onSelected!(i);
                              },
                        child: _ChartBar(
                          value: widget.values[i],
                          label: widget.labels[i],
                          fraction: widget.values[i] / maxV,
                          progress: ((_c.value - i * stagger) / (1 - 0.4))
                              .clamp(0.0, 1.0),
                          highlighted: i == widget.highlight,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One bar of [SpringBarChart]: value on top, pill bar, label below.
class _ChartBar extends StatelessWidget {
  const _ChartBar({
    required this.value,
    required this.label,
    required this.fraction,
    required this.progress,
    required this.highlighted,
  });

  final int value;
  final String label;

  /// Share of the chart's maximum, 0–1.
  final double fraction;

  /// Entrance progress of this bar, 0–1.
  final double progress;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final spec = Motion.spatial(context);
    final local = progress;
    final grow = MotionTokens.spatialDefault.transform(local);
    final v = value;
    final isHi = highlighted;
    final frac = fraction;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: LayoutBuilder(
        builder: (context, c) {
          const labelH = 52.0;
          final maxH = c.maxHeight - labelH;
          final h = math.max(c.maxWidth.clamp(0, 36).toDouble(), maxH * frac);
          return Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Opacity(
                opacity: local,
                child: Text(
                  '$v',
                  style: text.labelMedium!.copyWith(
                    color: isHi ? cs.primary : cs.onSurfaceVariant,
                    fontWeight: isHi ? FontWeight.w800 : null,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              TweenAnimationBuilder<Color?>(
                duration: spec.duration,
                curve: spec.curve,
                tween: ColorTween(
                  end: isHi
                      ? cs.primary
                      : v == 0
                      ? cs.surfaceContainerHighest
                      : cs.secondaryContainer,
                ),
                builder: (context, color, _) => Container(
                  height: math.max(0, h * grow),
                  constraints: const BoxConstraints(maxWidth: 36),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(AppShapes.full),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: text.labelMedium!.copyWith(
                  color: isHi ? cs.onSurface : cs.onSurfaceVariant,
                  fontWeight: isHi ? FontWeight.w800 : null,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Contribution-style calendar heatmap. Columns are weeks (Monday-first),
/// newest on the right, with month labels on top. Optional [onTapDay] makes
/// cells interactive: the tapped cell pops and emits a ripple.
class CalendarHeatmap extends StatefulWidget {
  const CalendarHeatmap({
    super.key,
    required this.end,
    required this.weeks,
    required this.intensity,
    this.color,
    this.isMarked,
    this.isDisabled,
    this.isOutlined,
    this.onTapDay,
    this.onLongPressDay,
    this.cellGap = 4,
    this.showLegend = false,
  });

  final DateTime end;
  final int weeks;

  /// 0–1 intensity for a day.
  final double Function(DateTime day) intensity;
  final Color? color;

  /// Days drawn with a distinct shape (e.g. completed habit days).
  final bool Function(DateTime day)? isMarked;
  final bool Function(DateTime day)? isDisabled;

  /// Days drawn as a hollow outline (e.g. habit days off).
  final bool Function(DateTime day)? isOutlined;
  final ValueChanged<DateTime>? onTapDay;
  final ValueChanged<DateTime>? onLongPressDay;
  final double cellGap;

  /// Shows a "less → more" intensity scale under the grid.
  final bool showLegend;

  @override
  State<CalendarHeatmap> createState() => _CalendarHeatmapState();
}

class _CalendarHeatmapState extends State<CalendarHeatmap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: Durations.long3,
  );
  DateTime? _pulseDay;

  DateTime get _firstDay => Calendar.addDays(
    Calendar.startOfWeek(widget.end),
    -7 * (widget.weeks - 1),
  );

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  void _tap(Offset p, double cell, ValueChanged<DateTime> handler) {
    final gap = widget.cellGap;
    final col = (p.dx / (cell + gap)).floor();
    final row = (p.dy / (cell + gap)).floor();
    if (col < 0 || col >= widget.weeks || row < 0 || row > 6) return;
    final day = Calendar.addDays(_firstDay, col * 7 + row);
    if (day.isAfter(widget.end)) return;
    if (widget.isDisabled?.call(day) ?? false) return;
    if (!Motion.reduced(context)) {
      _pulseDay = day;
      _pulse.forward(from: 0);
    }
    handler(day);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final color = widget.color ?? cs.primary;
    final labelStyle = text.labelSmall!.copyWith(color: cs.onSurfaceVariant);
    final weeks = widget.weeks;
    final gap = widget.cellGap;
    final first = _firstDay;

    return LayoutBuilder(
      builder: (context, c) {
        const labelW = 30.0;
        const monthH = 20.0;
        final cell = ((c.maxWidth - labelW) - gap * (weeks - 1)) / weeks;
        final height = cell * 7 + gap * 6;

        // Month labels sit over the week containing the 1st; a label closer
        // than three columns to the previous one is skipped.
        final months = <(int col, String label)>[];
        for (var w = 0; w < weeks; w++) {
          final start = Calendar.addDays(first, w * 7);
          DateTime? firstOfMonth;
          for (var d = 0; d < 7; d++) {
            final day = Calendar.addDays(start, d);
            if (day.day == 1 && !day.isAfter(widget.end)) firstOfMonth = day;
          }
          if (firstOfMonth == null) continue;
          final label = Calendar.monthShort(firstOfMonth.month);
          if (months.isNotEmpty && w - months.last.$1 < 3) continue;
          months.add((w, label));
        }

        final grid = Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: labelW,
              child: Padding(
                padding: const EdgeInsets.only(top: monthH),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var w = 1; w <= 7; w++)
                      Padding(
                        padding: EdgeInsets.only(bottom: w < 7 ? gap : 0),
                        child: SizedBox(
                          height: cell,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              w.isOdd && w < 7 ? Calendar.weekdayShort(w) : '',
                              style: labelStyle,
                              maxLines: 1,
                              overflow: TextOverflow.visible,
                              softWrap: false,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: monthH,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        for (final (col, label) in months)
                          Positioned(
                            left: col * (cell + gap),
                            top: 0,
                            child: Text(label, style: labelStyle),
                          ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: widget.onTapDay == null
                        ? null
                        : (d) => _tap(d.localPosition, cell, widget.onTapDay!),
                    onLongPressStart: widget.onLongPressDay == null
                        ? null
                        : (d) => _tap(
                            d.localPosition,
                            cell,
                            widget.onLongPressDay!,
                          ),
                    child: _Reveal(
                      builder: (reveal) => RepaintBoundary(
                        child: AnimatedBuilder(
                          animation: _pulse,
                          builder: (context, _) => CustomPaint(
                            size: Size(double.infinity, height),
                            painter: _HeatmapPainter(
                              reveal: reveal,
                              pulse: _pulse.isAnimating ? _pulse.value : null,
                              pulseDay: _pulseDay,
                              first: first,
                              end: widget.end,
                              weeks: weeks,
                              cell: cell,
                              gap: gap,
                              intensity: widget.intensity,
                              isMarked: widget.isMarked,
                              isDisabled: widget.isDisabled,
                              isOutlined: widget.isOutlined,
                              color: color,
                              empty: cs.surfaceContainerHighest,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );

        if (!widget.showLegend) return grid;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            grid,
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text('Menos', style: labelStyle),
                const SizedBox(width: 6),
                for (final v in const [0.0, 0.25, 0.5, 0.75, 1.0]) ...[
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: _HeatmapPainter.fill(
                        cs.surfaceContainerHighest,
                        color,
                        v,
                      ),
                      borderRadius: BorderRadius.circular(3.5),
                    ),
                  ),
                  const SizedBox(width: 3),
                ],
                const SizedBox(width: 3),
                Text('Mais', style: labelStyle),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _HeatmapPainter extends CustomPainter {
  _HeatmapPainter({
    required this.first,
    required this.end,
    required this.weeks,
    required this.cell,
    required this.gap,
    required this.intensity,
    required this.isMarked,
    required this.isDisabled,
    required this.isOutlined,
    required this.color,
    required this.empty,
    required this.reveal,
    required this.pulse,
    required this.pulseDay,
  });

  /// 0→1 entrance progress; cells pop in column by column.
  final double reveal;

  /// 0→1 tap feedback progress for [pulseDay]; null when idle.
  final double? pulse;
  final DateTime? pulseDay;

  final DateTime first, end;
  final int weeks;
  final double cell, gap;
  final double Function(DateTime) intensity;
  final bool Function(DateTime)? isMarked;
  final bool Function(DateTime)? isDisabled;
  final bool Function(DateTime)? isOutlined;
  final Color color, empty;

  static Color fill(Color empty, Color color, double v) =>
      v == 0 ? empty : Color.lerp(empty, color, 0.3 + 0.7 * v)!;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = true;
    for (var w = 0; w < weeks; w++) {
      for (var d = 0; d < 7; d++) {
        final day = Calendar.addDays(first, w * 7 + d);
        if (day.isAfter(end)) continue;
        final local = ((reveal - w / weeks * 0.55) / 0.45).clamp(0.0, 1.0);
        if (local == 0) continue;
        final isToday = Calendar.sameDay(day, end);
        final isPulse = pulse != null && Calendar.sameDay(day, pulseDay!);

        // Tap pop: quick overshoot then settle.
        var scale = Easing.emphasizedDecelerate.transform(local);
        if (isPulse) {
          final t = pulse!;
          scale *= 1 + 0.18 * math.sin(math.pi * t) * (1 - t * 0.5);
        }
        final center = Offset(
          w * (cell + gap) + cell / 2,
          d * (cell + gap) + cell / 2,
        );
        final outer = Rect.fromCenter(
          center: center,
          width: cell * scale,
          height: cell * scale,
        );

        final v = intensity(day).clamp(0.0, 1.0);
        final disabled = isDisabled?.call(day) ?? false;
        final marked = isMarked?.call(day) ?? false;
        Color c = fill(empty, color, v);
        if (disabled && v == 0) c = empty.withValues(alpha: 0.4);
        paint
          ..style = PaintingStyle.fill
          ..color = c.withValues(alpha: c.a * local);

        // Today: a crisp accent ring with the cell inset inside it, so it
        // reads as "you are here" without a heavy outline.
        final body = isToday ? outer.deflate(cell * 0.2) : outer;
        RRect shape(Rect r) => RRect.fromRectAndRadius(
          r,
          Radius.circular(marked ? r.width / 2 : r.width * 0.3),
        );
        if (isOutlined?.call(day) ?? false) {
          canvas.drawRRect(
            shape(body.deflate(1.5)),
            Paint()
              ..isAntiAlias = true
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2
              ..color = color.withValues(alpha: 0.6 * local),
          );
        } else {
          canvas.drawRRect(shape(body), paint);
        }

        if (isToday) {
          canvas.drawRRect(
            shape(outer.deflate(1)),
            Paint()
              ..isAntiAlias = true
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2
              ..color = color.withValues(alpha: local),
          );
        }

        if (isPulse) {
          final t = pulse!;
          final ring = Rect.fromCenter(
            center: center,
            width: cell * (1 + 1.1 * t),
            height: cell * (1 + 1.1 * t),
          );
          canvas.drawRRect(
            shape(ring),
            Paint()
              ..isAntiAlias = true
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2 * (1 - t) + 0.5
              ..color = color.withValues(alpha: 0.55 * (1 - t)),
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_HeatmapPainter old) => true;
}

/// Horizontal stacked bar for proportions, with rounded segment ends.
class StackedBar extends StatelessWidget {
  const StackedBar({super.key, required this.parts, this.height = 28});

  final List<(double value, Color color)> parts;
  final double height;

  @override
  Widget build(BuildContext context) {
    final total = parts.fold<double>(0, (s, p) => s + p.$1);
    final spec = Motion.spatialSlow(context);
    if (total == 0) {
      return Container(
        height: height,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(height / 2),
        ),
      );
    }
    final visible = parts.where((p) => p.$1 > 0).toList();
    return LayoutBuilder(
      builder: (context, c) {
        final gaps = 3.0 * (visible.length - 1);
        return Row(
          children: [
            for (var i = 0; i < visible.length; i++) ...[
              if (i > 0) const SizedBox(width: 3),
              AnimatedContainer(
                duration: spec.duration,
                curve: spec.curve,
                width: (c.maxWidth - gaps) * visible[i].$1 / total,
                height: height,
                decoration: BoxDecoration(
                  color: visible[i].$2,
                  borderRadius: BorderRadius.horizontal(
                    left: Radius.circular(i == 0 ? height / 2 : 4),
                    right: Radius.circular(
                      i == visible.length - 1 ? height / 2 : 4,
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// Drives a one-shot 0→1 entrance value (instant under reduced motion).
class _Reveal extends StatefulWidget {
  const _Reveal({required this.builder});

  final Widget Function(double value) builder;

  @override
  State<_Reveal> createState() => _RevealState();
}

class _RevealState extends State<_Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Durations.extralong3,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _c.value = 1;
    } else if (_c.value == 0 && !_c.isAnimating) {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (context, _) => widget.builder(_c.value),
  );
}
