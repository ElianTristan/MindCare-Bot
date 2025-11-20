import 'package:flutter/material.dart';
import 'dart:async';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/animated_widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';

class ProgressiveMuscleRelaxationScreen extends StatefulWidget {
  const ProgressiveMuscleRelaxationScreen({super.key});

  @override
  State<ProgressiveMuscleRelaxationScreen> createState() =>
      _ProgressiveMuscleRelaxationScreenState();
}

class _ProgressiveMuscleRelaxationScreenState
    extends State<ProgressiveMuscleRelaxationScreen> {
  final List<Map<String, dynamic>> _muscleGroups = [
    {'name': 'Pies y tobillos', 'emoji': '🦶', 'tension': 'Aprieta los dedos hacia abajo', 'release': 'Suelta completamente'},
    {'name': 'Pantorrillas', 'emoji': '🦵', 'tension': 'Tensa los músculos', 'release': 'Deja caer el peso'},
    {'name': 'Muslos', 'emoji': '🦵', 'tension': 'Aprieta fuertemente', 'release': 'Relaja completamente'},
    {'name': 'Manos', 'emoji': '✋', 'tension': 'Cierra los puños', 'release': 'Abre las manos lentamente'},
    {'name': 'Brazos', 'emoji': '💪', 'tension': 'Flexiona los bíceps', 'release': 'Deja caer los brazos'},
    {'name': 'Hombros', 'emoji': '🤷', 'tension': 'Levanta hacia las orejas', 'release': 'Baja completamente'},
    {'name': 'Cuello', 'emoji': '😌', 'tension': 'Inclina hacia atrás suavemente', 'release': 'Vuelve a posición neutral'},
    {'name': 'Rostro', 'emoji': '😊', 'tension': 'Frunce todo el rostro', 'release': 'Suaviza completamente'},
  ];

  int _currentStep = 0;
  bool _isStarted = false;
  bool _isTensing = false; // true = tensión, false = relajación
  int _secondsRemaining = 10;
  Timer? _timer;
  bool _isPaused = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startExercise() {
    setState(() {
      _isStarted = true;
      _isTensing = true;
      _secondsRemaining = 10;
    });
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() {
          _secondsRemaining--;
        });
      } else {
        // Cambiar entre tensión y relajación
        if (_isTensing) {
          setState(() {
            _isTensing = false;
            _secondsRemaining = 20; // 20 segundos para relajar
          });
        } else {
          // Pasar al siguiente grupo muscular
          if (_currentStep < _muscleGroups.length - 1) {
            setState(() {
              _currentStep++;
              _isTensing = true;
              _secondsRemaining = 10; // 10 segundos para tensar
            });
          } else {
            // Ejercicio completado
            _timer?.cancel();
            _showCompletionDialog();
          }
        }
      }
    });
  }

  void _togglePause() {
    setState(() {
      _isPaused = !_isPaused;
    });
    if (_isPaused) {
      _timer?.cancel();
    } else {
      _startTimer();
    }
  }

  void _skipGroup() {
    if (_currentStep < _muscleGroups.length - 1) {
      setState(() {
        _currentStep++;
        _isTensing = true;
        _secondsRemaining = 10;
        _isPaused = false;
      });
      _timer?.cancel();
      _startTimer();
    }
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('¡Ejercicio completado! ✨'),
        content: const Text(
            'Has terminado la relajación muscular progresiva. ¿Cómo te sientes?'),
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
                _currentStep = 0;
                _isStarted = false;
                _isTensing = false;
                _isPaused = false;
              });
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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Relajación Muscular Progresiva', style: AppTextStyles.title),
      ),
      body: !_isStarted
          ? _buildInstructions()
          : _buildExerciseView(),
    );
  }

  Widget _buildInstructions() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Text('💆', style: const TextStyle(fontSize: 80))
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
                  'La relajación muscular progresiva reduce la tensión física al tensar y relajar sistemáticamente grupos musculares.',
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
                _buildBenefit('✨', 'Reduce tensión física y estrés', Colors.pink),
                _buildBenefit('🌙', 'Mejora la calidad del sueño', Colors.blue),
                _buildBenefit('💆', 'Alivia dolores por estrés', Colors.purple),
                _buildBenefit('🧘', 'Aumenta la consciencia corporal', Colors.green),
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
                Text('8 grupos musculares', style: AppTextStyles.title),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _muscleGroups.map((group) => Chip(
                    avatar: Text(group['emoji']),
                    label: Text(group['name'], style: const TextStyle(fontSize: 12)),
                  )).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _startExercise,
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

  Widget _buildExerciseView() {
    final currentGroup = _muscleGroups[_currentStep];
    final progress = (_currentStep + 1) / _muscleGroups.length;

    return Column(
      children: [
        // Progress bar
        Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Grupo ${_currentStep + 1} de ${_muscleGroups.length}',
                    style: AppTextStyles.caption,
                  ),
                  Text(
                    '${(progress * 100).toInt()}%',
                    style: AppTextStyles.caption.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              AnimatedProgressBar(value: progress),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                // Emoji grande con animación
                Center(
                  child: Text(
                    currentGroup['emoji'],
                    style: const TextStyle(fontSize: 100),
                  )
                      .animate(onPlay: (controller) => controller.repeat())
                      .scaleXY(begin: 1.0, end: _isTensing ? 1.1 : 1.05, duration: 1000.ms)
                      .then()
                      .scaleXY(begin: _isTensing ? 1.1 : 1.05, end: 1.0, duration: 1000.ms),
                ),
                const SizedBox(height: 24),
                // Nombre del grupo
                AnimatedPremiumCard(
                  delay: 0,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        currentGroup['name'],
                        style: AppTextStyles.title.copyWith(fontSize: 24),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      // Timer circular
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              _isTensing ? Colors.orange : Colors.green,
                              _isTensing ? Colors.deepOrange : Colors.lightGreen,
                            ],
                          ),
                        ),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '$_secondsRemaining',
                                style: const TextStyle(
                                  fontSize: 40,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                'segundos',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Instrucciones
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: (_isTensing ? Colors.orange : Colors.green)
                              .withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Text(
                              _isTensing ? '⚡ TENSIÓN' : '😌 RELAJACIÓN',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: _isTensing ? Colors.orange : Colors.green,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _isTensing
                                  ? currentGroup['tension']
                                  : currentGroup['release'],
                              style: AppTextStyles.body,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
        // Botones de control
        Padding(
          padding: const EdgeInsets.all(24),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _togglePause,
                  icon: Icon(_isPaused ? Icons.play_arrow : Icons.pause),
                  label: Text(_isPaused ? 'Continuar' : 'Pausar'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _skipGroup,
                  icon: const Icon(Icons.skip_next),
                  label: const Text('Siguiente'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
