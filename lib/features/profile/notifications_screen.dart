import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/services/onboarding_service.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/firestore_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _enabled = onboardingService.notifications;
  String _time = onboardingService.checkInTime; // Mañana | Tarde | Noche
  String _cadence =
      onboardingService.cadence; // Diario | 3 veces por semana | Semanal
  final _fire = FirestoreService();
  String _preview = '';
  String _titlePreview = '';
  String _copyPreview = '';
  bool _isToday = false;
  bool _dndEnabled = onboardingService.dndEnabled;
  String _dndStart = onboardingService.dndStart;
  String _dndEnd = onboardingService.dndEnd;

  Future<void> _persistAndSchedule() async {
    onboardingService
      ..notifications = _enabled
      ..checkInTime = _time
      ..cadence = _cadence
      ..dndEnabled = _dndEnabled
      ..dndStart = _dndStart
      ..dndEnd = _dndEnd;

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await _fire.updateOnboardingData(user.uid, {
        'notifications': _enabled,
        'checkInTime': _time,
        'cadence': _cadence,
        'dndEnabled': _dndEnabled,
        'dndStart': _dndStart,
        'dndEnd': _dndEnd,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    }

    await NotificationService.instance.scheduleFromOnboarding(
      enabled: _enabled,
      checkInTime: _time,
      cadence: _cadence,
    );
    if (!mounted) return;
    setState(() {
      _preview = NotificationService.instance.nextDescription(
        enabled: _enabled,
        checkInTime: _time,
        cadence: _cadence,
      );
      final copy = NotificationService.instance.previewCopy();
      _titlePreview = copy.$1; // title
      _copyPreview = copy.$2; // body
      final next = NotificationService.instance.nextDateTime(
        enabled: _enabled,
        checkInTime: _time,
        cadence: _cadence,
      );
      final now = DateTime.now();
      _isToday = next.year == now.year &&
          next.month == now.month &&
          next.day == now.day;
    });
  }

  @override
  void initState() {
    super.initState();
    _preview = NotificationService.instance.nextDescription(
      enabled: _enabled,
      checkInTime: _time,
      cadence: _cadence,
    );
    final copy = NotificationService.instance.previewCopy();
    _titlePreview = copy.$1;
    _copyPreview = copy.$2;
    final next = NotificationService.instance.nextDateTime(
      enabled: _enabled,
      checkInTime: _time,
      cadence: _cadence,
    );
    final now = DateTime.now();
    _isToday =
        next.year == now.year && next.month == now.month && next.day == now.day;
  }

  Future<void> _pickTime({required bool isStart}) async {
    final current = isStart ? _dndStart : _dndEnd;
    final parts = current.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 0,
      minute: parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0,
    );
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked != null) {
      final hh = picked.hour.toString().padLeft(2, '0');
      final mm = picked.minute.toString().padLeft(2, '0');
      setState(() {
        if (isStart) {
          _dndStart = '$hh:$mm';
        } else {
          _dndEnd = '$hh:$mm';
        }
      });
      await _persistAndSchedule();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Notificaciones', style: AppTextStyles.title),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),
            SwitchListTile(
              value: _enabled,
              onChanged: (v) async {
                setState(() => _enabled = v);
                await _persistAndSchedule();
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      v
                          ? 'Recordatorios activados'
                          : 'Recordatorios desactivados',
                    ),
                  ),
                );
              },
              title: Text('Recordatorios', style: AppTextStyles.title),
              subtitle: Text('Te enviaremos check-ins en los horarios elegidos',
                  style: AppTextStyles.caption),
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 8),
            Text('Hora preferida', style: AppTextStyles.overline),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final label in const ['Mañana', 'Tarde', 'Noche'])
                  ChoiceChip(
                    label: Text(label),
                    selected: _time == label,
                    onSelected: (s) async {
                      if (!s) return;
                      setState(() => _time = label);
                      await _persistAndSchedule();
                    },
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Frecuencia', style: AppTextStyles.overline),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final label in const [
                  'Diario',
                  '3 veces por semana',
                  'Semanal'
                ])
                  ChoiceChip(
                    label: Text(label),
                    selected: _cadence == label,
                    onSelected: (s) async {
                      if (!s) return;
                      setState(() => _cadence = label);
                      await _persistAndSchedule();
                    },
                  ),
              ],
            ),
            const Spacer(),
            const SizedBox(height: 16),
            Text('No molestar', style: AppTextStyles.overline),
            const SizedBox(height: 6),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border.all(color: AppColors.borderLight),
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SwitchListTile(
                    value: _dndEnabled,
                    onChanged: (v) async {
                      setState(() => _dndEnabled = v);
                      await _persistAndSchedule();
                    },
                    title: const Text('Evitar notificaciones en la noche'),
                    subtitle: const Text(
                        'Entregaremos el recordatorio al finalizar el rango'),
                    contentPadding: EdgeInsets.zero,
                  ),
                  if (_dndEnabled)
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _pickTime(isStart: true),
                            child: Text('Inicio: $_dndStart'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _pickTime(isStart: false),
                            child: Text('Fin: $_dndEnd'),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.alarm,
                    size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 8),
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Próximo recordatorio: $_preview',
                          style: AppTextStyles.caption,
                        ),
                      ),
                      if (_isToday) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.secondary.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: AppColors.secondary.withOpacity(0.3)),
                          ),
                          child: Text(
                            'Hoy',
                            style: AppTextStyles.caption.copyWith(
                                color: AppColors.secondary,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                      ]
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.title,
                    size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Título estimado: $_titlePreview',
                    style: AppTextStyles.caption,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.short_text,
                    size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Mensaje estimado: $_copyPreview',
                    style: AppTextStyles.caption,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
                'Consejo: puedes ajustar esto en cualquier momento. No enviaremos notificaciones si las desactivas.',
                style: AppTextStyles.caption),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () async {
                final ok =
                    await NotificationService.instance.showTestNotification();
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(ok
                        ? 'Notificación de prueba enviada'
                        : 'Permiso denegado o no disponible'),
                  ),
                );
              },
              child: Text('Enviar prueba',
                  style: AppTextStyles.button.copyWith(color: Colors.white)),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
