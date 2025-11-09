import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

// Container con animación tipo Figma
class FigmaCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final Color? backgroundColor;
  final double borderRadius;
  final List<BoxShadow>? boxShadow;
  final Duration delay;
  final int index;

  const FigmaCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.backgroundColor,
    this.borderRadius = 16,
    this.boxShadow,
    this.delay = Duration.zero,
    this.index = 0,
  });

  @override
  Widget build(BuildContext context) {
    return AnimationConfiguration.staggeredList(
      position: index,
      duration: const Duration(milliseconds: 600),
      delay: delay,
      child: SlideAnimation(
        verticalOffset: 20.0,
        curve: Curves.easeInOutCubicEmphasized,
        child: FadeInAnimation(
          curve: Curves.easeInOutCubicEmphasized,
          child: Container(
            padding: padding ?? const EdgeInsets.all(20),
            margin: margin ?? const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            decoration: BoxDecoration(
              color: backgroundColor ?? Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(borderRadius),
              boxShadow: boxShadow ?? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 1,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

// Texto con animación tipo Figma
class FigmaText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final Duration delay;
  final int index;
  final TextAlign? textAlign;

  const FigmaText({
    super.key,
    required this.text,
    this.style,
    this.delay = Duration.zero,
    this.index = 0,
    this.textAlign,
  });

  @override
  Widget build(BuildContext context) {
    return AnimationConfiguration.staggeredList(
      position: index,
      duration: const Duration(milliseconds: 800),
      delay: delay,
      child: SlideAnimation(
        verticalOffset: 15.0,
        curve: Curves.easeInOutCubicEmphasized,
        child: FadeInAnimation(
          curve: Curves.easeInOutCubicEmphasized,
          child: Text(
            text,
            style: style,
            textAlign: textAlign,
          ),
        ),
      ),
    );
  }
}

// List con animaciones escalonadas tipo Figma
class FigmaListView extends StatelessWidget {
  final int itemCount;
  final Widget Function(BuildContext, int) itemBuilder;
  final ScrollPhysics? physics;
  final EdgeInsets? padding;

  const FigmaListView({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.physics,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return AnimationLimiter(
      child: ListView.builder(
        physics: physics ?? const BouncingScrollPhysics(),
        padding: padding,
        itemCount: itemCount,
        itemBuilder: (context, index) {
          return AnimationConfiguration.staggeredList(
            position: index,
            duration: const Duration(milliseconds: 600),
            delay: Duration(milliseconds: index * 100),
            child: SlideAnimation(
              verticalOffset: 30.0,
              curve: Curves.easeInOutCubicEmphasized,
              child: FadeInAnimation(
                curve: Curves.easeInOutCubicEmphasized,
                child: itemBuilder(context, index),
              ),
            ),
          );
        },
      ),
    );
  }
}

// Grid con animaciones escalonadas tipo Figma
class FigmaGridView extends StatelessWidget {
  final int itemCount;
  final Widget Function(BuildContext, int) itemBuilder;
  final int crossAxisCount;
  final double mainAxisSpacing;
  final double crossAxisSpacing;
  final double childAspectRatio;
  final EdgeInsets? padding;

  const FigmaGridView({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.crossAxisCount = 2,
    this.mainAxisSpacing = 16,
    this.crossAxisSpacing = 16,
    this.childAspectRatio = 1.0,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return AnimationLimiter(
      child: GridView.builder(
        physics: const BouncingScrollPhysics(),
        padding: padding,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          mainAxisSpacing: mainAxisSpacing,
          crossAxisSpacing: crossAxisSpacing,
          childAspectRatio: childAspectRatio,
        ),
        itemCount: itemCount,
        itemBuilder: (context, index) {
          return AnimationConfiguration.staggeredGrid(
            position: index,
            duration: const Duration(milliseconds: 600),
            columnCount: crossAxisCount,
            child: ScaleAnimation(
              curve: Curves.easeInOutCubicEmphasized,
              child: FadeInAnimation(
                curve: Curves.easeInOutCubicEmphasized,
                child: itemBuilder(context, index),
              ),
            ),
          );
        },
      ),
    );
  }
}

// AppBar con animación tipo Figma
class FigmaAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final Widget? leading;
  final bool centerTitle;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double elevation;
  final Duration animationDelay;

  const FigmaAppBar({
    super.key,
    required this.title,
    this.actions,
    this.leading,
    this.centerTitle = true,
    this.backgroundColor,
    this.foregroundColor,
    this.elevation = 0,
    this.animationDelay = Duration.zero,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title)
          .animate(delay: animationDelay)
          .fadeIn(
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeInOutCubicEmphasized,
          )
          .slideY(
            begin: -0.1,
            end: 0,
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeInOutCubicEmphasized,
          ),
      actions: actions?.map((action) {
        return action
            .animate(delay: animationDelay + 100.ms)
            .fadeIn(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOutCubicEmphasized,
            )
            .scale(
              begin: const Offset(0.8, 0.8),
              end: const Offset(1.0, 1.0),
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOutCubicEmphasized,
            );
      }).toList(),
      leading: leading
          ?.animate(delay: animationDelay)
          .fadeIn(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOutCubicEmphasized,
          )
          .scale(
            begin: const Offset(0.8, 0.8),
            end: const Offset(1.0, 1.0),
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOutCubicEmphasized,
          ),
      centerTitle: centerTitle,
      backgroundColor: backgroundColor ?? Colors.transparent,
      foregroundColor: foregroundColor,
      elevation: elevation,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

// Botón con animación tipo Figma
class FigmaButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final EdgeInsets padding;
  final double borderRadius;
  final Duration animationDelay;
  final int index;
  final IconData? icon;

  const FigmaButton({
    super.key,
    required this.text,
    this.onPressed,
    this.backgroundColor,
    this.foregroundColor,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
    this.borderRadius = 12,
    this.animationDelay = Duration.zero,
    this.index = 0,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    Widget buttonChild = icon != null
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon),
              const SizedBox(width: 8),
              Text(text),
            ],
          )
        : Text(text);

    return AnimationConfiguration.staggeredList(
      position: index,
      duration: const Duration(milliseconds: 600),
      delay: animationDelay,
      child: SlideAnimation(
        verticalOffset: 20.0,
        curve: Curves.easeInOutCubicEmphasized,
        child: FadeInAnimation(
          curve: Curves.easeInOutCubicEmphasized,
          child: ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: backgroundColor ?? Theme.of(context).primaryColor,
              foregroundColor: foregroundColor ?? Colors.white,
              padding: padding,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius),
              ),
              elevation: 4,
              shadowColor: Colors.black.withOpacity(0.15),
            ),
            child: buttonChild,
          )
              .animate()
              .scale(
                begin: const Offset(1.0, 1.0),
                end: const Offset(1.05, 1.05),
                duration: const Duration(milliseconds: 100),
                curve: Curves.easeInOutCubicEmphasized,
              )
              .then()
              .scale(
                begin: const Offset(1.05, 1.05),
                end: const Offset(1.0, 1.0),
                duration: const Duration(milliseconds: 100),
                curve: Curves.easeInOutCubicEmphasized,
              ),
        ),
      ),
    );
  }
}

