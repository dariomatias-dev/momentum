import 'package:flutter/widgets.dart';

/// Space under the last element of a bottom sheet: [gap] plus the system
/// navigation area, so content never touches the gesture bar. With the
/// keyboard open the system area is already covered, so only [gap] remains.
double sheetBottomGap(BuildContext context, [double gap = 24]) {
  final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
  return gap + (keyboard ? 0 : MediaQuery.viewPaddingOf(context).bottom);
}
