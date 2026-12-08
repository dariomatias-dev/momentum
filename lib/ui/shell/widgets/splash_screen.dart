import 'package:app_ui/app_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Launch screen: continues the native splash (same canvas and centred mark)
/// with a short reveal while the repositories load.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Durations.extralong1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _c.value = 1;
    } else if (!_c.isAnimating && _c.value == 0) {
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
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final mark = CurvedAnimation(
      parent: _c,
      curve: const Interval(0, 0.7),
    ).drive(CurveTween(curve: MotionTokens.spatialFast));
    final check = CurvedAnimation(
      parent: _c,
      curve: const Interval(0.25, 0.75, curve: Easing.emphasizedDecelerate),
    );
    final word = CurvedAnimation(
      parent: _c,
      curve: const Interval(0.4, 1, curve: Easing.emphasizedDecelerate),
    );

    return Scaffold(
      backgroundColor: cs.canvas,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, _) => Transform.rotate(
                angle: (1 - mark.value) * -0.35,
                child: Transform.scale(
                  scale: 0.85 + 0.15 * mark.value,
                  child: AppLogo(size: 96, progress: check.value),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: MediaQuery.sizeOf(context).height / 2 + 72,
            child: FadeTransition(
              opacity: word,
              child: SlideTransition(
                position: Tween(
                  begin: const Offset(0, 0.4),
                  end: Offset.zero,
                ).animate(word),
                child: Column(
                  children: [
                    Text(
                      'Momentum',
                      textAlign: TextAlign.center,
                      style: text.headlineMedium!.emphasized,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tarefas, hábitos e ritmo',
                      textAlign: TextAlign.center,
                      style: text.bodyMedium!.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 48 + MediaQuery.paddingOf(context).bottom,
            child: FadeTransition(
              opacity: word,
              child: Center(
                child: SizedBox(
                  width: 72,
                  child: LinearProgressIndicator(
                    minHeight: 4,
                    borderRadius: BorderRadius.circular(AppShapes.full),
                    backgroundColor: cs.primaryContainer.withValues(alpha: 0.5),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
