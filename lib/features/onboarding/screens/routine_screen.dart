import 'package:flutter/material.dart';
import '../../../core/services/onboarding_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/widgets/selectable_chip.dart';
import '../../../core/avatar/avatar_view.dart';
import '../../../core/avatar/avatar_scope.dart';

// Clase para manejar entradas de medicamentos
class MedicationEntry {
  String name;
  String
      frequency; // 'Diario', 'Cada 8 horas', 'Cada 12 horas', 'Cada hora', 'Personalizado'
  List<TimeOfDay> times;
  String notes;

  MedicationEntry({
    required this.name,
    this.frequency = 'Diario',
    List<TimeOfDay>? times,
    this.notes = '',
  }) : times = times ?? [const TimeOfDay(hour: 8, minute: 0)];
}

class RoutineScreen extends StatefulWidget {
  const RoutineScreen({super.key});

  @override
  State<RoutineScreen> createState() => _RoutineScreenState();
}

class _RoutineScreenState extends State<RoutineScreen> {
  bool _notifications = onboardingService.notifications;
  String _time = onboardingService.checkInTime; // Mañana | Tarde | Noche
  String _cadence =
      onboardingService.cadence; // Diario | 3 veces por semana | Semanal

  // Estados para medicamentos
  bool _takesMedication = false;
  final List<MedicationEntry> _medications = [];

  Color _tintForRoutine(String label) {
    final k = label.toLowerCase();
    if (k.contains('mañana') || k.contains('manana')) return Colors.amber;
    if (k.contains('tarde')) return Colors.orangeAccent;
    if (k.contains('noche')) return Colors.indigo;
    if (k.contains('diario')) {
      return AppColors.success; // hábito diario positivo
    }
    if (k.contains('3 veces')) return Colors.blueGrey; // intermedio
    if (k.contains('semanal')) return AppColors.secondary; // suave
    return AppColors.primary;
  }

  void _next() {
    onboardingService.notifications = _notifications;
    onboardingService.checkInTime = _time;
    onboardingService.cadence = _cadence;
    // TODO: Guardar configuración de medicamentos
    Navigator.pushNamed(context, '/onboarding/finish');
  }

  void _addMedication() {
    setState(() {
      _medications.add(MedicationEntry(name: ''));
    });
  }

  void _removeMedication(int index) {
    setState(() {
      _medications.removeAt(index);
    });
  }

