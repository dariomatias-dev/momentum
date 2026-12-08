import 'package:app_ui/src/components/sheet_spacing.dart';
import 'package:app_ui/src/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Bottom sheet to reorder [items] by dragging. Resolves to the new order,
/// or null when dismissed without saving.
Future<List<T>?> showReorderSheet<T>(
  BuildContext context, {
  required String title,
  required List<T> items,
  required String Function(T) label,
  required Widget Function(T) leading,
}) => showModalBottomSheet<List<T>>(
  context: context,
  useSafeArea: true,
  isScrollControlled: true,
  builder: (_) => _ReorderSheet<T>(
    title: title,
    items: items,
    label: label,
    leading: leading,
  ),
);

class _ReorderSheet<T> extends StatefulWidget {
  const _ReorderSheet({
    required this.title,
    required this.items,
    required this.label,
    required this.leading,
  });

  final String title;
  final List<T> items;
  final String Function(T) label;
  final Widget Function(T) leading;

  @override
  State<_ReorderSheet<T>> createState() => _ReorderSheetState<T>();
}

class _ReorderSheetState<T> extends State<_ReorderSheet<T>> {
  late final _items = [...widget.items];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.8,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 4),
            child: Text(widget.title, style: text.titleLarge),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text(
              'Arraste pela alça para mudar a ordem',
              style: text.bodyMedium!.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
          Flexible(
            child: ReorderableListView.builder(
              shrinkWrap: true,
              buildDefaultDragHandles: false,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _items.length,
              proxyDecorator: (child, _, _) => Material(
                elevation: 6,
                color: cs.card,
                borderRadius: BorderRadius.circular(AppShapes.large),
                child: child,
              ),
              onReorderItem: (from, to) => setState(() {
                _items.insert(to, _items.removeAt(from));
              }),
              itemBuilder: (context, i) {
                final item = _items[i];
                return ListTile(
                  key: ValueKey(item),
                  leading: widget.leading(item),
                  title: Text(
                    widget.label(item),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: ReorderableDragStartListener(
                    index: i,
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(Icons.drag_handle_rounded),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(24, 12, 24, sheetBottomGap(context)),
            child: FilledButton(
              clipBehavior: Clip.antiAlias,
              onPressed: () => Navigator.pop(context, _items),
              child: const Text('Salvar ordem'),
            ),
          ),
        ],
      ),
    );
  }
}
