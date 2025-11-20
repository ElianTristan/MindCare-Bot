import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../medication_model.dart' as med;
import '../../../core/services/firestore_service.dart';
import '../../../core/widgets/animated_widgets.dart';
import '../../../core/widgets/lottie_widgets.dart';
import '../services/medication_notification_service.dart';
import 'add_medication_screen.dart';

class MedicationListScreen extends StatefulWidget {
  const MedicationListScreen({super.key});

  @override
  State<MedicationListScreen> createState() => _MedicationListScreenState();
}

class _MedicationListScreenState extends State<MedicationListScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final MedicationNotificationService _notificationService =
      MedicationNotificationService.instance;
  bool _showInactive = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Medicamentos'),
        elevation: 0,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        foregroundColor: Theme.of(context).textTheme.bodyLarge?.color,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (String value) {
              if (value == 'toggle_inactive') {
                setState(() {
                  _showInactive = !_showInactive;
                });
              } else if (value == 'test_notifications') {
                _testNotifications();
              }
            },
            itemBuilder: (BuildContext context) => [
              PopupMenuItem<String>(
                value: 'toggle_inactive',
                child: Row(
                  children: [
                    Icon(_showInactive
                        ? Icons.visibility_off
                        : Icons.visibility),
                    const SizedBox(width: 8),
                    Text(_showInactive
                        ? 'Ocultar inactivos'
                        : 'Mostrar inactivos'),
                  ],
                ),
              ),
              const PopupMenuItem<String>(
                value: 'test_notifications',
                child: Row(
                  children: [
                    Icon(Icons.notifications_active),
                    SizedBox(width: 8),
                    Text('Probar notificaciones'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const AddMedicationScreen(),
            ),
          );
        },
        tooltip: 'Agregar medicamento',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Center(
        child: Text('Error: Usuario no autenticado'),
      );
    }

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _firestoreService.medicationsStream(user.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const AnimatedSkeletonList(itemCount: 5);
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

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _buildEmptyState();
        }

        final medications = snapshot.data!.docs
            .map((doc) => med.Medication.fromFirestore(doc))
            .where((medication) => _showInactive || medication.isActive)
            .toList();

        if (medications.isEmpty) {
          return _buildEmptyState(isFiltered: true);
        }

        // Separar medicamentos activos e inactivos
        final activeMedications = medications.where((m) => m.isActive).toList();
        final inactiveMedications =
            medications.where((m) => !m.isActive).toList();

        return CustomScrollView(
          slivers: [
            if (activeMedications.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Text(
                    'Medicamentos Activos',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.green.shade700,
                        ),
                  ),
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                    child: _buildMedicationCard(activeMedications[index], index),
                  ),
                  childCount: activeMedications.length,
                ),
              ),
            ],
            if (inactiveMedications.isNotEmpty && _showInactive) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                  child: Text(
                    'Medicamentos Inactivos',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade600,
                        ),
                  ),
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                    child: _buildMedicationCard(inactiveMedications[index], activeMedications.length + index),
                  ),
                  childCount: inactiveMedications.length,
                ),
              ),
            ],
            // Espacio extra al final para el FAB
            const SliverToBoxAdapter(
              child: SizedBox(height: 80),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState({bool isFiltered = false}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isFiltered ? Icons.filter_alt_off : Icons.medication_outlined,
              size: 80,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 24),
            Text(
              isFiltered
                  ? 'No hay medicamentos con el filtro actual'
                  : '¡Comienza tu tratamiento!',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade600,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              isFiltered
                  ? 'Cambia los filtros para ver más medicamentos'
                  : 'Agrega tu primer medicamento para comenzar a organizar tu pastillero digital',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.grey.shade600,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            if (!isFiltered)
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const AddMedicationScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('Agregar mi primer medicamento'),
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMedicationCard(med.Medication medication, int index) {
    return AnimatedPremiumCard(
      delay: index * 50,
      padding: const EdgeInsets.all(16),
      onTap: () => _editMedication(medication),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
              // Encabezado con nombre y estado
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          medication.name,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: medication.isActive
                                        ? Theme.of(context)
                                            .textTheme
                                            .bodyLarge
                                            ?.color
                                        : Colors.grey.shade600,
                                  ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          medication.dosage,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: medication.isActive
                                        ? Theme.of(context).primaryColor
                                        : Colors.grey.shade500,
                                    fontWeight: FontWeight.w500,
                                  ),
                        ),
                      ],
                    ),
                  ),

                  // Estado y menú de acciones
                  Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: medication.isActive
                              ? Colors.green.withOpacity(0.1)
                              : Colors.grey.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: medication.isActive
                                ? Colors.green.withOpacity(0.3)
                                : Colors.grey.withOpacity(0.3),
                          ),
                        ),
                        child: Text(
                          medication.isActive ? 'Activo' : 'Inactivo',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: medication.isActive
                                ? Colors.green.shade700
                                : Colors.grey.shade600,
                          ),
                        ),
                      ),
                      PopupMenuButton<String>(
                        icon:
                            Icon(Icons.more_vert, color: Colors.grey.shade600),
                        onSelected: (String value) {
                          switch (value) {
                            case 'edit':
                              _editMedication(medication);
                              break;
                            case 'toggle_status':
                              _toggleMedicationStatus(medication);
                              break;
                            case 'delete':
                              _showDeleteDialog(medication);
                              break;
                          }
                        },
                        itemBuilder: (BuildContext context) => [
                          const PopupMenuItem<String>(
                            value: 'edit',
                            child: ListTile(
                              leading: Icon(Icons.edit),
                              title: Text('Editar'),
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                          PopupMenuItem<String>(
                            value: 'toggle_status',
                            child: ListTile(
                              leading: Icon(medication.isActive
                                  ? Icons.pause
                                  : Icons.play_arrow),
                              title: Text(
                                  medication.isActive ? 'Pausar' : 'Activar'),
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                          const PopupMenuItem<String>(
                            value: 'delete',
                            child: ListTile(
                              leading: Icon(Icons.delete, color: Colors.red),
                              title: Text('Eliminar',
                                  style: TextStyle(color: Colors.red)),
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),

              // Frecuencia
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.schedule, size: 16, color: Colors.grey.shade600),
                  const SizedBox(width: 6),
                  Text(
                    medication.frequency.label,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ],
              ),

              // Horarios de toma
              if (medication.times.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: medication.times
                      .map((time) => _buildTimeChip(time))
                      .toList(),
                ),
              ],

              // Instrucciones y notas
              if (medication.instructions != null ||
                  medication.notes != null) ...[
                const SizedBox(height: 12),
                if (medication.instructions != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline,
                            size: 16, color: Colors.blue.shade600),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            medication.instructions!,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Colors.blue.shade600,
                                    ),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (medication.notes != null)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.note_alt,
                          size: 16, color: Colors.grey.shade600),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          medication.notes!,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.grey.shade600,
                                    fontStyle: FontStyle.italic,
                                  ),
                        ),
                      ),
                    ],
                  ),
              ],

              // Próxima dosis (solo para medicamentos activos)
              if (medication.isActive) ...[
                const SizedBox(height: 12),
                _buildNextDoseInfo(medication),
              ],
            ],
          ),
    );
  }

  Widget _buildTimeChip(med.MedicationTime time) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: time.timeOfDay.color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: time.timeOfDay.color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(time.timeOfDay.icon, style: const TextStyle(fontSize: 12)),
          const SizedBox(width: 4),
          Text(
            time.timeOfDay.label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: time.timeOfDay.color,
            ),
          ),
          if (time.specificTime != null) ...[
            const SizedBox(width: 4),
            Text(
              '${time.specificTime!.hour.toString().padLeft(2, '0')}:${time.specificTime!.minute.toString().padLeft(2, '0')}',
              style: TextStyle(
                fontSize: 12,
                color: time.timeOfDay.color,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNextDoseInfo(med.Medication medication) {
    final nextDose = medication.getNextDoseTime();

    if (nextDose == null) {
      return Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(Icons.schedule_outlined,
                size: 16, color: Colors.grey.shade600),
            const SizedBox(width: 6),
            Text(
              'Sin próximas dosis programadas',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade600,
                  ),
            ),
          ],
        ),
      );
    }

    final now = DateTime.now();
    final isToday = nextDose.year == now.year &&
        nextDose.month == now.month &&
        nextDose.day == now.day;
    final isTomorrow = nextDose.year == now.year &&
        nextDose.month == now.month &&
        nextDose.day == now.day + 1;

    String timeText;
    if (isToday) {
      timeText =
          'Hoy a las ${nextDose.hour.toString().padLeft(2, '0')}:${nextDose.minute.toString().padLeft(2, '0')}';
    } else if (isTomorrow) {
      timeText =
          'Mañana a las ${nextDose.hour.toString().padLeft(2, '0')}:${nextDose.minute.toString().padLeft(2, '0')}';
    } else {
      timeText =
          '${nextDose.day}/${nextDose.month} a las ${nextDose.hour.toString().padLeft(2, '0')}:${nextDose.minute.toString().padLeft(2, '0')}';
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.access_time,
              size: 16, color: Theme.of(context).primaryColor),
          const SizedBox(width: 6),
          Text(
            'Próxima dosis: $timeText',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).primaryColor,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }

  void _editMedication(med.Medication medication) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AddMedicationScreen(medicationToEdit: medication),
      ),
    );
  }

  Future<void> _toggleMedicationStatus(med.Medication medication) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final updatedMedication = med.Medication(
        id: medication.id,
        name: medication.name,
        dosage: medication.dosage,
        instructions: medication.instructions,
        notes: medication.notes,
        frequency: medication.frequency,
        times: medication.times,
        startDate: medication.startDate,
        endDate: medication.endDate,
        isActive: !medication.isActive,
        createdAt: medication.createdAt,
      );

      await _firestoreService.updateMedication(
          user.uid, medication.id!, updatedMedication);

      // Actualizar notificaciones
      if (!medication.isActive) {
        // Si se está activando, programar notificaciones
        await _notificationService.scheduleAllMedicationNotifications();
      } else {
        // Si se está pausando, cancelar notificaciones de este medicamento
        await _notificationService
            .cancelMedicationNotifications(medication.id!);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              medication.isActive
                  ? 'Medicamento pausado exitosamente'
                  : 'Medicamento activado exitosamente',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al cambiar estado: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showDeleteDialog(med.Medication medication) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar medicamento'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('¿Estás seguro de que quieres eliminar "${medication.name}"?'),
            const SizedBox(height: 8),
            const Text(
              'Esta acción no se puede deshacer.',
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _deleteMedication(medication);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  Future<void> _testNotifications() async {
    try {
      final success =
          await _notificationService.showTestMedicationNotification();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success
                ? '✅ Notificación de prueba enviada'
                : '❌ Error al enviar notificación'),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _deleteMedication(med.Medication medication) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      // Cancelar notificaciones antes de eliminar
      await _notificationService.cancelMedicationNotifications(medication.id!);
      await _firestoreService.deleteMedication(user.uid, medication.id!);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Medicamento eliminado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al eliminar medicamento: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
