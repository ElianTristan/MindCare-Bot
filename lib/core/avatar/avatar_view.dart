import 'package:flutter/material.dart';
import 'avatar_scope.dart';

/// Widget that renders the current avatar and updates automatically when
/// the [AvatarController] changes.
class AvatarView extends StatelessWidget {
  final double size;
  final BoxShape shape;
  final Color? backgroundColor;

  const AvatarView({
    super.key,
    this.size = 112,
    this.shape = BoxShape.circle,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final controller = AvatarScope.of(context);
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        Widget buildFallback() {
          final key = controller.currentKey;
          final emoji = switch (key) {
            'principal' => '🙂',
            'feliz' => '🙂',
            'triste' => '😢',
            'pensativo' => '🤔',
            'entusiasta' => '⚡️',
            'dormir_mejor' => '😴',
            'concentracion' => '🎯',
            'falta_de_motivacion' => '🪫',
            'estres' => '😵‍💫',
            _ => '🙂',
          };
          return Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: backgroundColor ?? Colors.transparent,
              shape: shape,
              border: Border.all(color: Colors.black12),
            ),
            alignment: Alignment.center,
            child: Text(
              emoji,
              style: TextStyle(fontSize: size * 0.5),
            ),
          );
        }

        final avatarImage = Image.asset(
          controller.currentAsset,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return buildFallback();
          },
        );

        if (shape == BoxShape.circle || backgroundColor != null) {
          return Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: backgroundColor,
              shape: shape,
            ),
            clipBehavior: Clip.antiAlias,
            child: avatarImage,
          );
        }

        return SizedBox(
          width: size,
          height: size,
          child: avatarImage,
        );
      },
    );
  }
}
