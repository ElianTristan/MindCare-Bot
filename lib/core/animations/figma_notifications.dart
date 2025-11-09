import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

// Tipos de notificación
enum FigmaNotificationType {
  success,
  error,
  warning,
  info,
}

// Servicio de notificaciones
class FigmaNotificationService {
  static final FigmaNotificationService _instance = FigmaNotificationService._internal();
  factory FigmaNotificationService() => _instance;
  FigmaNotificationService._internal();

  static OverlayEntry? _currentOverlay;

  static void show({
    required BuildContext context,
    required String title,
    String? subtitle,
    required FigmaNotificationType type,
    Duration duration = const Duration(seconds: 4),
    VoidCallback? onTap,
    bool isDismissible = true,
  }) {
    // Remover notificación actual si existe
    _currentOverlay?.remove();

    final overlay = Overlay.of(context);
    _currentOverlay = OverlayEntry(
      builder: (context) => FigmaNotification(
        title: title,
        subtitle: subtitle,
        type: type,
        onTap: onTap,
        isDismissible: isDismissible,
        onDismiss: () {
          _currentOverlay?.remove();
          _currentOverlay = null;
        },
      ),
    );

    overlay.insert(_currentOverlay!);

    // Auto dismiss
    Future.delayed(duration, () {
      _currentOverlay?.remove();
      _currentOverlay = null;
    });
  }

  static void dismiss() {
    _currentOverlay?.remove();
    _currentOverlay = null;
  }
}

// Widget de notificación
class FigmaNotification extends StatefulWidget {
  final String title;
  final String? subtitle;
  final FigmaNotificationType type;
  final VoidCallback? onTap;
  final VoidCallback? onDismiss;
  final bool isDismissible;

  const FigmaNotification({
    super.key,
    required this.title,
    this.subtitle,
    required this.type,
    this.onTap,
    this.onDismiss,
    this.isDismissible = true,
  });

  @override
  State<FigmaNotification> createState() => _FigmaNotificationState();
}

class _FigmaNotificationState extends State<FigmaNotification>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late AnimationController _scaleController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeInOutCubicEmphasized,
    ));

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.98,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.easeInOut,
    ));

    _slideController.forward();
  }

  @override
  void dispose() {
    _slideController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  void _dismiss() {
    _slideController.reverse().then((_) {
      widget.onDismiss?.call();
    });
  }

  Color get _backgroundColor {
    switch (widget.type) {
      case FigmaNotificationType.success:
        return Colors.green;
      case FigmaNotificationType.error:
        return Colors.red;
      case FigmaNotificationType.warning:
        return Colors.orange;
      case FigmaNotificationType.info:
        return AppColors.primary;
    }
  }

  IconData get _icon {
    switch (widget.type) {
      case FigmaNotificationType.success:
        return Icons.check_circle;
      case FigmaNotificationType.error:
        return Icons.error;
      case FigmaNotificationType.warning:
        return Icons.warning;
      case FigmaNotificationType.info:
        return Icons.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 16,
      left: 16,
      right: 16,
      child: SlideTransition(
        position: _slideAnimation,
        child: AnimatedBuilder(
          animation: _scaleAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: GestureDetector(
                onTap: widget.onTap,
                onTapDown: (_) => _scaleController.forward(),
                onTapUp: (_) => _scaleController.reverse(),
                onTapCancel: () => _scaleController.reverse(),
                child: widget.isDismissible
                    ? Dismissible(
                        key: UniqueKey(),
                        direction: DismissDirection.up,
                        onDismissed: (_) => _dismiss(),
                        child: _buildNotificationContent(),
                      )
                    : _buildNotificationContent(),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildNotificationContent() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _backgroundColor.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _icon,
              color: Colors.white,
              size: 24,
            ),
          )
              .animate()
              .scale(
                delay: 200.ms,
                duration: 400.ms,
                curve: Curves.elasticOut,
              )
              .fadeIn(delay: 200.ms, duration: 400.ms),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.title,
                  style: AppTextStyles.title.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 300.ms, duration: 400.ms)
                    .slideX(
                      begin: 0.2,
                      delay: 300.ms,
                      duration: 400.ms,
                      curve: Curves.easeInOutCubicEmphasized,
                    ),

                if (widget.subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    widget.subtitle!,
                    style: AppTextStyles.body.copyWith(
                      color: Colors.white.withOpacity(0.9),
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 400.ms, duration: 400.ms)
                      .slideX(
                        begin: 0.2,
                        delay: 400.ms,
                        duration: 400.ms,
                        curve: Curves.easeInOutCubicEmphasized,
                      ),
                ],
              ],
            ),
          ),

          if (widget.isDismissible)
            GestureDetector(
              onTap: _dismiss,
              child: Container(
                padding: const EdgeInsets.all(8),
                child: Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            )
                .animate()
                .fadeIn(delay: 500.ms, duration: 400.ms)
                .scale(delay: 500.ms, duration: 400.ms),
        ],
      ),
    );
  }
}

