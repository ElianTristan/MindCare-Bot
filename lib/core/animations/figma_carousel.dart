import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// FigmaCarousel
/// - Reusable carousel that supports horizontal and vertical axes
/// - Applies scale + opacity transform to items based on page offset
/// - Preserves ability to use existing animated children inside items
class FigmaCarousel extends StatefulWidget {
  final Axis axis;
  final double viewportFraction;
  final List<Widget> children;
  final PageController? controller;
  final ValueChanged<int>? onPageChanged;

  const FigmaCarousel({
    super.key,
    this.axis = Axis.horizontal,
    this.viewportFraction = 0.82,
    required this.children,
    this.controller,
    this.onPageChanged,
  });

  @override
  State<FigmaCarousel> createState() => _FigmaCarouselState();
}

class _FigmaCarouselState extends State<FigmaCarousel> {
  late PageController _controller;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? PageController(viewportFraction: widget.viewportFraction);
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.axis == Axis.horizontal ? 220 : null,
      child: PageView.builder(
        controller: _controller,
        scrollDirection: widget.axis,
        itemCount: widget.children.length,
        onPageChanged: widget.onPageChanged,
        itemBuilder: (context, index) {
          return AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              double page = 0.0;
              try {
                page = _controller.page ?? _controller.initialPage.toDouble();
              } catch (_) {
                page = _controller.initialPage.toDouble();
              }

              final diff = (page - index).abs();
              // scale between 0.9 and 1.0
              final scale = (1 - (diff * 0.12)).clamp(0.88, 1.0).toDouble();
              final opacity = (1 - (diff * 0.25)).clamp(0.6, 1.0).toDouble();

              return Transform.scale(
                scale: scale,
                child: Opacity(
                  opacity: opacity,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: widget.axis == Axis.horizontal ? 8 : 0,
                      vertical: widget.axis == Axis.vertical ? 8 : 12,
                    ),
                    child: child,
                  ),
                ),
              );
            },
            child: widget.children[index]
                .animate()
                .fadeIn(duration: 400.ms)
                .moveY(begin: 8, duration: 400.ms),
          );
        },
      ),
    );
  }
}
