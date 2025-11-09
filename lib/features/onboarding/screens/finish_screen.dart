import 'package:flutter/material.dart';
import '../../../core/services/firestore_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/services/onboarding_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/avatar/avatar_view.dart';
import '../../../core/avatar/avatar_scope.dart';
import '../../../core/services/notification_service.dart';

class FinishScreen extends StatefulWidget {
  const FinishScreen({super.key});

  @override
  State<FinishScreen> createState() => _FinishScreenState();
}

class _FinishScreenState extends State<FinishScreen>
    with SingleTickerProviderStateMixin {
  final _fire = FirestoreService();
  bool _saving = false;
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    // Celebra con un avatar entusiasta al finalizar
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) AvatarScope.of(context).updateAvatar('entusiasta');
    });
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    setState(() => _saving = true);
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      // Guardar datos del onboarding desde el servicio temporal
      try {
        await _fire.updateOnboardingData(user.uid, {
          'onboardingCompleted': true,
          'name': onboardingService.name,
          'goals': onboardingService.goals, // List<String>
          'challenges': onboardingService.challenges, // List<String>
          'preferences': onboardingService.preferences, // List<String>
          'notifications': onboardingService.notifications,
          'checkInTime': onboardingService.checkInTime,
          'cadence': onboardingService.cadence,
          'updatedAt': DateTime.now().toIso8601String(),
        });

        // Actualiza también el displayName de Firebase Auth para que el header lo muestre
        if ((onboardingService.name).trim().isNotEmpty) {
          await user.updateDisplayName(onboardingService.name.trim());
          await user.reload();
        }
        // Programa notificaciones si el usuario lo activó en la rutina
        try {
          await NotificationService.instance.scheduleFromOnboarding(
            enabled: onboardingService.notifications,
            checkInTime: onboardingService.checkInTime,
            cadence: onboardingService.cadence,
          );
        } catch (_) {}
      } catch (e) {
        // Firestore write error: notify user but continue to app
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text(
                    'No se pudo guardar onboarding en Firestore. Procediendo al inicio.')),
          );
        }
      }
    }
    if (mounted) {
      setState(() => _saving = false);
      Navigator.pushNamedAndRemoveUntil(context, '/app', (r) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: AvatarView(size: 120)),

              const SizedBox(height: 24),
              // Animated checkmark
              ScaleTransition(
                scale: _scaleAnimation,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_outline,
                    size: 60,
                    color: AppColors.success,
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // Title
              Text(
                '¡Todo listo!',
                style: AppTextStyles.display,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 16),

              // Description
              Text(
                'Has completado tu configuración.\nEstamos listos para acompañarte.',
                style: AppTextStyles.bodySecondary,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 48),

              // Start button
              ElevatedButton(
                onPressed: _saving ? null : _finish,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: _saving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text('Comenzar',
                        style:
                            AppTextStyles.button.copyWith(color: Colors.white)),
              ),

              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    );
  }
}
