import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../medication_model.dart' as med;
import '../../../core/services/firestore_service.dart';
import '../services/medication_notification_service.dart';
import '../services/medication_export_service.dart';
import 'add_medication_screen.dart';
import 'medication_list_screen.dart';

class DailyPillboxScreen extends StatefulWidget {
  const DailyPillboxScreen({super.key});

  @override
  State<DailyPillboxScreen> createState() => _DailyPillboxScreenState();
}

class _DailyPillboxScreenState extends State<DailyPillboxScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final MedicationNotificationService _notificationService = MedicationNotificationService.instance;
  final MedicationExportService _exportService = MedicationExportService();
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Text('💊'),
            SizedBox(width: 8),
            Text('Pastillero Digital'),
          ],
        ),
        elevation: 0,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        foregroundColor: Theme.of(context).textTheme.bodyLarge?.color,
        actions: [
          IconButton(
            onPressed: () async {
              final user = FirebaseAuth.instance.currentUser;
              if (user == null) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Generando PDF…')),
              );
              try {
                await _exportService.exportUserMedications(user.uid);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('PDF listo. Revisa tus descargas.')),
                );
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('No se pudo exportar: $e')),
                );
              }
            },
            icon: const Icon(Icons.picture_as_pdf),
            tooltip: 'Exportar a PDF',
          ),
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const MedicationListScreen(),
                ),
              );
            },
            icon: const Icon(Icons.list),
            tooltip: 'Ver todos los medicamentos',
          ),
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const AddMedicationScreen(),
                ),
              );
            },
            icon: const Icon(Icons.add),
            tooltip: 'Agregar medicamento',
          ),
        ],
      ),
      body: Column(
        children: [
          _buildDateSelector(),
          Expanded(child: _buildMedicationSchedule()),
        ],
      ),
    );
  }

  Widget _buildDateSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Horario de medicamentos',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 80,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 7,
              itemBuilder: (context, index) {
                final date = DateTime.now().add(Duration(days: index - 1));
                final isSelected = _isSameDate(date, _selectedDate);
                final isToday = _isSameDate(date, DateTime.now());

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedDate = date;
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.only(right: 12),
                    width: 60,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Theme.of(context).primaryColor
                          : isToday
                              ? Theme.of(context).primaryColor.withOpacity(0.1)
                              : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: isToday && !isSelected
                          ? Border.all(color: Theme.of(context).primaryColor)
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _getDayName(date),
                          style: TextStyle(
                            fontSize: 12,
                            color: isSelected
                                ? Colors.white
                                : isToday
                                    ? Theme.of(context).primaryColor
                                    : Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          date.day.toString(),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isSelected
                                ? Colors.white
                                : isToday
                                    ? Theme.of(context).primaryColor
                                    : Colors.grey.shade800,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMedicationSchedule() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Center(
        child: Text('Error: Usuario no autenticado'),
      );
    }

    return FutureBuilder<List<med.Medication>>(
      future: _firestoreService.getTodayMedications(user.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 16),
                Text('Error al cargar medicamentos: ${snapshot.error}'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => setState(() {}),
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          );
        }

        final medications = snapshot.data ?? [];
        
        // Filtrar por fecha seleccionada
        final filteredMedications = medications
            .where((med) => med.shouldTakeToday(_selectedDate))
            .toList();

        if (filteredMedications.isEmpty) {
          return _buildEmptySchedule();
        }

        // Agrupar por período del día
        final medicationsByPeriod = <med.TimeOfDay, List<_MedicationScheduleItem>>{};
        
        for (final medication in filteredMedications) {
          for (final time in medication.times) {
            if (!medicationsByPeriod.containsKey(time.timeOfDay)) {
              medicationsByPeriod[time.timeOfDay] = [];
            }
            medicationsByPeriod[time.timeOfDay]!.add(
              _MedicationScheduleItem(medication, time),
            );
          }
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Estadísticas del día
            _buildDayStats(filteredMedications),
            const SizedBox(height: 24),
            
            // Medicamentos por período
            ...med.TimeOfDay.values.map((period) {
              final items = medicationsByPeriod[period] ?? [];
              if (items.isEmpty) return const SizedBox.shrink();
              
              return Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: _buildPeriodSection(period, items),
              );
            }).toList(),
          ],
        );
      },
    );
  }

  Widget _buildEmptySchedule() {
    final isToday = _isSameDate(_selectedDate, DateTime.now());
    
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isToday ? Icons.check_circle_outline : Icons.event_available,
              size: 80,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 24),
            Text(
              isToday 
                  ? '¡Sin medicamentos hoy!'
                  : 'Sin medicamentos programados',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              isToday
                  ? 'Puedes descansar tranquilo. No tienes medicamentos programados para hoy.'
                  : 'No tienes medicamentos programados para esta fecha.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
            if (isToday) ...[
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const AddMedicationScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('Agregar medicamento'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDayStats(List<med.Medication> medications) {
    return FutureBuilder<List<med.MedicationTake>>(
      future: _firestoreService.getMedicationTakes(
        FirebaseAuth.instance.currentUser!.uid,
        date: _selectedDate,
      ),
      builder: (context, snapshot) {
        final takes = snapshot.data ?? [];
        
        // Calcular totales
        int totalScheduled = 0;
        int totalTaken = 0;
        
        for (final medication in medications) {
          totalScheduled += medication.times.length;
        }
        
        totalTaken = takes.where((take) => take.isTaken).length;
        
        final percentage = totalScheduled > 0 ? (totalTaken / totalScheduled * 100).round() : 0;
        
        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.analytics_outlined,
                      color: Theme.of(context).primaryColor,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _isSameDate(_selectedDate, DateTime.now()) 
                          ? 'Progreso de hoy'
                          : 'Progreso del día',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatItem(
                        'Programadas',
                        totalScheduled.toString(),
                        Colors.blue,
                        Icons.schedule,
                      ),
                    ),
                    Expanded(
                      child: _buildStatItem(
                        'Tomadas',
                        totalTaken.toString(),
                        Colors.green,
                        Icons.check_circle,
                      ),
                    ),
                    Expanded(
                      child: _buildStatItem(
                        'Adherencia',
                        '$percentage%',
                        percentage >= 80 ? Colors.green : 
                         percentage >= 60 ? Colors.orange : Colors.red,
                        Icons.trending_up,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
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
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildPeriodSection(med.TimeOfDay period, List<_MedicationScheduleItem> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: period.color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: period.color.withOpacity(0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(period.icon, style: const TextStyle(fontSize: 16)),
              const SizedBox(width: 8),
              Text(
                period.label,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: period.color,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: period.color,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  items.length.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...items.map((item) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _buildMedicationCard(item),
        )),
      ],
    );
  }

  Widget _buildMedicationCard(_MedicationScheduleItem item) {
    return FutureBuilder<med.MedicationTake?>(
      future: _getMedicationTake(item),
      builder: (context, snapshot) {
        final take = snapshot.data;
        final isTaken = take?.isTaken ?? false;
        
        return Card(
          elevation: isTaken ? 1 : 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: isTaken
                  ? Border.all(color: Colors.green, width: 2)
                  : null,
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: item.time.timeOfDay.color.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  item.time.timeOfDay.icon,
                  style: const TextStyle(fontSize: 20),
                ),
              ),
              title: Text(
                item.medication.name,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  decoration: isTaken ? TextDecoration.lineThrough : null,
                  color: isTaken ? Colors.grey.shade600 : null,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Dosis: ${item.medication.dosage}'),
                  if (item.time.specificTime != null)
                    Text(
                      'Hora: ${item.time.specificTime!.hour.toString().padLeft(2, '0')}:${item.time.specificTime!.minute.toString().padLeft(2, '0')}',
                      style: TextStyle(color: item.time.timeOfDay.color),
                    ),
                  if (item.time.notes != null)
                    Text(
                      item.time.notes!,
                      style: const TextStyle(fontStyle: FontStyle.italic),
                    ),
                ],
              ),
              trailing: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isTaken)
                    const Icon(Icons.check_circle, color: Colors.green)
                  else
                    IconButton(
                      onPressed: _isLoading ? null : () => _markAsTaken(item, take),
                      icon: const Icon(Icons.medication),
                      tooltip: 'Marcar como tomado',
                      style: IconButton.styleFrom(
                        backgroundColor: item.time.timeOfDay.color.withOpacity(0.1),
                      ),
                    ),
                  if (take != null && take.isTaken)
                    Text(
                      take.takenTime != null
                          ? '${take.takenTime!.hour.toString().padLeft(2, '0')}:${take.takenTime!.minute.toString().padLeft(2, '0')}'
                          : 'Tomado',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.green,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
              onLongPress: isTaken ? () => _showUndoDialog(item, take!) : null,
            ),
          ),
        );
      },
    );
  }

  Future<med.MedicationTake?> _getMedicationTake(_MedicationScheduleItem item) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;

    // Crear un DateTime para la dosis programada
    DateTime scheduledTime = _selectedDate;
    if (item.time.specificTime != null) {
      scheduledTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        item.time.specificTime!.hour,
        item.time.specificTime!.minute,
      );
    }

    return await _firestoreService.getMedicationTakeBySchedule(
      user.uid,
      item.medication.id!,
      scheduledTime,
    );
  }

  Future<void> _markAsTaken(_MedicationScheduleItem item, med.MedicationTake? existingTake) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final now = DateTime.now();
      DateTime scheduledTime = _selectedDate;
      
      if (item.time.specificTime != null) {
        scheduledTime = DateTime(
          _selectedDate.year,
          _selectedDate.month,
          _selectedDate.day,
          item.time.specificTime!.hour,
          item.time.specificTime!.minute,
        );
      }

      if (existingTake != null && existingTake.id != null) {
        // Actualizar registro existente
        final updatedTake = med.MedicationTake(
          id: existingTake.id,
          medicationId: item.medication.id!,
          scheduledTime: scheduledTime,
          takenTime: now,
          isTaken: true,
          notes: existingTake.notes,
        );
        
        await _firestoreService.updateMedicationTake(user.uid, existingTake.id!, updatedTake);
      } else {
        // Crear nuevo registro
        final take = med.MedicationTake(
          medicationId: item.medication.id!,
          scheduledTime: scheduledTime,
          takenTime: now,
          isTaken: true,
        );
        
        await _firestoreService.recordMedicationTake(user.uid, take);
      }

      // Actualizar notificaciones para este medicamento
      await _notificationService.updateNotificationAfterTaken(
        item.medication.id!,
        scheduledTime,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ ${item.medication.name} marcado como tomado'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
        setState(() {});
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al marcar medicamento: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showUndoDialog(_MedicationScheduleItem item, med.MedicationTake take) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Desmarcar medicamento'),
        content: Text(
          '¿Quieres desmarcar "${item.medication.name}" como tomado?',
        ),
  actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _undoMedicationTake(item, take);
            },
            child: const Text('Desmarcar'),
          ),
        ],
      ),
    );
  }

  Future<void> _undoMedicationTake(_MedicationScheduleItem item, med.MedicationTake take) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null || take.id == null) return;

      final updatedTake = med.MedicationTake(
        id: take.id,
        medicationId: take.medicationId,
        scheduledTime: take.scheduledTime,
        takenTime: null,
        isTaken: false,
        notes: take.notes,
      );

      await _firestoreService.updateMedicationTake(user.uid, take.id!, updatedTake);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${item.medication.name} desmarcado'),
            backgroundColor: Colors.orange,
          ),
        );
        setState(() {});
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al desmarcar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  bool _isSameDate(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String _getDayName(DateTime date) {
    const days = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
    return days[date.weekday - 1];
  }
}

class _MedicationScheduleItem {
  final med.Medication medication;
  final med.MedicationTime time;

  _MedicationScheduleItem(this.medication, this.time);
}