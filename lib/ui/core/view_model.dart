import 'package:material_ui/material_ui.dart';

/// Base class for screen view models.
///
/// A view model turns repository data into exactly what one screen renders.
/// It listens to its [sources] (repositories), drops its cached state when
/// any of them changes and recomputes it lazily on the next read, so derived
/// data (statistics, groupings, sorting) is computed once per data change,
/// not once per frame or per rebuild.
abstract class ViewModel<S> extends ChangeNotifier {
  ViewModel(List<Listenable> sources) : _sources = sources {
    for (final s in _sources) {
      s.addListener(_invalidate);
    }
  }

  final List<Listenable> _sources;
  S? _state;

  /// The derived screen state, computed on demand and cached.
  S get state => _state ??= compute();

  /// Builds the screen state from the current repository data. Must be pure.
  @protected
  S compute();

  /// Forces a recompute, e.g. after a local UI input such as a search query.
  @protected
  void invalidate() => _invalidate();

  void _invalidate() {
    _state = null;
    notifyListeners();
  }

  @override
  void dispose() {
    for (final s in _sources) {
      s.removeListener(_invalidate);
    }
    super.dispose();
  }
}

/// Creates a [ViewModel] once, rebuilds [builder] when it notifies and
/// disposes it with the widget.
class ViewModelBuilder<VM extends ViewModel<Object?>> extends StatefulWidget {
  const ViewModelBuilder({
    super.key,
    required this.create,
    required this.builder,
  });

  final VM Function(BuildContext context) create;
  final Widget Function(BuildContext context, VM viewModel) builder;

  @override
  State<ViewModelBuilder<VM>> createState() => _ViewModelBuilderState<VM>();
}

class _ViewModelBuilderState<VM extends ViewModel<Object?>>
    extends State<ViewModelBuilder<VM>> {
  VM? _vm;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _vm ??= widget.create(context);
  }

  @override
  void dispose() {
    _vm?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _vm!,
    builder: (context, _) => widget.builder(context, _vm!),
  );
}