  Widget _buildMedicationCard(int index) {
    final medication = _medications[index];
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  decoration: InputDecoration(
                    labelText: 'Nombre del medicamento',
                    hintText: 'Ej: Sertralina, Lorazepam...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  onChanged: (value) {
                    medication.name = value;
                  },
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () => _removeMedication(index),
                icon: const Icon(Icons.delete_outline, color: Colors.red),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text('Frecuencia:', style: AppTextStyles.medicationName),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final freq in [
                'Diario',
                'Cada 8 horas',
                'Cada 12 horas',
                'Cada hora'
              ])
                SelectableChip(
                  label: freq,
                  icon: Icons.schedule,
                  selected: medication.frequency == freq,
                  tintColor: AppColors.primary,
                  onTap: () => setState(() {
                    medication.frequency = freq;
                    // Actualizar horarios según frecuencia
                    _updateTimesForFrequency(medication);
                  }),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text('Horarios:', style: AppTextStyles.medicationName),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (int i = 0; i < medication.times.length; i++)
                GestureDetector(
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: medication.times[i],
                    );
                    if (picked != null) {
                      setState(() {
                        medication.times[i] = picked;
                      });
                    }
                  },
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border:
                          Border.all(color: AppColors.primary.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${medication.times[i].hour.toString().padLeft(2, '0')}:${medication.times[i].minute.toString().padLeft(2, '0')}',
                          style: AppTextStyles.medicationTime.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () {
                            // quitar horario específico
                            setState(() {
                              medication.times.removeAt(i);
                            });
                          },
                          child: const Icon(
                            Icons.close,
                            size: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // botón para agregar horario adicional
              InkWell(
                onTap: () async {
                  final now = TimeOfDay.now();
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: now,
                  );
                  if (picked != null) {
                    setState(() {
                      medication.times.add(picked);
                    });
                  }
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(16),
                    border:
                        Border.all(color: AppColors.primary.withOpacity(0.12)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.add, size: 16, color: AppColors.primary),
                      const SizedBox(width: 6),
                      Text('Agregar horario',
                          style: AppTextStyles.caption
                              .copyWith(color: AppColors.primary)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _updateTimesForFrequency(MedicationEntry medication) {
    switch (medication.frequency) {
      case 'Diario':
        medication.times = [const TimeOfDay(hour: 8, minute: 0)];
        break;
      case 'Cada 8 horas':
        medication.times = [
          const TimeOfDay(hour: 8, minute: 0),
          const TimeOfDay(hour: 16, minute: 0),
          const TimeOfDay(hour: 24, minute: 0),
        ];
        break;
      case 'Cada 12 horas':
        medication.times = [
          const TimeOfDay(hour: 8, minute: 0),
          const TimeOfDay(hour: 20, minute: 0),
        ];
        break;
      case 'Cada hora':
        // Solo algunos horarios de ejemplo para cada hora
        medication.times = List.generate(
          6,
          (index) => TimeOfDay(hour: 8 + index * 2, minute: 0),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Mantener un avatar amigable durante la configuración
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AvatarScope.of(context).updateAvatar('principal');
    });
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: AvatarView(size: 36),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 32),

              // Progress indicator
              const LinearProgressIndicator(
                value: 0.75,
                backgroundColor: AppColors.borderLight,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),

              const SizedBox(height: 40),

              // Title + coach
              Text('Configura tu rutina', style: AppTextStyles.onboardingTitle),
              const SizedBox(height: 8),
              const CoachAvatar(
                message:
                    'Te ayudo a configurar recordatorios y tu rutina de medicamentos para cuidar tu bienestar.',
                icon: Icons.medical_services,
              ),

              const SizedBox(height: 32),

              // Notification card
              Container(
                decoration: BoxDecoration(
                  color: _notifications
                      ? AppColors.success.withOpacity(0.06)
                      : AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _notifications
                        ? AppColors.success.withOpacity(0.25)
                        : AppColors.borderLight,
                  ),
                ),
                child: SwitchListTile(
                  value: _notifications,
                  onChanged: (v) => setState(() => _notifications = v),
                  title:
                      Text('Recordatorios diarios', style: AppTextStyles.title),
                  subtitle: Text(
                    'Recibirás notificaciones para ayudarte a mantener tu rutina',
                    style: AppTextStyles.caption,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
              ),

              const SizedBox(height: 24),

              // SECCIÓN DE MEDICAMENTOS
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.medication,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Pastillero Digital',
                                  style: AppTextStyles.title),
                              Text(
                                '¿Tomas algún medicamento regularmente?',
                                style: AppTextStyles.caption,
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: _takesMedication,
                          onChanged: (value) => setState(() {
                            _takesMedication = value;
                            if (!value) {
                              _medications.clear();
                            }
                          }),
                        ),
                      ],
                    ),
                    if (_takesMedication) ...[
                      const SizedBox(height: 16),
                      const Divider(),
                      const SizedBox(height: 16),

                      if (_medications.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.primary.withOpacity(0.2),
                              style: BorderStyle.solid,
                            ),
                          ),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.add_circle_outline,
                                color: AppColors.primary,
                                size: 32,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Agrega tu primer medicamento',
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Lista de medicamentos
                      for (int i = 0; i < _medications.length; i++)
                        _buildMedicationCard(i),

                      const SizedBox(height: 12),

                      // Botón para agregar medicamento
                      OutlinedButton.icon(
                        onPressed: _addMedication,
                        icon: const Icon(Icons.add),
                        label: const Text('Agregar medicamento'),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.primary),
                          foregroundColor: AppColors.primary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Text('¿A qué hora prefieres tu check-in?',
                  style: AppTextStyles.title),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final label in const ['Mañana', 'Tarde', 'Noche'])
                    SelectableChip(
                      label: label,
                      icon: label == 'Mañana'
                          ? Icons.wb_sunny_outlined
                          : label == 'Tarde'
                              ? Icons.wb_cloudy_outlined
                              : Icons.nightlight_round,
                      selected: _time == label,
                      tintColor: _tintForRoutine(label),
                      onTap: () => setState(() => _time = label),
                    ),
                ],
              ),

              const SizedBox(height: 20),

              Text('Frecuencia sugerida', style: AppTextStyles.title),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final label in const [
                    'Diario',
                    '3 veces por semana',
                    'Semanal'
                  ])
                    SelectableChip(
                      label: label,
                      icon: Icons.repeat,
                      selected: _cadence == label,
                      tintColor: _tintForRoutine(label),
                      onTap: () => setState(() => _cadence = label),
                    ),
                ],
              ),

              const SizedBox(height: 32),

              // Next button
              ElevatedButton(
                onPressed: _next,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: Text('Finalizar',
                    style: AppTextStyles.button.copyWith(color: Colors.white)),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
