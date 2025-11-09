import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

// Loading screen con animaciones tipo Figma
class FigmaLoadingScreen extends StatelessWidget {
  final String? message;
  final bool showLogo;

  const FigmaLoadingScreen({
    super.key,
    this.message,
    this.showLogo = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary.withOpacity(0.1),
              AppColors.secondary.withOpacity(0.05),
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (showLogo) ...[
                // Logo animado
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.primary, AppColors.secondary],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.3),
                        blurRadius: 30,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.psychology,
                    color: Colors.white,
                    size: 48,
                  ),
                )
                    .animate()
                    .fadeIn(duration: 800.ms)
                    .scale(
                      begin: const Offset(0.5, 0.5),
                      duration: 800.ms,
                      curve: Curves.easeInOutCubicEmphasized,
                    )
                    .animate()
                    .shimmer(
                      duration: 2000.ms,
                      color: Colors.white.withOpacity(0.3),
                    ),
                const SizedBox(height: 40),
              ],

              // Indicador de carga
              SpinKitPulse(
                color: AppColors.primary,
                size: 40,
              )
                  .animate()
                  .fadeIn(delay: 600.ms, duration: 400.ms),

              const SizedBox(height: 24),

              // Mensaje de carga
              if (message != null)
                Text(
                  message!,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                )
                    .animate()
                    .fadeIn(delay: 800.ms, duration: 600.ms)
                    .slideY(
                      begin: 0.2,
                      duration: 600.ms,
                      curve: Curves.easeInOutCubicEmphasized,
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

// Loading widget inline
class FigmaLoader extends StatelessWidget {
  final Color? color;
  final double size;
  final String? text;

  const FigmaLoader({
    super.key,
    this.color,
    this.size = 24,
    this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SpinKitRing(
          color: color ?? AppColors.primary,
          size: size,
          lineWidth: 3,
        )
            .animate()
            .fadeIn(duration: 400.ms)
            .scale(
              begin: const Offset(0.8, 0.8),
              duration: 400.ms,
              curve: Curves.easeInOutCubicEmphasized,
            ),
        if (text != null) ...[
          SizedBox(height: size * 0.5),
          Text(
            text!,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          )
              .animate()
              .fadeIn(delay: 200.ms, duration: 400.ms),
        ],
      ],
    );
  }
}

// Widget de error con animaciones
class FigmaErrorWidget extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback? onRetry;
  final String? retryLabel;

  const FigmaErrorWidget({
    super.key,
    required this.title,
    this.subtitle,
    this.onRetry,
    this.retryLabel = 'Reintentar',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icono de error
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.error_outline,
              size: 40,
              color: Colors.red,
            ),
          )
              .animate()
              .fadeIn(duration: 600.ms)
              .scale(
                begin: const Offset(0.5, 0.5),
                duration: 600.ms,
                curve: Curves.easeInOutCubicEmphasized,
              )
              .animate()
              .shake(
                delay: 1000.ms,
                duration: 300.ms,
                hz: 3,
              ),

          const SizedBox(height: 24),

          // Título del error
          Text(
            title,
            style: AppTextStyles.title.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.red,
            ),
            textAlign: TextAlign.center,
          )
              .animate()
              .fadeIn(delay: 300.ms, duration: 600.ms)
              .slideY(
                begin: 0.2,
                duration: 600.ms,
                curve: Curves.easeInOutCubicEmphasized,
              ),

          if (subtitle != null) ...[
            const SizedBox(height: 12),
            Text(
              subtitle!,
              style: AppTextStyles.body.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            )
                .animate()
                .fadeIn(delay: 500.ms, duration: 600.ms)
                .slideY(
                  begin: 0.2,
                  duration: 600.ms,
                  curve: Curves.easeInOutCubicEmphasized,
                ),
          ],

          if (onRetry != null) ...[
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(retryLabel!),
            )
                .animate()
                .fadeIn(delay: 700.ms, duration: 600.ms)
                .slideY(
                  begin: 0.3,
                  duration: 600.ms,
                  curve: Curves.easeInOutCubicEmphasized,
                ),
          ],
        ],
      ),
    );
  }
}

// Widget de empty state con animaciones
class FigmaEmptyState extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final VoidCallback? onAction;
  final String? actionLabel;

  const FigmaEmptyState({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    this.onAction,
    this.actionLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icono principal
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 50,
              color: AppColors.primary.withOpacity(0.6),
            ),
          )
              .animate()
              .fadeIn(duration: 800.ms)
              .scale(
                begin: const Offset(0.5, 0.5),
                duration: 800.ms,
                curve: Curves.easeInOutCubicEmphasized,
              )
              .animate()
              .shimmer(
                delay: 1500.ms,
                duration: 2000.ms,
                color: AppColors.primary.withOpacity(0.2),
              ),

          const SizedBox(height: 24),

          // Título
          Text(
            title,
            style: AppTextStyles.title.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          )
              .animate()
              .fadeIn(delay: 400.ms, duration: 600.ms)
              .slideY(
                begin: 0.2,
                duration: 600.ms,
                curve: Curves.easeInOutCubicEmphasized,
              ),

          if (subtitle != null) ...[
            const SizedBox(height: 12),
            Text(
              subtitle!,
              style: AppTextStyles.body.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            )
                .animate()
                .fadeIn(delay: 600.ms, duration: 600.ms)
                .slideY(
                  begin: 0.2,
                  duration: 600.ms,
                  curve: Curves.easeInOutCubicEmphasized,
                ),
          ],

          if (onAction != null && actionLabel != null) ...[
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: onAction,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(actionLabel!),
            )
                .animate()
                .fadeIn(delay: 800.ms, duration: 600.ms)
                .slideY(
                  begin: 0.3,
                  duration: 600.ms,
                  curve: Curves.easeInOutCubicEmphasized,
                ),
          ],
        ],
      ),
    );
  }
}