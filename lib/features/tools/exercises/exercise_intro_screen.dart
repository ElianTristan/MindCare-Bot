import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lottie/lottie.dart';
import '../../../core/widgets/animated_widgets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class ExerciseIntroScreen extends StatelessWidget {
  final String title;
  final String description;
  final List<String> benefits;
  final String emoji;
  final VoidCallback onStart;

  const ExerciseIntroScreen({
    super.key,
    required this.title,
    required this.description,
    required this.benefits,
    required this.emoji,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    // Colores pasteles para los beneficios
    final pastelColors = [
      const Color(0xFFFFE5E5), // Rosa pastel
      const Color(0xFFE5F3FF), // Azul pastel
      const Color(0xFFFFF5E5), // Naranja pastel
      const Color(0xFFE5FFE5), // Verde pastel
      const Color(0xFFF5E5FF), // Morado pastel
      const Color(0xFFFFFFE5), // Amarillo pastel
    ];

    final benefitEmojis = ['✨', '🌟', '💫', '⭐', '🎯', '💪'];

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary.withOpacity(0.05),
              AppColors.secondary.withOpacity(0.05),
              AppColors.background,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header con close button
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(width: 40),
                    Text(
                      'Preparación',
                      style: AppTextStyles.title.copyWith(fontSize: 18),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, size: 24),
                    ),
                  ],
                ),
              )
                  .animate()
                  .fadeIn(duration: 400.ms)
                  .slideY(begin: -0.2, end: 0),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Emoji grande con animación
                      Center(
                        child: Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                AppColors.primary.withOpacity(0.2),
                                AppColors.primary.withOpacity(0.05),
                              ],
                            ),
                          ),
                          child: Center(
                            child: Text(
                              emoji,
                              style: const TextStyle(fontSize: 80),
                            ),
                          ),
                        ),
                      )
                          .animate(onPlay: (controller) => controller.repeat())
                          .scaleXY(
                            begin: 1.0,
                            end: 1.1,
                            duration: 2000.ms,
                            curve: Curves.easeInOut,
                          )
                          .then()
                          .scaleXY(
                            begin: 1.1,
                            end: 1.0,
                            duration: 2000.ms,
                            curve: Curves.easeInOut,
                          ),

                      const SizedBox(height: 32),

                      // Título
                      AnimatedPremiumCard(
                        delay: 200,
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            Text(
                              title,
                              style: AppTextStyles.display.copyWith(
                                fontSize: 28,
                                color: AppColors.primary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              description,
                              style: AppTextStyles.body.copyWith(
                                fontSize: 16,
                                height: 1.6,
                                color: AppColors.textSecondary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Título de beneficios
                      Text(
                        '✨ Beneficios',
                        style: AppTextStyles.title.copyWith(
                          fontSize: 22,
                          color: AppColors.textPrimary,
                        ),
                        textAlign: TextAlign.center,
                      )
                          .animate()
                          .fadeIn(delay: 400.ms, duration: 600.ms)
                          .slideY(begin: 0.2, end: 0),

                      const SizedBox(height: 16),

                      // Lista de beneficios con colores pasteles
                      ...List.generate(benefits.length, (index) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: AnimatedPremiumCard(
                            delay: 500 + (index * 100),
                            padding: const EdgeInsets.all(16),
                            color: pastelColors[index % pastelColors.length],
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.05),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Text(
                                      benefitEmojis[index % benefitEmojis.length],
                                      style: const TextStyle(fontSize: 20),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    benefits[index],
                                    style: AppTextStyles.body.copyWith(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),

                      const SizedBox(height: 32),

                      // Botón comenzar con Lottie
                      GestureDetector(
                        onTap: onStart,
                        child: Container(
                          height: 70,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.primary,
                                AppColors.secondary,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.4),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Lottie animation
                              SizedBox(
                                width: 50,
                                height: 50,
                                child: Lottie.asset(
                                  'assets/lottie/success.json',
                                  fit: BoxFit.contain,
                                  repeat: true,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Comenzar',
                                style: AppTextStyles.button.copyWith(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                          .animate(onPlay: (controller) => controller.repeat())
                          .shimmer(
                            duration: 2000.ms,
                            color: Colors.white.withOpacity(0.3),
                          )
                          .then()
                          .scaleXY(
                            begin: 1.0,
                            end: 1.02,
                            duration: 1000.ms,
                            curve: Curves.easeInOut,
                          )
                          .then()
                          .scaleXY(
                            begin: 1.02,
                            end: 1.0,
                            duration: 1000.ms,
                            curve: Curves.easeInOut,
                          ),

                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
