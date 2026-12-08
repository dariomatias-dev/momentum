import 'package:material_ui/material_ui.dart';

/// Animates between themes like [AnimatedTheme], but never interpolates
/// component themes built from state-dependent values.
///
/// `ThemeData.lerp` turns `WidgetStateColor` and `WidgetStateOutlinedBorder`
/// into plain values mid-transition, so chips lose their selected shape and
/// label color and the app bar loses its scrolled-under color. Those themes
/// switch straight to the target while colors elsewhere blend.
///
/// Use with `MaterialApp(themeAnimationDuration: Duration.zero)`, wrapping the
/// app in `builder`.
class AppAnimatedTheme extends ImplicitlyAnimatedWidget {
  const AppAnimatedTheme({
    super.key,
    required this.data,
    required this.child,
    super.duration = Durations.medium1,
    super.curve = Easing.standard,
  });

  final ThemeData data;
  final Widget child;

  @override
  AnimatedWidgetBaseState<AppAnimatedTheme> createState() =>
      _AppAnimatedThemeState();
}

class _AppAnimatedThemeState extends AnimatedWidgetBaseState<AppAnimatedTheme> {
  _StableThemeTween? _data;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _data = visitor(
      _data,
      widget.data,
      (v) => _StableThemeTween(begin: v as ThemeData),
    ) as _StableThemeTween?;
  }

  @override
  Widget build(BuildContext context) =>
      Theme(data: _data!.evaluate(animation), child: widget.child);
}

class _StableThemeTween extends Tween<ThemeData> {
  _StableThemeTween({super.begin});

  @override
  ThemeData lerp(double t) {
    final b = end!;
    if (t >= 1) return b;
    return ThemeData.lerp(
      begin!,
      b,
      t,
    ).copyWith(chipTheme: b.chipTheme, appBarTheme: b.appBarTheme);
  }
}
