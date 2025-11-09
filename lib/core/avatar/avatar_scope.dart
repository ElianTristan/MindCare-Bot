import 'package:flutter/widgets.dart';
import 'avatar_controller.dart';

/// InheritedNotifier to expose [AvatarController] down the widget tree
/// without adding extra dependencies.
class AvatarScope extends InheritedNotifier<AvatarController> {
  const AvatarScope({
    super.key,
    required AvatarController controller,
    required Widget child,
  }) : super(notifier: controller, child: child);

  static AvatarController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AvatarScope>();
    assert(scope != null, 'AvatarScope not found in widget tree');
    return scope!.notifier!;
  }
}
