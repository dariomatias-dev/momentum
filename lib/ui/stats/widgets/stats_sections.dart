import 'package:app_ui/app_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:momentum/domain/insights.dart';
import 'package:momentum/domain/models/task.dart';
import 'package:momentum/ui/core/presentation/model_visuals.dart';
import 'package:momentum/utils/dates.dart';

class MomentumHero extends StatelessWidget {
  const MomentumHero({super.key, required this.score});

  final MomentumScore score;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final fg = HeroSurface.foreground(cs);
    final up = score.delta >= 0;
    final spec = Motion.spatialSlow(context);

    return HeroSurface(
      primaryShape: MShape.cookie12,
      secondaryShape: MShape.sunny,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.bolt_rounded, size: 20, color: fg),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Momentum da semana',
                  style: text.titleMedium!.copyWith(color: fg),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              AnimatedNumber(
                value: score.score,
                style: text.displayLarge!.emphasized.copyWith(
                  color: fg,
                  fontSize: 88,
                  height: 1,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '/100',
                style: text.titleLarge!.copyWith(
                  color: fg.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Static score bar: progress at a glance, no idle animation.
          ClipRRect(
            borderRadius: BorderRadius.circular(AppShapes.full),
            child: SizedBox(
              height: 6,
              width: double.infinity,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ColoredBox(color: fg.withValues(alpha: 0.2)),
                  ),
                  TweenAnimationBuilder<double>(
                    tween: Tween(end: score.score / 100),
                    duration: spec.duration,
                    curve: spec.curve,
                    builder: (context, v, _) => FractionallySizedBox(
                      widthFactor: v.clamp(0, 1),
                      heightFactor: 1,
                      child: ColoredBox(color: fg),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          StatusPill(
            icon: up ? Icons.trending_up_rounded : Icons.trending_down_rounded,
            label: '${up ? '+' : ''}${score.delta} vs. semana anterior',
            foreground: up ? fg : cs.onErrorContainer,
            background: up ? fg.withValues(alpha: 0.16) : cs.errorContainer,
          ),
        ],
      ),
    );
  }
}

enum StatTone { secondary, tertiary }

class StatKpi extends StatelessWidget {
  const StatKpi({
    super.key,
    required this.value,
    required this.label,
    required this.icon,
    required this.shape,
    required this.tone,
    this.onTap,
  });

  final int value;
  final String label;
  final IconData icon;
  final MShape shape;
  final StatTone tone;

  /// Opens what the number is about; a ripple marks the card as a button.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final (bg, fg, accent, onAccent) = switch (tone) {
      StatTone.secondary => (
        cs.card,
        cs.onSurface,
        cs.secondaryContainer,
        cs.onSecondaryContainer,
      ),
      StatTone.tertiary => (
        cs.card,
        cs.onSurface,
        cs.primaryContainer,
        cs.onPrimaryContainer,
      ),
    };
    return Card(
      color: bg,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShapeIcon(
                shape: shape,
                color: accent,
                icon: icon,
                iconColor: onAccent,
                size: 44,
              ),
              const SizedBox(height: 12),
              AnimatedNumber(
                value: value,
                style: text.displaySmall!.emphasized.copyWith(color: fg),
              ),
              Text(label, style: text.labelLarge!.copyWith(color: fg)),
            ],
          ),
        ),
      ),
    );
  }
}

class CategoryBreakdown extends StatelessWidget {
  const CategoryBreakdown({
    super.key,
    required this.categories,
    required this.total,
  });

  final Map<TaskCategory, int> categories;
  final int total;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final colors = [
      cs.primary,
      cs.primaryFixedDim,
      cs.secondary,
      cs.tertiary,
      cs.secondaryFixedDim,
      cs.outline,
    ];
    final entries = categories.entries.toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              total == 0 ? 'Sem conclusões ainda' : '$total tarefas concluídas',
              style: text.titleMedium,
            ),
            const SizedBox(height: 16),
            StackedBar(
              parts: [
                for (var i = 0; i < entries.length; i++)
                  (entries[i].value.toDouble(), colors[i % colors.length]),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                for (var i = 0; i < entries.length; i++)
                  if (entries[i].value > 0)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          entries[i].key.icon,
                          size: 16,
                          color: colors[i % colors.length],
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${entries[i].key.label} ${entries[i].value}',
                          style: text.labelLarge,
                        ),
                      ],
                    ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class HabitRateRow extends StatelessWidget {
  const HabitRateRow({
    super.key,
    required this.name,
    required this.icon,
    required this.shape,
    required this.rate,
    required this.scheme,
    this.onTap,
  });

  /// Opens the habit; the row then shows a chevron.
  final VoidCallback? onTap;
  final String name;
  final IconData icon;
  final MShape shape;
  final double rate;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
        child: Row(
          children: [
            ShapeIcon(
              shape: shape,
              color: scheme.primaryContainer,
              icon: icon,
              iconColor: scheme.onPrimaryContainer,
              size: 44,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: text.titleSmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        '${(rate * 100).round()}%',
                        style: text.titleSmall!.emphasized.copyWith(
                          color: scheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  WavyLinearProgress(
                    value: rate,
                    color: scheme.primary,
                    trackColor: scheme.primaryContainer,
                    height: 10,
                    strokeWidth: 4,
                    semanticsLabel: 'Consistência de $name',
                  ),
                ],
              ),
            ),
            if (onTap != null) ...[
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right_rounded,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Last seven days of completed tasks. Tapping a bar selects that day and
/// the caption below follows it, so the chart reads as an answer instead of
/// a picture.
class WeekChartCard extends StatefulWidget {
  const WeekChartCard({super.key, required this.week, required this.today});

  /// Oldest first; the last value is today.
  final List<int> week;
  final DateTime today;

  @override
  State<WeekChartCard> createState() => _WeekChartCardState();
}

class _WeekChartCardState extends State<WeekChartCard> {
  late int _selected = widget.week.length - 1;

  DateTime _day(int i) =>
      Dates.addDays(widget.today, i - (widget.week.length - 1));

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final n = widget.week[_selected];
    final day = _day(_selected);
    final when = Dates.sameDay(day, widget.today)
        ? 'Hoje'
        : Dates.weekdayLong(day.weekday);
    final caption = n == 0
        ? '$when, nenhuma tarefa concluída'
        : '$when, $n ${n == 1 ? 'tarefa concluída' : 'tarefas concluídas'}';
    final spec = Motion.effects(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 20, 12, 16),
        child: Column(
          children: [
            SpringBarChart(
              values: widget.week,
              labels: [
                for (var i = 0; i < widget.week.length; i++)
                  Dates.weekdayLetter(_day(i).weekday),
              ],
              highlight: _selected,
              height: 180,
              semanticsLabel: 'Tarefas concluídas por dia',
              onSelected: (i) => setState(() => _selected = i),
            ),
            const SizedBox(height: 12),
            Semantics(
              liveRegion: true,
              child: AnimatedSwitcher(
                duration: spec.duration,
                switchInCurve: spec.curve,
                child: Text(
                  caption,
                  key: ValueKey(_selected),
                  style: text.labelLarge!.copyWith(color: cs.onSurfaceVariant),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
