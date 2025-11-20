import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../mood_model.dart';
import '../../../core/services/firestore_service.dart';
import '../../../core/widgets/animated_widgets.dart';
import '../../../core/widgets/lottie_widgets.dart';
import 'mood_entry_screen.dart';

class MoodHistoryScreen extends StatefulWidget {
  const MoodHistoryScreen({super.key});

  @override
  State<MoodHistoryScreen> createState() => _MoodHistoryScreenState();
}

class _MoodHistoryScreenState extends State<MoodHistoryScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  List<MoodEntry> _moodEntries = [];
  bool _isLoading = true;
  double? _weeklyAverage;
  double? _monthlyAverage;
  int _currentStreak = 0;

  @override
  void initState() {
    super.initState();
    _loadMoodData();
  }

  Future<void> _loadMoodData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      setState(() {
        _isLoading = true;
      });

      // Cargar entradas de los últimos 90 días
      final entries =
          await _firestoreService.getMoodEntries(user.uid, limit: 90);

      // Calcular promedios
      final weeklyAvg =
          await _firestoreService.getAverageMood(user.uid, days: 7);
      final monthlyAvg =
          await _firestoreService.getAverageMood(user.uid, days: 30);

      // Calcular racha actual
      final streak = _calculateCurrentStreak(entries);

      setState(() {
        _moodEntries = entries;
        _weeklyAverage = weeklyAvg;
        _monthlyAverage = monthlyAvg;
        _currentStreak = streak;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al cargar datos: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  int _calculateCurrentStreak(List<MoodEntry> entries) {
    if (entries.isEmpty) return 0;

    // Ordenar por fecha descendente
    final sortedEntries = List<MoodEntry>.from(entries)
      ..sort((a, b) => b.date.compareTo(a.date));

    int streak = 0;
    DateTime currentDate = DateTime.now();

    for (final entry in sortedEntries) {
      final entryDate =
          DateTime(entry.date.year, entry.date.month, entry.date.day);
      final checkDate =
          DateTime(currentDate.year, currentDate.month, currentDate.day);

      if (entryDate.isAtSameMomentAs(checkDate)) {
        streak++;
        currentDate = currentDate.subtract(const Duration(days: 1));
      } else if (entryDate.isBefore(checkDate)) {
        // Si hay un día faltante, la racha se rompe
        break;
      }
    }

    return streak;
  }

  Widget _buildSparkline() {
    if (_moodEntries.length < 2) {
      return Container(
        height: 60,
        alignment: Alignment.center,
        child: Text(
          'Necesitas al menos 2 entradas para ver la tendencia',
          style: TextStyle(color: Colors.grey[600]),
        ),
      );
    }

    return CustomPaint(
      size: const Size(double.infinity, 60),
      painter: MoodSparklinePainter(_moodEntries),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de Estado de Ánimo'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const MoodEntryScreen()),
              ).then((_) => _loadMoodData());
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: LottieLoadingWidget(
                message: 'Cargando historial...',
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadMoodData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Estadísticas resumen
                    _buildSummaryCards(),
                    const SizedBox(height: 24),

                    // Gráfico de tendencia
                    const Text(
                      'Tendencia',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    AnimatedPremiumCard(
                      delay: 300,
                      padding: const EdgeInsets.all(16),
                      child: _buildSparkline(),
                    ),
                    const SizedBox(height: 24),

                    // Lista de entradas
                    const Text(
                      'Historial',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    if (_moodEntries.isEmpty)
                      const LottieEmptyStateWidget(
                        animationPath: 'assets/lottie/empty.json',
                        title: 'No hay registros aún',
                        subtitle: 'Toca el + para registrar tu estado de ánimo',
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _moodEntries.length,
                        itemBuilder: (context, index) {
                          final entry = _moodEntries[index];
                          return _buildMoodEntryCard(entry, index);
                        },
                      ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSummaryCards() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Racha Actual',
            '$_currentStreak días',
            Icons.local_fire_department,
            Colors.orange,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Promedio Semanal',
            _weeklyAverage != null
                ? '${_weeklyAverage!.toStringAsFixed(1)}/10'
                : 'N/A',
            Icons.trending_up,
            Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Promedio Mensual',
            _monthlyAverage != null
                ? '${_monthlyAverage!.toStringAsFixed(1)}/10'
                : 'N/A',
            Icons.calendar_month,
            Colors.green,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
      String title, String value, IconData icon, Color color) {
    return AnimatedPremiumCard(
      delay: 0,
      padding: const EdgeInsets.all(16),
      color: color.withOpacity(0.1),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildMoodEntryCard(MoodEntry entry, int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AnimatedPremiumCard(
      delay: 400 + (index * 50),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Emoji y fecha
          Column(
            children: [
              if (entry.emoji != null)
                Text(
                  entry.emoji!,
                  style: const TextStyle(fontSize: 24),
                )
              else
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: entry.moodColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.mood,
                    color: entry.moodColor,
                    size: 20,
                  ),
                ),
              const SizedBox(height: 8),
              Text(
                DateFormat('dd/MM').format(entry.date),
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),

          // Información del estado de ánimo
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      entry.moodDescription,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: entry.moodColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    AnimatedBadge(
                      text: '${entry.moodLevel}/10',
                      color: entry.moodColor,
                    ),
                  ],
                ),
                if (entry.notes != null && entry.notes!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    entry.notes!,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),

          // Botón de edición
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 20),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MoodEntryScreen(existingEntry: entry),
                ),
              ).then((_) => _loadMoodData());
            },
          ),
        ],
      ),
    ),
    );
  }
}

class MoodSparklinePainter extends CustomPainter {
  final List<MoodEntry> entries;

  MoodSparklinePainter(this.entries);

  @override
  void paint(Canvas canvas, Size size) {
    if (entries.length < 2) return;

    final paint = Paint()
      ..color = Colors.blue
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path = Path();
    final sortedEntries = List<MoodEntry>.from(entries)
      ..sort((a, b) => a.date.compareTo(b.date));

    for (int i = 0; i < sortedEntries.length; i++) {
      final x = (i / (sortedEntries.length - 1)) * size.width;
      final y = size.height - (sortedEntries[i].moodLevel / 10) * size.height;

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paint);

    // Dibujar puntos
    final pointPaint = Paint()
      ..color = Colors.blue
      ..style = PaintingStyle.fill;

    for (int i = 0; i < sortedEntries.length; i++) {
      final x = (i / (sortedEntries.length - 1)) * size.width;
      final y = size.height - (sortedEntries[i].moodLevel / 10) * size.height;
      canvas.drawCircle(Offset(x, y), 3, pointPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