// Icon Button con animación tipo Figma
class FigmaIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final Color? color;
  final Color? backgroundColor;
  final double size;
  final Duration animationDelay;
  final int index;

  const FigmaIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.color,
    this.backgroundColor,
    this.size = 24,
    this.animationDelay = Duration.zero,
    this.index = 0,
  });

  @override
  Widget build(BuildContext context) {
    return AnimationConfiguration.staggeredList(
      position: index,
      duration: const Duration(milliseconds: 400),
      delay: animationDelay,
      child: ScaleAnimation(
        curve: Curves.easeInOutCubicEmphasized,
        child: FadeInAnimation(
          curve: Curves.easeInOutCubicEmphasized,
          child: Container(
            decoration: BoxDecoration(
              color: backgroundColor ?? Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: Icon(icon, size: size),
              onPressed: onPressed,
              color: color,
            )
                .animate()
                .scale(
                  begin: const Offset(1.0, 1.0),
                  end: const Offset(1.1, 1.1),
                  duration: const Duration(milliseconds: 100),
                  curve: Curves.easeInOutCubicEmphasized,
                )
                .then()
                .scale(
                  begin: const Offset(1.1, 1.1),
                  end: const Offset(1.0, 1.0),
                  duration: const Duration(milliseconds: 100),
                  curve: Curves.easeInOutCubicEmphasized,
                ),
          ),
        ),
      ),
    );
  }
}