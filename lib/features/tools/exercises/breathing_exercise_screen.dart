import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/widgets/animated_widgets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import 'dart:async';

class BreathingExerciseScreen extends StatefulWidget {
  final String title;
  final String description;
  
  const BreathingExerciseScreen({
    super.key,
    required this.title,
    required this.description,
  });

  @override
  State<BreathingExerciseScreen> createState() => _BreathingExerciseScreenState();
}

class _BreathingExerciseScreenState extends State<BreathingExerciseScreen> with SingleTickerProviderStateMixin {
  late AnimationController _breathController;
  int _currentCycle = 0;
  final int _totalCycles = 5;
  String _phase = 'Inhala';
  bool _isRunning = false;
  Timer? _timer;
  int _countdown = 4;

  @override
  void initState() {
    super.initState();
    _breathController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
  }

  @override
  void dispose() {
    _breathController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _startExercise() {
    if (_isRunning) return;
    
    setState(() {
      _isRunning = true;
      _currentCycle = 0;
      _phase = 'Inhala';
      _countdown = 4;
    });

    _runBreathingCycle();
  }

  void _runBreathingCycle() {
    // Inhale phase (4 seconds)
    setState(() {
      _phase = 'Inhala';
      _countdown = 4;
    });
    
    _breathController.forward(from: 0);
    _startCountdown();

    Future.delayed(const Duration(seconds: 4), () {
      if (!mounted || !_isRunning) return;
      
      // Hold phase (4 seconds)
      setState(() {
        _phase = 'Sostén';
        _countdown = 4;
      });
      _startCountdown();

      Future.delayed(const Duration(seconds: 4), () {
        if (!mounted || !_isRunning) return;
        
        // Exhale phase (4 seconds)
        setState(() {
          _phase = 'Exhala';
          _countdown = 4;
        });
        
        _breathController.reverse(from: 1);
        _startCountdown();

        Future.delayed(const Duration(seconds: 4), () {
          if (!mounted || !_isRunning) return;
          
          setState(() => _currentCycle++);

          if (_currentCycle < _totalCycles) {
            _runBreathingCycle();
          } else {
            _stopExercise();
            _showCompletionDialog();
          }
        });
      });
    });
  }

  void _startCountdown() {
    _timer?.cancel();
    setState(() => _countdown = 4);
    
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || !_isRunning) {
        timer.cancel();
        return;
      }
      
      setState(() {
        _countdown--;
        if (_countdown <= 0) {
          timer.cancel();
        }
      });
    });
  }

  void _stopExercise() {
    setState(() => _isRunning = false);
    _breathController.stop();
    _timer?.cancel();
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¡Excelente trabajo! 🎉'),
        content: const Text('Has completado el ejercicio de respiración. ¿Cómo te sientes?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Salir'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _startExercise();
            },
            child: const Text('Repetir'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = _currentCycle / _totalCycles;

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
              // Progress indicator
              AnimatedPremiumCard(
                delay: 0,
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Ciclo ${_currentCycle + 1} de $_totalCycles', style: AppTextStyles.body),
                        Text('${(progress * 100).toInt()}%', style: AppTextStyles.title),
                      ],
                    ),
                    const SizedBox(height: 12),
                    AnimatedProgressBar(
                      value: progress,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Breathing circle
              AnimatedBuilder(
                animation: _breathController,
                builder: (context, child) {
                  final scale = 1.0 + (_breathController.value * 0.5);
                  return Transform.scale(
                    scale: scale,
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppColors.primary.withOpacity(0.3),
                            AppColors.primary.withOpacity(0.1),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.3),
                            blurRadius: 30,
                            spreadRadius: 10,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _phase,
                              style: AppTextStyles.display.copyWith(
                                color: AppColors.primary,
                                fontSize: 32,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _isRunning ? _countdown.toString() : '',
                              style: AppTextStyles.display.copyWith(
                                fontSize: 48,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),

              const Spacer(),

              // Instructions
              if (!_isRunning)
                AnimatedPremiumCard(
                  delay: 100,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Icon(Icons.info_outline, color: AppColors.primary, size: 32),
                      const SizedBox(height: 12),
                      Text(
                        'Sigue el círculo:',
                        style: AppTextStyles.title,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '• Crece = Inhala profundo\n• Sostén = Mantén el aire\n• Se encoge = Exhala lento',
                        style: AppTextStyles.body,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(duration: 600.ms)
                    .slideY(begin: 0.2, end: 0),

              const SizedBox(height: 24),

              // Start/Stop button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isRunning ? _stopExercise : _startExercise,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isRunning ? Colors.red : AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    _isRunning ? 'Detener' : 'Comenzar',
                    style: AppTextStyles.button.copyWith(
                      color: Colors.white,
                      fontSize: 18,
                    ),
                  ),
                ),
              )
                  .animate()
                  .fadeIn(duration: 800.ms, delay: 200.ms)
                  .slideY(begin: 0.3, end: 0),
            ],
          ),
        ),
      ),
    );
  }
}
