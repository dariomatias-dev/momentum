import 'package:app_ui/app_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:momentum/domain/insights.dart';

/// The signature element: a filled brand card with a wavy progress ring
/// around a shape that grows more "energetic" as the day fills up.
class TodayProgressHero extends StatelessWidget {
  const TodayProgressHero({
    super.key,
    required this.progress,
    required this.momentum,
  });

  final Progress progress;
  final int momentum;

  MShape get _shape {
    final r = progress.ratio;
    if (progress.isComplete) return MShape.sunny;
    if (r >= 0.5) return MShape.cookie12;
    return MShape.cookie9;
  }

  String get _message {
    final r = progress.ratio;
    if (progress.total == 0) return 'Nada agendado. Dia livre para avançar.';
    if (progress.isComplete) return 'Dia completo! Você manteve o ritmo.';
    if (r >= 0.66) return 'Reta final — falta pouco.';
    if (r >= 0.33) return 'Bom ritmo. Continue assim.';
    if (r > 0) return 'Começou! Cada passo conta.';
    return 'Um passo de cada vez.';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final fg = HeroSurface.foreground(cs);
    final effects = Motion.effectsSlow(context);

    return ShapeConfetti(
      play: progress.isComplete,
      colors: [
        fg,
        cs.inversePrimary,
        cs.tertiaryContainer,
        cs.secondaryContainer,
        cs.inversePrimary,
      ],
      child: HeroSurface(
        primaryShape: _shape,
        padding: const EdgeInsets.fromLTRB(24, 24, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Progresso de hoje',
                        style: text.labelLarge!.copyWith(
                          color: fg.withValues(alpha: 0.8),
                        ),
                      ),
                      const SizedBox(height: 4),
                      AnimatedNumber(
                        value: (progress.ratio * 100).round(),
                        suffix: '%',
                        style: text.displayMedium!.copyWith(
                          color: fg,
                          fontWeight: FontWeight.w700,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 6),
                      AnimatedSwitcher(
                        duration: effects.duration,
                        child: Text(
                          _message,
                          key: ValueKey(_message),
                          style: text.bodyMedium!.copyWith(
                            color: fg.withValues(alpha: 0.9),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                WavyCircularProgress(
                  value: progress.ratio,
                  size: 112,
                  strokeWidth: 8,
                  amplitude: progress.isComplete ? 0 : 2.5,
                  waves: 10,
                  color: fg,
                  trackColor: fg.withValues(alpha: 0.22),
                  semanticsLabel: 'Progresso do dia',
                  child: AnimatedShape(
                    shape: _shape,
                    color: fg.withValues(alpha: 0.16),
                    size: 70,
                    rotation: progress.ratio * 0.25,
                    child: Text(
                      '${progress.done}/${progress.total}',
                      style: text.titleMedium!.copyWith(
                        color: fg,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Flexible(
                  child: StatusPill(
                    icon: Icons.task_alt_rounded,
                    label: '${progress.done} de ${progress.total} itens',
                    foreground: fg,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: StatusPill(
                    icon: Icons.bolt_rounded,
                    label: 'Momentum $momentum',
                    foreground: fg,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
