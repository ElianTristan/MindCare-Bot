import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/widgets/animated_widgets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class GratitudeJournalScreen extends StatefulWidget {
  final String title;
  
  const GratitudeJournalScreen({
    super.key,
    required this.title,
  });

  @override
  State<GratitudeJournalScreen> createState() => _GratitudeJournalScreenState();
}

class _GratitudeJournalScreenState extends State<GratitudeJournalScreen> {
  final List<TextEditingController> _controllers = List.generate(3, (_) => TextEditingController());
  bool _isSaving = false;

  final List<String> _prompts = [
    '¿Por qué persona estás agradecido/a hoy?',
    '¿Qué momento del día te hizo sonreír?',
    '¿Qué pequeña cosa que a menudo das por sentada aprecias ahora?',
  ];

  final List<String> _emojis = ['💝', '😊', '🌟'];
  final List<Color> _colors = [
    const Color(0xFFFFE5E5),
    const Color(0xFFFFF5E5),
    const Color(0xFFE5FFE5),
  ];

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _saveGratitude() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // Validar que al menos una entrada tenga texto
    final hasContent = _controllers.any((c) => c.text.trim().isNotEmpty);
    if (!hasContent) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Escribe al menos una gratitud')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final gratitudes = _controllers
          .asMap()
          .entries
          .where((entry) => entry.value.text.trim().isNotEmpty)
          .map((entry) => {
                'prompt': _prompts[entry.key],
                'response': entry.value.text.trim(),
              })
          .toList();

      // Guardar en Firestore usando colección genérica
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('gratitude')
          .add({
        'gratitudes': gratitudes,
        'createdAt': DateTime.now().toIso8601String(),
      });

      if (!mounted) return;

      // Mostrar diálogo de éxito
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('¡Guardado! 🎉'),
          content: const Text('Tu diario de gratitud ha sido guardado. ¡Sigue así!'),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text('Finalizar'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error al guardar. Intenta de nuevo.')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.title, style: AppTextStyles.title),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header
                    AnimatedPremiumCard(
                      delay: 0,
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Text(
                            '🙏',
                            style: const TextStyle(fontSize: 60),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Diario de Gratitud',
                            style: AppTextStyles.display.copyWith(
                              fontSize: 24,
                              color: AppColors.primary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Tómate un momento para reflexionar sobre lo bueno de tu día',
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.textSecondary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Campos de texto
                    ...List.generate(_prompts.length, (index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: AnimatedPremiumCard(
                          delay: 100 + (index * 100),
                          padding: const EdgeInsets.all(20),
                          color: _colors[index],
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Center(
                                      child: Text(
                                        _emojis[index],
                                        style: const TextStyle(fontSize: 24),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      _prompts[index],
                                      style: AppTextStyles.body.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              TextField(
                                controller: _controllers[index],
                                maxLines: 3,
                                decoration: InputDecoration(
                                  hintText: 'Escribe aquí...',
                                  hintStyle: AppTextStyles.body.copyWith(
                                    color: AppColors.textHint,
                                  ),
                                  filled: true,
                                  fillColor: Colors.white,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                  contentPadding: const EdgeInsets.all(16),
                                ),
                                style: AppTextStyles.body,
                              ),
                            ],
                          ),
                        ),
                      );
                    }),

                    const SizedBox(height: 8),

                    // Tip
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.primary.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.lightbulb_outline,
                            color: AppColors.primary,
                            size: 24,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Tip: Sé específico. En lugar de "mi familia", intenta "la llamada con mamá esta mañana"',
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 600.ms, duration: 600.ms)
                        .slideY(begin: 0.2, end: 0),
                  ],
                ),
              ),
            ),

            // Botón guardar
            Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveGratitude,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'Guardar Gratitudes',
                          style: AppTextStyles.button.copyWith(
                            color: Colors.white,
                            fontSize: 18,
                          ),
                        ),
                ),
              ),
            )
                .animate()
                .fadeIn(delay: 700.ms, duration: 600.ms)
                .slideY(begin: 0.3, end: 0),
          ],
        ),
      ),
    );
  }
}
