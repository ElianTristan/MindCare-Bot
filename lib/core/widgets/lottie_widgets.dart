import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

/// Widget de animación Lottie para estados de carga
class LottieLoadingWidget extends StatelessWidget {
  final double size;
  final String? message;

  const LottieLoadingWidget({
    super.key,
    this.size = 120,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: Lottie.asset(
            'assets/lottie/loading.json',
            fit: BoxFit.contain,
          ),
        ),
        if (message != null) ...[
          const SizedBox(height: 16),
          Text(
            message!,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

/// Widget de animación Lottie para success
class LottieSuccessWidget extends StatelessWidget {
  final double size;
  final String? message;
  final VoidCallback? onComplete;

  const LottieSuccessWidget({
    super.key,
    this.size = 200,
    this.message,
    this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: Lottie.asset(
            'assets/lottie/success.json',
            repeat: false,
            fit: BoxFit.contain,
            onLoaded: (composition) {
              if (onComplete != null) {
                Future.delayed(composition.duration, onComplete!);
              }
            },
          ),
        ),
        if (message != null) ...[
          const SizedBox(height: 16),
          Text(
            message!,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.green[700],
                  fontWeight: FontWeight.w600,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

/// Widget de animación Lottie para errores
class LottieErrorWidget extends StatelessWidget {
  final double size;
  final String? message;
  final VoidCallback? onRetry;

  const LottieErrorWidget({
    super.key,
    this.size = 200,
    this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: Lottie.asset(
            'assets/lottie/error.json',
            repeat: false,
            fit: BoxFit.contain,
          ),
        ),
        if (message != null) ...[
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              message!,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.red[700],
                  ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
        if (onRetry != null) ...[
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[700],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 32,
                vertical: 12,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Widget de animación Lottie para estados vacíos
class LottieEmptyStateWidget extends StatelessWidget {
  final String animationPath;
  final String title;
  final String? subtitle;
  final Widget? action;
  final double size;

  const LottieEmptyStateWidget({
    super.key,
    required this.animationPath,
    required this.title,
    this.subtitle,
    this.action,
    this.size = 200,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: size,
              height: size,
              child: Lottie.asset(
                animationPath,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: 24),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Indicador de typing para chat
class LottieTypingIndicator extends StatelessWidget {
  final double size;

  const LottieTypingIndicator({
    super.key,
    this.size = 60,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 0.4,
      child: Lottie.asset(
        'assets/lottie/thinking.json',
        fit: BoxFit.contain,
      ),
    );
  }
}

/// Transición de página con Lottie
class LottiePageTransition extends PageRouteBuilder {
  final Widget child;

  LottiePageTransition({required this.child})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => child,
          transitionDuration: const Duration(milliseconds: 600),
          reverseTransitionDuration: const Duration(milliseconds: 400),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            // Slide from right with fade
            const begin = Offset(1.0, 0.0);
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

/// Dialogo con animación Lottie
Future<void> showLottieDialog({
  required BuildContext context,
  required String animationPath,
  required String title,
  String? message,
  bool dismissible = true,
  Duration? autoDismissDuration,
}) async {
  final dialog = Dialog(
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(24),
    ),
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 150,
            height: 150,
            child: Lottie.asset(
              animationPath,
              fit: BoxFit.contain,
              repeat: autoDismissDuration == null,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
            textAlign: TextAlign.center,
          ),
          if (message != null) ...[
            const SizedBox(height: 8),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    ),
  );

  if (autoDismissDuration != null) {
    showDialog(
      context: context,
      barrierDismissible: dismissible,
      builder: (context) => dialog,
    );
    await Future.delayed(autoDismissDuration);
    if (context.mounted) {
      Navigator.of(context).pop();
    }
  } else {
    return showDialog(
      context: context,
      barrierDismissible: dismissible,
      builder: (context) => dialog,
    );
  }
}
