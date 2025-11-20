import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:getwidget/getwidget.dart';
import 'package:shimmer/shimmer.dart';

/// Botón animado premium con micro-interacciones
class AnimatedPremiumButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool isPrimary;
  final EdgeInsets? padding;

  const AnimatedPremiumButton({
    super.key,
    required this.text,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.isPrimary = true,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return GFButton(
      onPressed: isLoading ? null : onPressed,
      text: isLoading ? '' : text,
      icon: isLoading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : (icon != null ? Icon(icon, size: 20) : null),
      type: isPrimary ? GFButtonType.solid : GFButtonType.outline2x,
      shape: GFButtonShape.pills,
      size: GFSize.LARGE,
      fullWidthButton: true,
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
    )
        .animate(
          onPlay: (controller) => controller.repeat(reverse: true),
        )
        .shimmer(
          duration: 2000.ms,
          color: Colors.white.withOpacity(0.1),
        )
        .then()
        .scaleXY(
          begin: 1.0,
          end: 1.02,
          duration: 1500.ms,
          curve: Curves.easeInOut,
        );
  }
}

/// Card con shimmer effect y animación de entrada
class AnimatedPremiumCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets? padding;
  final Color? color;
  final int delay;

  const AnimatedPremiumCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.color,
    this.delay = 0,
  });

  @override
  Widget build(BuildContext context) {
    return GFCard(
      elevation: 2,
      padding: padding ?? const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      color: color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      content: child,
    )
        .animate()
        .fadeIn(duration: 500.ms, delay: Duration(milliseconds: delay))
        .slideY(
          begin: 0.2,
          end: 0,
          duration: 500.ms,
          delay: Duration(milliseconds: delay),
          curve: Curves.easeOutCubic,
        )
        .then()
        .shimmer(
          duration: 3000.ms,
          delay: Duration(milliseconds: delay + 500),
          color: Colors.white.withOpacity(0.05),
        );
  }
}

/// Avatar con efecto de pulso
class AnimatedAvatarPulse extends StatelessWidget {
  final String? imageUrl;
  final String initials;
  final double size;
  final Color? backgroundColor;

  const AnimatedAvatarPulse({
    super.key,
    this.imageUrl,
    required this.initials,
    this.size = 50,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Efecto de pulso en el fondo
        Container(
          width: size + 8,
          height: size + 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: (backgroundColor ?? Theme.of(context).colorScheme.primary)
                .withOpacity(0.2),
          ),
        )
            .animate(
              onPlay: (controller) => controller.repeat(),
            )
            .scaleXY(
              begin: 1.0,
              end: 1.2,
              duration: 2000.ms,
              curve: Curves.easeInOut,
            )
            .fade(begin: 0.3, end: 0.0, duration: 2000.ms),

        // Avatar principal
        GFAvatar(
          backgroundImage: imageUrl != null ? NetworkImage(imageUrl!) : null,
          backgroundColor: backgroundColor ?? Theme.of(context).colorScheme.primary,
          radius: size / 2,
          child: imageUrl == null
              ? Text(
                  initials,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: size * 0.4,
                    fontWeight: FontWeight.bold,
                  ),
                )
              : null,
        )
            .animate()
            .fadeIn(duration: 600.ms)
            .scaleXY(begin: 0.8, end: 1.0, duration: 600.ms, curve: Curves.easeOutBack),
      ],
    );
  }
}

/// Lista con skeleton loading
class AnimatedSkeletonList extends StatelessWidget {
  final int itemCount;
  final double? itemHeight;

  const AnimatedSkeletonList({
    super.key,
    this.itemCount = 5,
    this.itemHeight = 80,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: itemCount,
      padding: const EdgeInsets.all(16),
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Container(
              height: itemHeight,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        )
            .animate()
            .fadeIn(
              duration: 400.ms,
              delay: Duration(milliseconds: index * 100),
            )
            .slideX(
              begin: -0.2,
              end: 0,
              duration: 400.ms,
              delay: Duration(milliseconds: index * 100),
            );
      },
    );
  }
}

/// Badge con animación de bounce
class AnimatedBadge extends StatelessWidget {
  final String text;
  final Color? color;
  final int? count;

  const AnimatedBadge({
    super.key,
    required this.text,
    this.color,
    this.count,
  });

