import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/animated_widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';

class CognitiveRestructuringScreen extends StatefulWidget {
  const CognitiveRestructuringScreen({super.key});

  @override
  State<CognitiveRestructuringScreen> createState() =>
      _CognitiveRestructuringScreenState();
}

class _CognitiveRestructuringScreenState
    extends State<CognitiveRestructuringScreen> {
  final List<TextEditingController> _controllers = List.generate(
    5,
    (_) => TextEditingController(),
  );

  final List<Map<String, dynamic>> _steps = [
    {
      'title': 'Pensamiento automático',
      'prompt': '¿Qué pensamiento negativo tuviste?',
      'example': 'Ej: "Soy un fracaso, nunca hago nada bien"',
      'emoji': '💭',
      'color': Colors.pink,
    },
    {
      'title': 'Evidencia a favor',
      'prompt': '¿Qué evidencia apoya este pensamiento?',
      'example': 'Ej: "Cometí un error en el proyecto"',
      'emoji': '📝',
      'color': Colors.orange,
    },
    {
      'title': 'Evidencia en contra',
      'prompt': '¿Qué evidencia contradice este pensamiento?',
      'example': 'Ej: "He completado muchos proyectos exitosamente"',
      'emoji': '✅',
      'color': Colors.green,
    },
    {
      'title': 'Pensamiento alternativo',
      'prompt': '¿Cuál sería una forma más realista de verlo?',
      'example': 'Ej: "Cometí un error pero puedo aprender de él"',
      'emoji': '💡',
      'color': Colors.blue,
    },
    {
      'title': 'Resultado',
      'prompt': '¿Cómo te sientes ahora con este nuevo pensamiento?',
      'example': 'Ej: "Me siento más tranquilo y con ganas de mejorar"',
      'emoji': '😌',
      'color': Colors.purple,
    },
  ];

  bool _isSaving = false;
  bool _isStarted = false;

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // Verificar que al menos los primeros 3 campos estén llenos
    if (_controllers[0].text.trim().isEmpty ||
        _controllers[1].text.trim().isEmpty ||
        _controllers[2].text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Completa al menos los primeros 3 pasos'),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('cognitive_restructuring')
          .add({
        'automaticThought': _controllers[0].text.trim(),
        'evidenceFor': _controllers[1].text.trim(),
        'evidenceAgainst': _controllers[2].text.trim(),
        'alternativeThought': _controllers[3].text.trim(),
        'outcome': _controllers[4].text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('¡Excelente trabajo! 🎉'),
          content: const Text(
              'Has completado la reestructuración cognitiva. Este ejercicio te ayuda a desafiar y cambiar patrones de pensamiento negativos.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              },
              child: const Text('Finalizar'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                setState(() {
                  for (var controller in _controllers) {
                    controller.clear();
                  }
                });
              },
              child: const Text('Nuevo ejercicio'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error al guardar. Intenta de nuevo.'),
        ),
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Reestructuración Cognitiva', style: AppTextStyles.title),
      ),
      body: !_isStarted ? _buildInstructions() : _buildExerciseView(),
    );
  }

  Widget _buildInstructions() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Text('🧠', style: const TextStyle(fontSize: 80))
                .animate(onPlay: (controller) => controller.repeat())
                .scaleXY(begin: 1.0, end: 1.1, duration: 2000.ms)
                .then()
                .scaleXY(begin: 1.1, end: 1.0, duration: 2000.ms),
          ),
          const SizedBox(height: 24),
          AnimatedPremiumCard(
            delay: 0,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('¿Qué es?', style: AppTextStyles.title),
                const SizedBox(height: 12),
                Text(
                  'Técnica de Terapia Cognitivo-Conductual que te ayuda a identificar y cambiar patrones de pensamiento negativos por alternativas más realistas y saludables.',
                  style: AppTextStyles.body,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AnimatedPremiumCard(
            delay: 100,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Beneficios', style: AppTextStyles.title),
                const SizedBox(height: 12),
                _buildBenefit(
                    '🧠', 'Cambia patrones de pensamiento negativos', Colors.pink),
                _buildBenefit(
                    '😌', 'Reduce ansiedad y depresión', Colors.blue),
                _buildBenefit(
                    '💪', 'Mejora autoestima y confianza', Colors.green),
                _buildBenefit(
                    '🎯', 'Desarrolla pensamiento más realista', Colors.purple),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AnimatedPremiumCard(
            delay: 200,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('5 pasos del ejercicio', style: AppTextStyles.title),
                const SizedBox(height: 12),
                Column(
                  children: [
                    _buildStepPreview('1', '💭', 'Identifica el pensamiento', Colors.pink),
                    _buildStepPreview('2', '📝', 'Evidencia a favor', Colors.orange),
                    _buildStepPreview('3', '✅', 'Evidencia en contra', Colors.green),
                    _buildStepPreview('4', '💡', 'Pensamiento alternativo', Colors.blue),
                    _buildStepPreview('5', '😌', 'Reflexiona el resultado', Colors.purple),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => setState(() => _isStarted = true),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Comenzar ejercicio'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBenefit(String emoji, String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(emoji, style: const TextStyle(fontSize: 20)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: AppTextStyles.body),
          ),
        ],
      ),
    );
  }

  Widget _buildStepPreview(String number, String emoji, String title, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExerciseView() {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // Tip card
                AnimatedPremiumCard(
                  delay: 0,
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(Icons.lightbulb, color: Colors.amber, size: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Tómate tu tiempo para reflexionar honestamente en cada paso',
                          style: AppTextStyles.caption,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Step cards
                ..._steps.asMap().entries.map((entry) {
                  final index = entry.key;
                  final step = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: AnimatedPremiumCard(
                      delay: (index + 1) * 100,
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: step['color'].withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  step['emoji'],
                                  style: const TextStyle(fontSize: 32),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Paso ${index + 1}',
                                      style: AppTextStyles.caption.copyWith(
                                        color: step['color'],
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      step['title'],
                                      style: AppTextStyles.title.copyWith(
                                        fontSize: 18,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            step['prompt'],
                            style: AppTextStyles.body.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _controllers[index],
                            maxLines: 3,
                            decoration: InputDecoration(
                              hintText: step['example'],
                              hintStyle: AppTextStyles.caption.copyWith(
                                color: AppColors.textSecondary,
                                fontStyle: FontStyle.italic,
                              ),
                              filled: true,
                              fillColor: step['color'].withOpacity(0.05),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: step['color'].withOpacity(0.3),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: step['color'].withOpacity(0.3),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: step['color'],
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
        ),
        // Save button
        Padding(
          padding: const EdgeInsets.all(24),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _save,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Guardar reflexión'),
            ),
          ),
        ),
      ],
    );
  }
}
