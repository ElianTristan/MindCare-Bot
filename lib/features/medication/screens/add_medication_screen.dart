import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../medication_model.dart' as med;
import '../../../core/services/firestore_service.dart';
import '../services/medication_notification_service.dart';

class AddMedicationScreen extends StatefulWidget {
  final med.Medication? medicationToEdit;

  const AddMedicationScreen({
    super.key,
    this.medicationToEdit,
  });

  @override
  State<AddMedicationScreen> createState() => _AddMedicationScreenState();
}

class _AddMedicationScreenState extends State<AddMedicationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _dosageController = TextEditingController();
  final _instructionsController = TextEditingController();
  final _notesController = TextEditingController();

  final FirestoreService _firestoreService = FirestoreService();
  final MedicationNotificationService _notificationService = MedicationNotificationService.instance;
  bool _isLoading = false;

  med.MedicationFrequency _selectedFrequency = med.MedicationFrequency.daily;
  List<med.MedicationTime> _medicationTimes = [];

  @override
  void initState() {
    super.initState();
    if (widget.medicationToEdit != null) {
      _loadMedicationData();
    }
  }

  void _loadMedicationData() {
    final med = widget.medicationToEdit!;
    _nameController.text = med.name;
    _dosageController.text = med.dosage;
    _instructionsController.text = med.instructions ?? '';
    _notesController.text = med.notes ?? '';
    _selectedFrequency = med.frequency;
    _medicationTimes = List.from(med.times);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    _instructionsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.medicationToEdit != null
              ? 'Editar Medicamento'
              : 'Agregar Medicamento',
        ),
        elevation: 0,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        foregroundColor: Theme.of(context).textTheme.bodyLarge?.color,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBasicInfoSection(),
              const SizedBox(height: 24),
              _buildFrequencySection(),
              const SizedBox(height: 24),
              _buildTimesSection(),
              const SizedBox(height: 32),
              _buildSaveButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBasicInfoSection() {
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
                Icon(Icons.medication,
                    color: Theme.of(context).primaryColor, size: 24),
                const SizedBox(width: 8),
                Text(
                  'Información del medicamento',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nombre del medicamento *',
                hintText: 'Ej: Paracetamol',
                prefixIcon: Icon(Icons.local_pharmacy),
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'El nombre es obligatorio';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _dosageController,
              decoration: const InputDecoration(
                labelText: 'Dosis *',
                hintText: 'Ej: 500mg, 1 pastilla',
                prefixIcon: Icon(Icons.straighten),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'La dosis es obligatoria';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _instructionsController,
              decoration: const InputDecoration(
                labelText: 'Instrucciones',
                hintText: 'Ej: Tomar con comida, antes de dormir',
                prefixIcon: Icon(Icons.info_outline),
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notas adicionales',
                hintText: 'Efectos secundarios, recordatorios...',
                prefixIcon: Icon(Icons.note_alt),
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFrequencySection() {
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
                Icon(Icons.schedule,
                    color: Theme.of(context).primaryColor, size: 24),
                const SizedBox(width: 8),
                Text(
                  'Frecuencia',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...med.MedicationFrequency.values.map((frequency) => RadioListTile(
                  title: Text(frequency.label),
                  subtitle: Text(_getFrequencyDescription(frequency)),
                  value: frequency,
                  groupValue: _selectedFrequency,
                  onChanged: (med.MedicationFrequency? value) {
                    if (value != null) {
                      setState(() {
                        _selectedFrequency = value;
                      });
                    }
                  },
                  activeColor: Theme.of(context).primaryColor,
                )),
          ],
        ),
      ),
    );
  }

  String _getFrequencyDescription(med.MedicationFrequency frequency) {
    switch (frequency) {
      case med.MedicationFrequency.daily:
        return 'Todos los días';
      case med.MedicationFrequency.everyOtherDay:
        return 'Día por medio (lunes, miércoles, viernes...)';
      case med.MedicationFrequency.weekly:
        return 'Una vez por semana';
      case med.MedicationFrequency.asNeeded:
        return 'Solo cuando sea necesario';
    }
  }

  Widget _buildTimesSection() {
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
                Icon(Icons.access_time,
                    color: Theme.of(context).primaryColor, size: 24),
                const SizedBox(width: 8),
                Text(
                  'Horarios',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: _addMedicationTime,
                  icon: const Icon(Icons.add),
                  label: const Text('Agregar'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_medicationTimes.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.info_outline, color: Colors.grey.shade600),
                    const SizedBox(width: 8),
                    Text(
                      'Agrega al menos un horario',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ],
                ),
              )
            else
              ..._medicationTimes
                  .asMap()
                  .entries
                  .map((entry) =>
                      _buildMedicationTimeCard(entry.key, entry.value))
                  .toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildMedicationTimeCard(
      int index, med.MedicationTime medicationTime) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Icono y color del periodo
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: medicationTime.timeOfDay.color.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Text(
                medicationTime.timeOfDay.icon,
                style: const TextStyle(fontSize: 20),
              ),
            ),
            const SizedBox(width: 12),

            // Información del horario
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    medicationTime.timeOfDay.label,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: medicationTime.timeOfDay.color,
                        ),
                  ),
                  if (medicationTime.specificTime != null)
                    Text(
                      'Hora específica: ${_formatTimeOfDay(medicationTime.specificTime!)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  if (medicationTime.notes != null &&
                      medicationTime.notes!.isNotEmpty)
                    Text(
                      'Nota: ${medicationTime.notes}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontStyle: FontStyle.italic,
                          ),
                    ),
                ],
              ),
            ),

            // Botones de acción
            IconButton(
              onPressed: () => _editMedicationTime(index),
              icon: const Icon(Icons.edit, size: 20),
              tooltip: 'Editar',
            ),
            IconButton(
              onPressed: () => _removeMedicationTime(index),
              icon: const Icon(Icons.delete, size: 20, color: Colors.red),
              tooltip: 'Eliminar',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _saveMedication,
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: _isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : Text(
                widget.medicationToEdit != null
                    ? 'Guardar cambios'
                    : 'Agregar medicamento',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
      ),
    );
  }

  void _addMedicationTime() {
    _showMedicationTimeDialog();
  }

  void _editMedicationTime(int index) {
    _showMedicationTimeDialog(
        medicationTime: _medicationTimes[index], index: index);
  }

  void _removeMedicationTime(int index) {
    setState(() {
      _medicationTimes.removeAt(index);
    });
  }

  void _showMedicationTimeDialog(
      {med.MedicationTime? medicationTime, int? index}) {
    med.TimeOfDay selectedTimeOfDay =
        medicationTime?.timeOfDay ?? med.TimeOfDay.morning;
    TimeOfDay? selectedSpecificTime = medicationTime?.specificTime;
    final notesController =
        TextEditingController(text: medicationTime?.notes ?? '');

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
              medicationTime != null ? 'Editar horario' : 'Agregar horario'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Periodo del día:'),
                const SizedBox(height: 8),
                ...med.TimeOfDay.values
                    .map((timeOfDay) => RadioListTile<med.TimeOfDay>(
                          title: Row(
                            children: [
                              Text(timeOfDay.icon,
                                  style: const TextStyle(fontSize: 16)),
                              const SizedBox(width: 8),
                              Text(timeOfDay.label),
                            ],
                          ),
                          value: timeOfDay,
                          groupValue: selectedTimeOfDay,
                          onChanged: (value) {
                            if (value != null) {
                              setDialogState(() {
                                selectedTimeOfDay = value;
                              });
                            }
                          },
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                        )),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Text('Hora específica:'),
                    const Spacer(),
                    TextButton(
                      onPressed: () async {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: selectedSpecificTime ??
                              const TimeOfDay(hour: 8, minute: 0),
                        );
                        if (time != null) {
                          setDialogState(() {
                            selectedSpecificTime = time;
                          });
                        }
                      },
                      child: Text(
                        selectedSpecificTime != null
                            ? _formatTimeOfDay(selectedSpecificTime!)
                            : 'Seleccionar',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: notesController,
                  decoration: const InputDecoration(
                    labelText: 'Notas (opcional)',
                    hintText: 'Ej: con comida, en ayunas...',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                final newMedicationTime = med.MedicationTime(
                  timeOfDay: selectedTimeOfDay,
                  specificTime: selectedSpecificTime,
                  notes: notesController.text.trim().isNotEmpty
                      ? notesController.text.trim()
                      : null,
                );

                setState(() {
                  if (index != null) {
                    _medicationTimes[index] = newMedicationTime;
                  } else {
                    _medicationTimes.add(newMedicationTime);
                  }
                });

                Navigator.of(context).pop();
              },
              child: Text(medicationTime != null ? 'Guardar' : 'Agregar'),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Future<void> _saveMedication() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_medicationTimes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debes agregar al menos un horario'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error: Usuario no autenticado'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final medication = med.Medication(
        id: widget.medicationToEdit?.id,
        name: _nameController.text.trim(),
        dosage: _dosageController.text.trim(),
        instructions: _instructionsController.text.trim().isNotEmpty
            ? _instructionsController.text.trim()
            : null,
        notes: _notesController.text.trim().isNotEmpty
            ? _notesController.text.trim()
            : null,
        frequency: _selectedFrequency,
        times: _medicationTimes,
        isActive: true,
        startDate: DateTime.now(),
        createdAt: widget.medicationToEdit?.createdAt ?? DateTime.now(),
      );

      if (widget.medicationToEdit != null && medication.id != null) {
        await _firestoreService.updateMedication(
            user.uid, medication.id!, medication);
        
        // Actualizar notificaciones
        await _notificationService.cancelMedicationNotifications(medication.id!);
        if (medication.isActive) {
          await _notificationService.scheduleAllMedicationNotifications();
        }
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Medicamento actualizado exitosamente'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        await _firestoreService.addMedication(user.uid, medication);
        
        // Programar notificaciones para el nuevo medicamento
        await _notificationService.scheduleAllMedicationNotifications();
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Medicamento agregado exitosamente'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar el medicamento: $e'),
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
}
