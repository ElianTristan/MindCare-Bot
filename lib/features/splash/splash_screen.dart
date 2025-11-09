import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_colors.dart';
import '../../core/services/firestore_service.dart';

// Splash screen ahora decide a qué ruta ir según el estado del usuario:
// - no autenticado -> /login
// - autenticado + onboardingCompleted == false -> /onboarding/welcome
// - autenticado + onboardingCompleted == true -> /app

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  double _opacity = 0.0;

  @override
  void initState() {
    super.initState();
    // pequeña animación de fade-in
    Future.delayed(const Duration(milliseconds: 100), () {
      setState(() => _opacity = 1.0);
    });
    // Después de la animación comprobamos el estado del usuario y navegamos
    Future.delayed(const Duration(milliseconds: 900), () {
      _decideNext();
    });
  }

  Future<void> _decideNext() async {
    // Espera un frame para asegurar que context esté montado
    await Future.delayed(const Duration(milliseconds: 100));

    // Firebase Auth mantiene la sesión automáticamente.
    // Si el usuario cerró la app y vuelve, currentUser estará disponible.
    final user = FirebaseAuth.instance.currentUser;

    if (!mounted) return;

    // Si no hay usuario autenticado, ir al login
    if (user == null) {
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }

    // Usuario autenticado: verificar si completó el onboarding
    try {
      final fire = FirestoreService();
      final doc = await fire.getUserDocument(user.uid);
      final onboarding = doc.data()?['onboardingCompleted'] ?? false;

      if (!mounted) return;

      if (onboarding == true) {
        // Usuario autenticado y onboarding completado -> ir directo a home
        Navigator.pushReplacementNamed(context, '/app');
      } else {
        // Usuario autenticado pero sin completar onboarding -> continuar onboarding
        Navigator.pushReplacementNamed(context, '/onboarding/welcome');
      }
    } catch (e) {
      // Si hay error al leer Firestore (permisos, red, etc.),
      // asumimos que debe completar onboarding
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/onboarding/welcome');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnimatedOpacity(
        duration: const Duration(milliseconds: 800),
        opacity: _opacity,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Logo/Icon
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.psychology_outlined,
                  size: 50,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 24),
              Text('MindCare Bot', style: AppTextStyles.display),
              const SizedBox(height: 8),
              Text(
                'Tu compañero de bienestar mental',
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: 32),
              // Loading indicator
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
