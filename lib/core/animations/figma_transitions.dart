import 'package:flutter/material.dart';
import 'package:page_transition/page_transition.dart';
import 'package:flutter_animate/flutter_animate.dart';

class FigmaPageTransitions {
  // Transición principal tipo Figma: fade + scale desde el centro
  static PageTransition<T> fadeScale<T extends Object?>(
    Widget page, {
    RouteSettings? settings,
    Duration duration = const Duration(milliseconds: 400),
  }) {
    return PageTransition<T>(
      type: PageTransitionType.fade,
      child: page,
      settings: settings,
      duration: duration,
      reverseDuration: duration,
      curve: Curves.easeInOutCubicEmphasized,
      childCurrent: page,
      ctx: null,
    );
  }

  // Transición tipo slide desde la derecha con easing suave
  static PageTransition<T> slideFromRight<T extends Object?>(
    Widget page, {
    RouteSettings? settings,
    Duration duration = const Duration(milliseconds: 500),
  }) {
    return PageTransition<T>(
      type: PageTransitionType.rightToLeft,
      child: page,
      settings: settings,
      duration: duration,
      reverseDuration: duration,
      curve: Curves.easeInOutCubicEmphasized,
    );
  }

  // Transición tipo slide desde abajo (para modals)
  static PageTransition<T> slideFromBottom<T extends Object?>(
    Widget page, {
    RouteSettings? settings,
    Duration duration = const Duration(milliseconds: 400),
  }) {
    return PageTransition<T>(
      type: PageTransitionType.bottomToTop,
      child: page,
      settings: settings,
      duration: duration,
      reverseDuration: duration,
      curve: Curves.easeInOutCubicEmphasized,
    );
  }

  // Transición tipo scale (para popups)
  static PageTransition<T> scale<T extends Object?>(
    Widget page, {
    RouteSettings? settings,
    Duration duration = const Duration(milliseconds: 300),
  }) {
    return PageTransition<T>(
      type: PageTransitionType.scale,
      child: page,
      settings: settings,
      duration: duration,
      reverseDuration: duration,
      curve: Curves.easeInOutCubicEmphasized,
      alignment: Alignment.center,
    );
  }

  // Transición personalizada tipo Figma con fade y move up
  static PageRouteBuilder<T> figmaStyle<T extends Object?>(
    Widget page, {
    RouteSettings? settings,
    Duration duration = const Duration(milliseconds: 500),
  }) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      settings: settings,
      transitionDuration: duration,
      reverseTransitionDuration: duration,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(0.0, 0.03); // Ligero movimiento hacia arriba
        const end = Offset.zero;
        const curve = Curves.easeInOutCubicEmphasized;

        var tween = Tween(begin: begin, end: end).chain(
          CurveTween(curve: curve),
        );

        var fadeTween = Tween<double>(begin: 0.0, end: 1.0).chain(
          CurveTween(curve: curve),
        );

        return SlideTransition(
          position: animation.drive(tween),
          child: FadeTransition(
            opacity: animation.drive(fadeTween),
            child: child,
          ),
        );
      },
    );
  }
}

// Widget base para páginas con animaciones automáticas
class FigmaAnimatedPage extends StatelessWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;

  const FigmaAnimatedPage({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 600),
  });

  @override
  Widget build(BuildContext context) {
    return child
        .animate(delay: delay)
        .fadeIn(
          duration: duration,
          curve: Curves.easeInOutCubicEmphasized,
        )
        .slideY(
          begin: 0.03,
          end: 0,
          duration: duration,
          curve: Curves.easeInOutCubicEmphasized,
        );
  }
}

// Botón con animación tipo Figma
class FigmaAnimatedButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final Duration duration;
  final double scaleAmount;

  const FigmaAnimatedButton({
    super.key,
    required this.child,
    this.onPressed,
    this.duration = const Duration(milliseconds: 150),
    this.scaleAmount = 0.95,
  });

  @override
  State<FigmaAnimatedButton> createState() => _FigmaAnimatedButtonState();
}

class _FigmaAnimatedButtonState extends State<FigmaAnimatedButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: widget.scaleAmount,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubicEmphasized,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    _controller.forward();
  }

  void _onTapUp(TapUpDetails details) {
    _controller.reverse();
  }

  void _onTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onTap: widget.onPressed,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: widget.child,
      ),
    );
  }
}