  @override
  Widget build(BuildContext context) {
    return GFBadge(
      text: count != null ? count.toString() : text,
      color: color ?? Theme.of(context).colorScheme.primary,
      shape: GFBadgeShape.pills,
      size: GFSize.SMALL,
    )
        .animate(
          onPlay: (controller) => controller.repeat(),
        )
        .scaleXY(
          begin: 1.0,
          end: 1.1,
          duration: 1000.ms,
          curve: Curves.easeInOut,
        )
        .then()
        .scaleXY(
          begin: 1.1,
          end: 1.0,
          duration: 1000.ms,
          curve: Curves.easeInOut,
        );
  }
}

/// Toast animado premium
void showAnimatedToast(
  BuildContext context, {
  required String message,
  bool isSuccess = true,
  Duration duration = const Duration(seconds: 3),
}) {
  GFToast.showToast(
    message,
    context,
    toastPosition: GFToastPosition.BOTTOM,
    toastDuration: duration.inSeconds,
    backgroundColor: isSuccess ? Colors.green[600] : Colors.red[600],
    trailing: Icon(
      isSuccess ? Icons.check_circle : Icons.error,
      color: Colors.white,
    ),
  );
}

/// Progress bar animado
class AnimatedProgressBar extends StatelessWidget {
  final double value; // 0.0 a 1.0
  final String? label;
  final Color? color;

  const AnimatedProgressBar({
    super.key,
    required this.value,
    this.label,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
        ],
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: GFProgressBar(
            percentage: value,
            lineHeight: 10,
            backgroundColor: Colors.grey[200] ?? Colors.grey.shade200,
            progressBarColor: color ?? Theme.of(context).colorScheme.primary,
            animation: true,
            animationDuration: 1000,
          ),
        )
            .animate()
            .fadeIn(duration: 600.ms)
            .slideX(begin: -0.3, end: 0, duration: 600.ms),
      ],
    );
  }
}

/// Checkbox animado con wave effect
class AnimatedCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool?>? onChanged;
  final String? label;

  const AnimatedCheckbox({
    super.key,
    required this.value,
    this.onChanged,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    return GFCheckboxListTile(
      value: value,
      onChanged: onChanged,
      title: label != null ? Text(label!) : null,
      size: 25,
      activeBgColor: Theme.of(context).colorScheme.primary,
      type: GFCheckboxType.circle,
    )
        .animate(
          target: value ? 1 : 0,
        )
        .scaleXY(
          begin: 1.0,
          end: 1.1,
          duration: 200.ms,
          curve: Curves.easeOutBack,
        )
        .then()
        .scaleXY(
          begin: 1.1,
          end: 1.0,
          duration: 200.ms,
          curve: Curves.easeInBack,
        );
  }
}

/// Shimmer loading para texto
class ShimmerText extends StatelessWidget {
  final double width;
  final double height;
  final BorderRadius? borderRadius;

  const ShimmerText({
    super.key,
    required this.width,
    this.height = 14,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: borderRadius ?? BorderRadius.circular(4),
        ),
      ),
    );
  }
}

/// Floating Action Button con wave effect
class AnimatedFAB extends StatelessWidget {
  final VoidCallback onPressed;
  final IconData icon;
  final String? label;

  const AnimatedFAB({
    super.key,
    required this.onPressed,
    required this.icon,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    if (label != null) {
      return GFButton(
        onPressed: onPressed,
        text: label!,
        icon: Icon(icon, color: Colors.white),
        type: GFButtonType.solid,
        shape: GFButtonShape.pills,
        size: GFSize.LARGE,
      )
          .animate(
            onPlay: (controller) => controller.repeat(reverse: true),
          )
          .moveY(
            begin: 0,
            end: -8,
            duration: 2000.ms,
            curve: Curves.easeInOut,
          )
          .then()
          .shimmer(
            duration: 2000.ms,
            color: Colors.white.withOpacity(0.2),
          );
    }

    return FloatingActionButton(
      onPressed: onPressed,
      child: Icon(icon),
    )
        .animate(
          onPlay: (controller) => controller.repeat(reverse: true),
        )
        .scaleXY(
          begin: 1.0,
          end: 1.05,
          duration: 1500.ms,
          curve: Curves.easeInOut,
        )
        .then()
        .shimmer(
          duration: 2000.ms,
          color: Colors.white.withOpacity(0.2),
        );
  }
}
