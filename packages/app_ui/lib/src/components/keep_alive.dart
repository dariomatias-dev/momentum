import 'package:flutter/widgets.dart';

/// Keeps a page of a [PageView] or [TabBarView] alive off screen, so its
/// scroll position and state survive switching destinations.
class PageKeepAlive extends StatefulWidget {
  const PageKeepAlive({super.key, required this.child});

  final Widget child;

  @override
  State<PageKeepAlive> createState() => _PageKeepAliveState();
}

class _PageKeepAliveState extends State<PageKeepAlive>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
