import 'package:flutter/material.dart';
import '../../../core/services/onboarding_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/avatar/avatar_scope.dart';
import '../../../core/avatar/avatar_view.dart';

class NameScreen extends StatefulWidget {
  const NameScreen({super.key});

  @override
  State<NameScreen> createState() => _NameScreenState();
}

class _NameScreenState extends State<NameScreen> {
  final _nameCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _next() {
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor ingresa tu nombre')),
      );
      return;
    }
    onboardingService.name = _nameCtrl.text.trim();
    Navigator.pushNamed(context, '/onboarding/goals');
  }

  @override
  Widget build(BuildContext context) {
    // Mantener avatar principal visible durante la personalización
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AvatarScope.of(context).updateAvatar('principal');
    });
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: AvatarView(size: 36),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 32),

              // Progress indicator
              LinearProgressIndicator(
                value: 0.25,
                backgroundColor: AppColors.borderLight,
                valueColor:
                    const AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),

              const SizedBox(height: 40),

              // Title + avatar
              Text('¿Cómo te llamas?', style: AppTextStyles.headline),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const AvatarView(size: 56),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Soy tu acompañante. Usaré tu nombre para hablarte con cercanía.',
                      style: AppTextStyles.caption,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),

              // Name input
              TextField(
                controller: _nameCtrl,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Tu nombre',
                  hintText: 'Ej: María',
                  prefixIcon: Icon(Icons.person_outline, size: 20),
                ),
              ),

              const Spacer(),

              // Next button
              ElevatedButton(
                onPressed: _next,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: Text('Siguiente',
                    style: AppTextStyles.button.copyWith(color: Colors.white)),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