// Toast simple
class FigmaToast {
  static void show({
    required BuildContext context,
    required String message,
    FigmaNotificationType type = FigmaNotificationType.info,
    Duration duration = const Duration(seconds: 2),
  }) {
    final overlay = Overlay.of(context);
    late OverlayEntry overlayEntry;

    overlayEntry = OverlayEntry(
      builder: (context) => _FigmaToastWidget(
        message: message,
        type: type,
        onDismiss: () => overlayEntry.remove(),
      ),
    );

    overlay.insert(overlayEntry);

    Future.delayed(duration, () {
      overlayEntry.remove();
    });
  }
}

class _FigmaToastWidget extends StatefulWidget {
  final String message;
  final FigmaNotificationType type;
  final VoidCallback onDismiss;

  const _FigmaToastWidget({
    required this.message,
    required this.type,
    required this.onDismiss,
  });

  @override
  State<_FigmaToastWidget> createState() => _FigmaToastWidgetState();
}

class _FigmaToastWidgetState extends State<_FigmaToastWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubicEmphasized,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color get _backgroundColor {
    switch (widget.type) {
      case FigmaNotificationType.success:
        return Colors.green;
      case FigmaNotificationType.error:
        return Colors.red;
      case FigmaNotificationType.warning:
        return Colors.orange;
      case FigmaNotificationType.info:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: MediaQuery.of(context).padding.bottom + 100,
      left: 24,
      right: 24,
      child: SlideTransition(
        position: _slideAnimation,
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 16,
            ),
            decoration: BoxDecoration(
              color: _backgroundColor,
              borderRadius: BorderRadius.circular(50),
              boxShadow: [
                BoxShadow(
                  color: _backgroundColor.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Text(
              widget.message,
              style: AppTextStyles.body.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

// Dialog con animaciones Figma
class FigmaDialog extends StatefulWidget {
  final String title;
  final String? content;
  final Widget? customContent;
  final String? primaryButtonText;
  final String? secondaryButtonText;
  final VoidCallback? onPrimaryPressed;
  final VoidCallback? onSecondaryPressed;
  final bool barrierDismissible;

  const FigmaDialog({
    super.key,
    required this.title,
    this.content,
    this.customContent,
    this.primaryButtonText,
    this.secondaryButtonText,
    this.onPrimaryPressed,
    this.onSecondaryPressed,
    this.barrierDismissible = true,
  });

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    String? content,
    Widget? customContent,
    String? primaryButtonText,
    String? secondaryButtonText,
    VoidCallback? onPrimaryPressed,
    VoidCallback? onSecondaryPressed,
    bool barrierDismissible = true,
  }) {
    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierColor: Colors.black.withOpacity(0.6),
      builder: (context) => FigmaDialog(
        title: title,
        content: content,
        customContent: customContent,
        primaryButtonText: primaryButtonText,
        secondaryButtonText: secondaryButtonText,
        onPrimaryPressed: onPrimaryPressed,
        onSecondaryPressed: onSecondaryPressed,
        barrierDismissible: barrierDismissible,
      ),
    );
  }

  @override
  State<FigmaDialog> createState() => _FigmaDialogState();
}

class _FigmaDialogState extends State<FigmaDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubicEmphasized,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          contentPadding: EdgeInsets.zero,
          content: Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.title,
                  style: AppTextStyles.display.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 200.ms, duration: 400.ms)
                    .slideY(
                      begin: 0.2,
                      delay: 200.ms,
                      duration: 400.ms,
                      curve: Curves.easeInOutCubicEmphasized,
                    ),

                const SizedBox(height: 16),

                if (widget.content != null)
                  Text(
                    widget.content!,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 400.ms, duration: 400.ms)
                      .slideY(
                        begin: 0.2,
                        delay: 400.ms,
                        duration: 400.ms,
                        curve: Curves.easeInOutCubicEmphasized,
                      ),

                if (widget.customContent != null)
                  widget.customContent!
                      .animate()
                      .fadeIn(delay: 400.ms, duration: 400.ms)
                      .slideY(
                        begin: 0.2,
                        delay: 400.ms,
                        duration: 400.ms,
                        curve: Curves.easeInOutCubicEmphasized,
                      ),

                const SizedBox(height: 24),

                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (widget.secondaryButtonText != null) ...[
                      TextButton(
                        onPressed: widget.onSecondaryPressed ??
                            () => Navigator.of(context).pop(),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                        ),
                        child: Text(
                          widget.secondaryButtonText!,
                          style: AppTextStyles.button.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                          .animate()
                          .fadeIn(delay: 600.ms, duration: 400.ms)
                          .slideX(
                            begin: 0.2,
                            delay: 600.ms,
                            duration: 400.ms,
                            curve: Curves.easeInOutCubicEmphasized,
                          ),
                      const SizedBox(width: 12),
                    ],

                    if (widget.primaryButtonText != null)
                      ElevatedButton(
                        onPressed: widget.onPrimaryPressed ??
                            () => Navigator.of(context).pop(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          widget.primaryButtonText!,
                          style: AppTextStyles.button.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                          .animate()
                          .fadeIn(delay: 700.ms, duration: 400.ms)
                          .slideX(
                            begin: 0.2,
                            delay: 700.ms,
                            duration: 400.ms,
                            curve: Curves.easeInOutCubicEmphasized,
                          ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}