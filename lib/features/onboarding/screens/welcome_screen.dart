import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/avatar/avatar_view.dart';
import '../../../core/avatar/avatar_scope.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Asegura avatar principal al entrar
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AvatarScope.of(context).updateAvatar('principal');
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: AvatarView(size: 140)),
              const SizedBox(height: 24),
              Text(
                'Bienvenido a\nMindCare Bot',
                style: AppTextStyles.onboardingTitle,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const CoachAvatar(
                message:
                    '¡Hola! Soy tu guía. En pocos pasos crearemos un plan a tu medida.',
                icon: Icons.auto_awesome,
              ),
              const SizedBox(height: 48),
              ElevatedButton(
                onPressed: () =>
                    Navigator.pushNamed(context, '/onboarding/name'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: Text(
                  'Comenzar',
                  style: AppTextStyles.button.copyWith(color: Colors.white),
                ),
              ),
              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    );
  }
}
