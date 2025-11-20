import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/widgets/animated_widgets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import 'dart:async';

class MindfulnessExerciseScreen extends StatefulWidget {
  final String title;
  
  const MindfulnessExerciseScreen({
    super.key,
    required this.title,
  });

  @override
  State<MindfulnessExerciseScreen> createState() => _MindfulnessExerciseScreenState();
}

class _MindfulnessExerciseScreenState extends State<MindfulnessExerciseScreen> {
  int _currentStep = 0;
  bool _isRunning = false;
  Timer? _timer;
  int _countdown = 60;
  final int _stepDuration = 60; // 1 minuto por paso

  final List<Map<String, String>> _steps = [
    {
      'title': 'Encuentra tu postura',
      'instruction': 'Siéntate cómodamente con la espalda recta. Cierra los ojos suavemente.',
      'emoji': '🧘‍♀️',
    },
    {
      'title': 'Respira naturalmente',
      'instruction': 'Observa tu respiración sin intentar cambiarla. Solo sé consciente de cada inhalación y exhalación.',
      'emoji': '🌬️',
    },
    {
      'title': 'Escanea tu cuerpo',
      'instruction': 'Dirige tu atención desde la cabeza hasta los pies. Nota las sensaciones sin juzgarlas.',
      'emoji': '✨',
    },
    {
      'title': 'Observa tus pensamientos',
      'instruction': 'Si tu mente divaga, está bien. Nota los pensamientos y déjalos pasar como nubes en el cielo.',
      'emoji': '☁️',
    },
    {
      'title': 'Regresa al presente',
      'instruction': 'Lentamente trae tu atención de vuelta al momento presente. Abre los ojos cuando estés listo.',
      'emoji': '🌟',
    },
  ];

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startStep() {
    setState(() {
      _isRunning = true;
      _countdown = _stepDuration;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      setState(() {
        _countdown--;
        if (_countdown <= 0) {
          timer.cancel();
          _nextStep();
        }
      });
    });
  }

  void _nextStep() {
    if (_currentStep < _steps.length - 1) {
      setState(() {
        _currentStep++;
        _countdown = _stepDuration;
      });
      _startStep();
    } else {
      _completeExercise();
    }
  }

  void _skipStep() {
    _timer?.cancel();
    _nextStep();
  }

  void _completeExercise() {
    setState(() => _isRunning = false);
    _timer?.cancel();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¡Práctica completada! 🎉'),
        content: const Text('Has terminado tu sesión de mindfulness. Observa cómo te sientes ahora.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Finalizar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _currentStep = 0;
                _countdown = _stepDuration;
              });
              _startStep();
            },
            child: const Text('Repetir'),
          ),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(1, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final currentStepData = _steps[_currentStep];
    final progress = (_currentStep + 1) / _steps.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.title, style: AppTextStyles.title),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Progress
              AnimatedPremiumCard(
                delay: 0,
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Paso ${_currentStep + 1} de ${_steps.length}',
                          style: AppTextStyles.body,
                        ),
                        Text(
                          _isRunning ? _formatTime(_countdown) : '--:--',
                          style: AppTextStyles.title.copyWith(
                            color: AppColors.primary,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    AnimatedProgressBar(
                      value: progress,
                      color: AppColors.secondary,
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Emoji grande
              AnimatedPremiumCard(
                delay: 100,
                padding: const EdgeInsets.all(32),
                child: Center(
                  child: Text(
                    currentStepData['emoji']!,
                    style: const TextStyle(fontSize: 120),
                  ),
                ),
              )
                  .animate(onPlay: (controller) => controller.repeat())
                  .scaleXY(
                    begin: 1.0,
                    end: 1.05,
                    duration: 2000.ms,
                    curve: Curves.easeInOut,
                  )
                  .then()
                  .scaleXY(
                    begin: 1.05,
                    end: 1.0,
                    duration: 2000.ms,
                    curve: Curves.easeInOut,
                  ),

              const SizedBox(height: 32),

              // Instrucciones
              AnimatedPremiumCard(
                delay: 200,
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Text(
                      currentStepData['title']!,
                      style: AppTextStyles.display.copyWith(
                        fontSize: 24,
                        color: AppColors.secondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      currentStepData['instruction']!,
                      style: AppTextStyles.body.copyWith(
                        fontSize: 16,
                        height: 1.6,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Botones
              if (!_isRunning) ...[
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _startStep,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      _currentStep == 0 ? 'Comenzar' : 'Continuar',
                      style: AppTextStyles.button.copyWith(
                        color: Colors.white,
                        fontSize: 18,
                      ),
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(duration: 600.ms)
                    .slideY(begin: 0.3, end: 0),
              ] else ...[
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 56,
                        child: OutlinedButton(
                          onPressed: _skipStep,
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: AppColors.secondary),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Text(
                            'Siguiente',
                            style: AppTextStyles.button.copyWith(
                              color: AppColors.secondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: SizedBox(
                        height: 56,
                        child: ElevatedButton(
                          onPressed: () {
                            _timer?.cancel();
                            setState(() => _isRunning = false);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Text(
                            'Pausar',
                            style: AppTextStyles.button.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
