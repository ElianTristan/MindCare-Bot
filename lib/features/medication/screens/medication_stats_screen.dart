import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/adherence_stats.dart';
import '../../../core/services/firestore_service.dart';

class MedicationStatsScreen extends StatefulWidget {
  const MedicationStatsScreen({super.key});

  @override
  State<MedicationStatsScreen> createState() => _MedicationStatsScreenState();
}

class _MedicationStatsScreenState extends State<MedicationStatsScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  AnalysisPeriod _selectedPeriod = AnalysisPeriod.month;
  bool _isLoading = true;
  AdherenceStats? _stats;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        setState(() {
          _errorMessage = 'Usuario no autenticado';
          _isLoading = false;
        });
        return;
      }

      final endDate = DateTime.now();
      final startDate = _selectedPeriod.startDate;

      // Obtener medicamentos activos para nombres
      final medications = await _firestoreService.getMedications(user.uid);
      final medicationNames = <String, String>{};
      for (final med in medications) {
        medicationNames[med.id!] = med.name;
      }

      // Obtener registros de tomas en el período
      final takes = <MedicationTakeRecord>[];
      var currentDate = startDate;
      
      while (currentDate.isBefore(endDate) || currentDate.isAtSameMomentAs(endDate)) {
        final dayTakes = await _firestoreService.getMedicationTakes(user.uid, date: currentDate);
        
        for (final take in dayTakes) {
          takes.add(MedicationTakeRecord(
            medicationId: take.medicationId,
            scheduledTime: take.scheduledTime,
            isTaken: take.isTaken,
            takenTime: take.takenTime,
          ));
        }
        
        currentDate = currentDate.add(const Duration(days: 1));
      }

      // También necesitamos agregar las tomas programadas que no tienen registro
      for (final medication in medications.where((m) => m.isActive)) {
        var checkDate = startDate;
        while (checkDate.isBefore(endDate) || checkDate.isAtSameMomentAs(endDate)) {
          if (medication.shouldTakeToday(checkDate)) {
            for (final time in medication.times) {
              if (time.specificTime != null) {
                final scheduledDateTime = DateTime(
                  checkDate.year,
                  checkDate.month,
                  checkDate.day,
                  time.specificTime!.hour,
                  time.specificTime!.minute,
                );

                // Solo agregar si no hay registro existente para esta hora
                final existingTake = takes.any((t) => 
                  t.medicationId == medication.id &&
                  t.scheduledTime.difference(scheduledDateTime).abs().inMinutes <= 60
                );

                if (!existingTake && scheduledDateTime.isBefore(DateTime.now())) {
                  takes.add(MedicationTakeRecord(
                    medicationId: medication.id!,
                    scheduledTime: scheduledDateTime,
                    isTaken: false,
                  ));
                }
              }
            }
          }
          checkDate = checkDate.add(const Duration(days: 1));
        }
      }

      // Calcular estadísticas
      final stats = AdherenceStats.calculate(
        startDate: startDate,
        endDate: endDate,
        takes: takes,
        medicationNames: medicationNames,
      );

      setState(() {
        _stats = stats;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error al cargar estadísticas: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Text('📊'),
            SizedBox(width: 8),
            Text('Estadísticas de Adherencia'),
          ],
        ),
        elevation: 0,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        foregroundColor: Theme.of(context).textTheme.bodyLarge?.color,
      ),
      body: Column(
        children: [
          _buildPeriodSelector(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                    ? _buildErrorState()
                    : _stats == null
                        ? _buildEmptyState()
                        : _buildStatsContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Período de análisis',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: AnalysisPeriod.values.map((period) {
                final isSelected = period == _selectedPeriod;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(period.label),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _selectedPeriod = period;
                        });
                        _loadStats();
                      }
                    },
                    selectedColor: Theme.of(context).primaryColor.withOpacity(0.2),
                    checkmarkColor: Theme.of(context).primaryColor,
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadStats,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.analytics_outlined,
              size: 80,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 24),
            Text(
              'Sin datos de adherencia',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Comienza a registrar tus medicamentos para ver estadísticas detalladas de adherencia.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildOverviewCard(),
          const SizedBox(height: 16),
          _buildDailyProgressCard(),
          const SizedBox(height: 16),
          _buildMedicationBreakdownCard(),
          const SizedBox(height: 16),
          _buildTimeOfDayCard(),
          const SizedBox(height: 16),
          _buildInsightsCard(),
        ],
      ),
    );
  }

  Widget _buildOverviewCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Icon(
                  Icons.analytics,
                  color: _stats!.adherenceColor,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Resumen de Adherencia',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // Círculo de progreso principal
            Center(
              child: SizedBox(
                height: 120,
                width: 120,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: _stats!.percentage / 100,
                      strokeWidth: 8,
                      color: _stats!.adherenceColor,
                      backgroundColor: Colors.grey.shade300,
                    ),
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${_stats!.percentage.toInt()}%',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: _stats!.adherenceColor,
                            ),
                          ),
                          Text(
                            'Adherencia',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            Text(
              _stats!.adherenceMessage,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: _stats!.adherenceColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'Total programadas',
                    _stats!.totalScheduled.toString(),
                    Colors.blue,
                    Icons.schedule,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Dosis tomadas',
                    _stats!.totalTaken.toString(),
                    Colors.green,
                    Icons.check_circle,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Dosis perdidas',
                    (_stats!.totalScheduled - _stats!.totalTaken).toString(),
                    Colors.red,
                    Icons.cancel,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color, IconData icon) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildDailyProgressCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.calendar_today, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Progreso Diario',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Grid de días con colores
            if (_stats!.dailyAdherence.isNotEmpty) ...[
              SizedBox(
                height: 200,
                child: GridView.builder(
                  scrollDirection: Axis.horizontal,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    childAspectRatio: 1,
                    crossAxisSpacing: 4,
                    mainAxisSpacing: 4,
                  ),
                  itemCount: _stats!.dailyAdherence.length,
                  itemBuilder: (context, index) {
                    final day = _stats!.dailyAdherence[index];
                    return _buildDayCell(day);
                  },
                ),
              ),
              const SizedBox(height: 16),
              _buildLegend(),
            ] else
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text('Sin datos diarios disponibles'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayCell(DailyAdherence day) {
    return Tooltip(
      message: '${day.date.day}/${day.date.month}: ${day.taken}/${day.scheduled} (${day.percentage.toInt()}%)',
      child: Container(
        decoration: BoxDecoration(
          color: day.scheduled > 0 ? day.color.withOpacity(0.7) : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Center(
          child: Text(
            day.date.day.toString(),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: day.scheduled > 0 ? Colors.white : Colors.grey.shade600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildLegendItem('Excelente (90%+)', Colors.green),
        _buildLegendItem('Buena (70-89%)', Colors.orange),
        _buildLegendItem('Baja (<70%)', Colors.red),
        _buildLegendItem('Sin datos', Colors.grey.shade200),
      ],
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildMedicationBreakdownCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.medication, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Por Medicamento',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            if (_stats!.medicationDetails.isNotEmpty)
              ...(_stats!.medicationDetails.values.toList()
                ..sort((a, b) => b.percentage.compareTo(a.percentage)))
                .map((detail) => _buildMedicationRow(detail))
            else
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Sin medicamentos registrados'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMedicationRow(MedicationAdherenceDetail detail) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  detail.medicationName,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '${detail.percentage.toInt()}%',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: detail.color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: LinearProgressIndicator(
                  value: detail.percentage / 100,
                  color: detail.color,
                  backgroundColor: Colors.grey.shade300,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${detail.taken}/${detail.scheduled}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimeOfDayCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.access_time, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Adherencia por Horario',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(child: _buildTimeOfDayItem('🌅', 'Mañana', _stats!.timeOfDayStats['morning']!)),
                Expanded(child: _buildTimeOfDayItem('☀️', 'Tarde', _stats!.timeOfDayStats['afternoon']!)),
                Expanded(child: _buildTimeOfDayItem('🌙', 'Noche', _stats!.timeOfDayStats['evening']!)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeOfDayItem(String emoji, String label, int count) {
    final total = _stats!.timeOfDayStats.values.fold(0, (sum, value) => sum + value);
    final percentage = total > 0 ? (count / total * 100) : 0.0;
    
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 24)),
        const SizedBox(height: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$count dosis',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey.shade600,
          ),
        ),
        Text(
          '${percentage.toInt()}%',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).primaryColor,
          ),
        ),
      ],
    );
  }

  Widget _buildInsightsCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.lightbulb_outline, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Insights y Recomendaciones',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            ..._generateInsights().map((insight) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(insight.icon, size: 16, color: insight.color),
                  const SizedBox(width: 8),
                  Expanded(child: Text(insight.text)),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }

  List<Insight> _generateInsights() {
    final insights = <Insight>[];

    // Insight sobre adherencia general
    if (_stats!.percentage >= 90) {
      insights.add(Insight(
        text: '¡Excelente trabajo! Mantienes una adherencia muy alta.',
        icon: Icons.star,
        color: Colors.green,
      ));
    } else if (_stats!.percentage >= 70) {
      insights.add(Insight(
        text: 'Buena adherencia, pero hay espacio para mejorar. Considera configurar recordatorios adicionales.',
        icon: Icons.info,
        color: Colors.orange,
      ));
    } else {
      insights.add(Insight(
        text: 'Tu adherencia es baja. Te recomendamos revisar tus horarios y activar notificaciones.',
        icon: Icons.warning,
        color: Colors.red,
      ));
    }

    // Insight sobre mejor momento del día
    insights.add(Insight(
      text: 'Tu mejor momento para tomar medicamentos es: ${_stats!.bestTimeOfDay}',
      icon: Icons.schedule,
      color: Colors.blue,
    ));

    // Insight sobre consistencia
    if (_stats!.dailyAdherence.isNotEmpty) {
      final consistentDays = _stats!.dailyAdherence.where((d) => d.percentage >= 80).length;
      final totalDays = _stats!.dailyAdherence.length;
      
      if (consistentDays / totalDays >= 0.8) {
        insights.add(Insight(
          text: 'Eres muy consistente día a día. ¡Sigue así!',
          icon: Icons.trending_up,
          color: Colors.green,
        ));
      } else {
        insights.add(Insight(
          text: 'Tu adherencia varía entre días. Intenta establecer una rutina más regular.',
          icon: Icons.trending_down,
          color: Colors.orange,
        ));
      }
    }

    return insights;
  }
}

class Insight {
  final String text;
  final IconData icon;
  final Color color;

  Insight({
    required this.text,
    required this.icon,
    required this.color,
  });
}