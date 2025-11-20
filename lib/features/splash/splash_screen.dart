import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lottie/lottie.dart';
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
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  late final Animation<Offset> _slide;
  late final Animation<double> _glow;
  late final Animation<double> _loaderOpacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );

    _fade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.7, curve: Curves.easeOut),
    );

    _scale = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOutBack),
      ),
    );

    _slide =
        Tween<Offset>(begin: const Offset(0, 0.18), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.15, 0.85, curve: Curves.easeOut),
      ),
    );

    _glow = Tween<double>(begin: 0.0, end: 18.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.45, 1.0, curve: Curves.easeOut),
      ),
    );

    _loaderOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.6, 1.0, curve: Curves.easeOut),
    );

    _controller.forward();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        Future.delayed(const Duration(milliseconds: 500), _decideNext);
      }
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
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final glowValue = _glow.value;
          return Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFF6F4FF), Color(0xFFFFFFFF)],
              ),
            ),
            child: Center(
              child: FadeTransition(
                opacity: _fade,
                child: SlideTransition(
                  position: _slide,
                  child: ScaleTransition(
                    scale: _scale,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 40,
                            vertical: 26,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.65),
                            borderRadius: BorderRadius.circular(36),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.28),
                                blurRadius: 24 + glowValue,
                                spreadRadius: 2 + glowValue / 10,
                                offset: const Offset(0, 14),
                              ),
                            ],
                          ),
                          child: Text(
                            'Mindcare',
                            style: AppTextStyles.splashLogo,
                          ),
                        ),
                        const SizedBox(height: 48),
                        FadeTransition(
                          opacity: _loaderOpacity,
                          child: SizedBox(
                            width: 120,
                            height: 120,
                            child: Lottie.asset(
                              'assets/lottie/loading.json',
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
