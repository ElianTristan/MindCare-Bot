import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:firebase_auth/firebase_auth.dart';
import '../medication_model.dart' as med;
import '../../../core/services/firestore_service.dart';

class MedicationNotificationService {
  MedicationNotificationService._();
  static final MedicationNotificationService instance = MedicationNotificationService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  final FirestoreService _firestoreService = FirestoreService();

  // IDs para notificaciones de medicamentos (rango 5000-9999)
  static const int _baseNotificationId = 5000;
  static const int _maxMedicationNotifications = 100; // Máximo 100 medicamentos activos

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    if (kIsWeb) {
      _initialized = true;
      return;
    }

    // El plugin principal ya está inicializado en NotificationService
    _initialized = true;
  }

  NotificationDetails _getMedicationNotificationDetails() {
    const android = AndroidNotificationDetails(
      'mindcare_medications',
      'Recordatorios de Medicamentos',
      channelDescription: 'Recordatorios para tomar medicamentos programados',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      icon: '@mipmap/ic_launcher',
      largeIcon: DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
    );
    
    const ios = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      sound: 'default',
      interruptionLevel: InterruptionLevel.active,
    );
    
    return const NotificationDetails(android: android, iOS: ios, macOS: ios);
  }

  NotificationDetails _getReminderNotificationDetails() {
    const android = AndroidNotificationDetails(
      'mindcare_medication_reminders',
      'Recordatorios Urgentes',
      channelDescription: 'Recordatorios urgentes para medicamentos no tomados',
      importance: Importance.max,
      priority: Priority.max,
      playSound: true,
      enableVibration: true,
      enableLights: true,
      color: Color(0xFFFF5722), // Red-orange for urgency
    );
    
    const ios = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      sound: 'default',
      interruptionLevel: InterruptionLevel.timeSensitive,
    );
    
    return const NotificationDetails(android: android, iOS: ios, macOS: ios);
  }

  /// Programa todas las notificaciones para los medicamentos activos del usuario
  Future<void> scheduleAllMedicationNotifications() async {
    if (!_initialized) await initialize();
    
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      // Obtener medicamentos activos
      final medications = await _firestoreService.getMedications(user.uid, activeOnly: true);
      
      // Cancelar notificaciones existentes de medicamentos
      await cancelAllMedicationNotifications();
      
      // Programar notificaciones para cada medicamento
      for (int i = 0; i < medications.length && i < _maxMedicationNotifications; i++) {
        final medication = medications[i];
        await _scheduleMedicationNotifications(medication, i);
      }
      
      debugPrint('✅ Programadas notificaciones para ${medications.length} medicamentos');
    } catch (e) {
      debugPrint('❌ Error programando notificaciones de medicamentos: $e');
    }
  }

  /// Programa notificaciones para un medicamento específico
  Future<void> _scheduleMedicationNotifications(med.Medication medication, int medicationIndex) async {
    if (!medication.isActive || medication.times.isEmpty) return;

    for (int timeIndex = 0; timeIndex < medication.times.length; timeIndex++) {
      final medicationTime = medication.times[timeIndex];
      
      if (medicationTime.specificTime == null) continue;

      final notificationId = _getNotificationId(medicationIndex, timeIndex);
      
      // Calcular próximas fechas según la frecuencia
      final nextDates = _calculateNextDates(medication, medicationTime);
      
      for (int dateIndex = 0; dateIndex < nextDates.length && dateIndex < 7; dateIndex++) {
        final scheduledDateTime = nextDates[dateIndex];
        final reminderNotificationId = notificationId + 1000 + dateIndex; // Offset para recordatorios
        
        // Verificar si ya se tomó esta dosis
        final existingTake = await _firestoreService.getMedicationTakeBySchedule(
          FirebaseAuth.instance.currentUser!.uid,
          medication.id!,
          scheduledDateTime,
        );
        
        if (existingTake?.isTaken == true) {
          continue; // No programar si ya se tomó
        }

        // Programar notificación principal
        await _scheduleNotification(
          notificationId + dateIndex,
          medication,
          medicationTime,
          scheduledDateTime,
          isReminder: false,
        );

        // Programar recordatorio (15 minutos después si no se marca como tomado)
        final reminderTime = scheduledDateTime.add(const Duration(minutes: 15));
        await _scheduleNotification(
          reminderNotificationId,
          medication,
          medicationTime,
          reminderTime,
          isReminder: true,
        );
      }
    }
  }

  /// Programa una notificación individual
  Future<void> _scheduleNotification(
    int id,
    med.Medication medication,
    med.MedicationTime medicationTime,
    tz.TZDateTime scheduledTime,
    {required bool isReminder}
  ) async {
    try {
      final now = tz.TZDateTime.now(tz.local);
      if (scheduledTime.isBefore(now)) return;

      final title = isReminder 
          ? '🔔 Recordatorio: ${medication.name}'
          : '💊 Hora de tu medicamento';
      
      final body = _buildNotificationBody(medication, medicationTime, isReminder);
      final payload = _buildNotificationPayload(medication, medicationTime, isReminder);
      
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        scheduledTime,
        isReminder ? _getReminderNotificationDetails() : _getMedicationNotificationDetails(),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        payload: payload,
      );
      
      debugPrint('📅 Programada notificación: $title para ${scheduledTime.toString()}');
    } catch (e) {
      debugPrint('❌ Error programando notificación individual: $e');
    }
  }

  String _buildNotificationBody(med.Medication medication, med.MedicationTime medicationTime, bool isReminder) {
    final timeIcon = medicationTime.timeOfDay.icon;
    
    String body;
    if (isReminder) {
      body = '¿Ya tomaste tu ${medication.name}? Dosis: ${medication.dosage}';
    } else {
      body = '$timeIcon Es hora de tomar ${medication.name}\nDosis: ${medication.dosage}';
    }

    if (medication.instructions != null) {
      body += '\n💡 ${medication.instructions}';
    }

    if (medicationTime.notes != null) {
      body += '\n📝 ${medicationTime.notes}';
    }

    return body;
  }

  String _buildNotificationPayload(med.Medication medication, med.MedicationTime medicationTime, bool isReminder) {
    return 'medication:${medication.id}:${medicationTime.timeOfDay.name}:$isReminder';
  }

  /// Calcula las próximas fechas de toma según la frecuencia del medicamento
  List<tz.TZDateTime> _calculateNextDates(med.Medication medication, med.MedicationTime medicationTime) {
    final List<tz.TZDateTime> dates = [];
    final now = tz.TZDateTime.now(tz.local);
    final specificTime = medicationTime.specificTime!;
    
    // Comenzar desde hoy
    var currentDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      specificTime.hour,
      specificTime.minute,
    );

    // Si la hora de hoy ya pasó, comenzar desde mañana
    if (currentDate.isBefore(now)) {
      currentDate = currentDate.add(const Duration(days: 1));
    }

    switch (medication.frequency) {
      case med.MedicationFrequency.daily:
        // Diario: próximos 7 días
        for (int i = 0; i < 7; i++) {
          if (medication.shouldTakeToday(currentDate.add(Duration(days: i)))) {
            dates.add(currentDate.add(Duration(days: i)));
          }
        }
        break;

      case med.MedicationFrequency.everyOtherDay:
        // Cada dos días: calcular próximas 4 tomas (8 días)
        var checkDate = currentDate;
        int tomasEncontradas = 0;
        for (int i = 0; i < 14 && tomasEncontradas < 4; i++) {
          if (medication.shouldTakeToday(checkDate)) {
            dates.add(checkDate);
            tomasEncontradas++;
          }
          checkDate = checkDate.add(const Duration(days: 1));
        }
        break;

      case med.MedicationFrequency.weekly:
        // Semanal: próximas 3 semanas
        var checkDate = currentDate;
        int semanasEncontradas = 0;
        for (int i = 0; i < 21 && semanasEncontradas < 3; i++) {
          if (medication.shouldTakeToday(checkDate)) {
            dates.add(checkDate);
            semanasEncontradas++;
            checkDate = checkDate.add(const Duration(days: 7)); // Saltar a la próxima semana
          } else {
            checkDate = checkDate.add(const Duration(days: 1));
          }
        }
        break;

      case med.MedicationFrequency.asNeeded:
        // Según necesidad: no programar notificaciones automáticas
        break;
    }

    return dates;
  }

  /// Cancela todas las notificaciones de medicamentos
  Future<void> cancelAllMedicationNotifications() async {
    if (!_initialized) await initialize();
    
    try {
      // Cancelar notificaciones en el rango de medicamentos (5000-9999)
      for (int i = _baseNotificationId; i < _baseNotificationId + 5000; i++) {
        await _plugin.cancel(i);
      }
      debugPrint('🗑️ Canceladas todas las notificaciones de medicamentos');
    } catch (e) {
      debugPrint('❌ Error cancelando notificaciones: $e');
    }
  }

  /// Cancela notificaciones de un medicamento específico
  Future<void> cancelMedicationNotifications(String medicationId) async {
    if (!_initialized) await initialize();
    
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final medications = await _firestoreService.getMedications(user.uid, activeOnly: true);
      final medicationIndex = medications.indexWhere((m) => m.id == medicationId);
      
      if (medicationIndex == -1) return;

      // Cancelar todas las notificaciones para este medicamento
      for (int timeIndex = 0; timeIndex < 10; timeIndex++) { // Máximo 10 horarios por medicamento
        for (int dateIndex = 0; dateIndex < 7; dateIndex++) { // 7 días
          final notificationId = _getNotificationId(medicationIndex, timeIndex) + dateIndex;
          await _plugin.cancel(notificationId);
          await _plugin.cancel(notificationId + 1000); // Recordatorio
        }
      }
      
      debugPrint('🗑️ Canceladas notificaciones para medicamento: $medicationId');
    } catch (e) {
      debugPrint('❌ Error cancelando notificaciones del medicamento: $e');
    }
  }

  /// Actualiza notificaciones cuando se marca un medicamento como tomado
  Future<void> updateNotificationAfterTaken(String medicationId, DateTime scheduledTime) async {
    try {
      // Encontrar y cancelar la notificación específica
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final medications = await _firestoreService.getMedications(user.uid, activeOnly: true);
      final medication = medications.firstWhere((m) => m.id == medicationId, orElse: () => throw Exception('Medicamento no encontrado'));
      final medicationIndex = medications.indexOf(medication);
      
      // Cancelar notificaciones para esta hora específica
      for (int timeIndex = 0; timeIndex < medication.times.length; timeIndex++) {
        final medicationTime = medication.times[timeIndex];
        
        if (medicationTime.specificTime != null) {
          final scheduledDateTime = tz.TZDateTime(
            tz.local,
            scheduledTime.year,
            scheduledTime.month,
            scheduledTime.day,
            medicationTime.specificTime!.hour,
            medicationTime.specificTime!.minute,
          );
          
          // Si coincide con la hora programada (±1 hora)
          if ((scheduledTime.difference(scheduledDateTime).abs().inMinutes) <= 60) {
            final baseId = _getNotificationId(medicationIndex, timeIndex);
            // Cancelar notificación principal y recordatorio
            for (int dateIndex = 0; dateIndex < 7; dateIndex++) {
              await _plugin.cancel(baseId + dateIndex);
              await _plugin.cancel(baseId + 1000 + dateIndex);
            }
          }
        }
      }
    } catch (e) {
      debugPrint('❌ Error actualizando notificaciones después de tomar: $e');
    }
  }

  /// Programa notificación de prueba
  Future<bool> showTestMedicationNotification() async {
    if (!_initialized) await initialize();
    
    try {
      await _plugin.show(
        9998,
        '💊 Pastillero Digital',
        '✨ ¡Las notificaciones están funcionando!\n🔔 Recibirás recordatorios automáticos para tus medicamentos.',
        _getMedicationNotificationDetails(),
        payload: 'test',
      );
      return true;
    } catch (e) {
      debugPrint('❌ Error mostrando notificación de prueba: $e');
      return false;
    }
  }

  /// Programa notificación inmediata para testing
  Future<void> scheduleTestNotification({required String medicationName, required String dosage}) async {
    if (!_initialized) await initialize();
    
    final now = tz.TZDateTime.now(tz.local);
    final testTime = now.add(const Duration(seconds: 5));
    
    await _plugin.zonedSchedule(
      9997,
      '💊 Prueba: $medicationName',
      '⏰ Dosis de prueba: $dosage\n✨ Esta es una notificación de prueba',
      testTime,
      _getMedicationNotificationDetails(),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      payload: 'test',
    );
  }

  /// Obtiene información de las próximas notificaciones programadas
  Future<List<PendingNotificationRequest>> getPendingMedicationNotifications() async {
    if (!_initialized) await initialize();
    
    try {
      final allPending = await _plugin.pendingNotificationRequests();
      return allPending.where((notification) => 
        notification.id >= _baseNotificationId && 
        notification.id < _baseNotificationId + 5000
      ).toList();
    } catch (e) {
      debugPrint('❌ Error obteniendo notificaciones pendientes: $e');
      return [];
    }
  }

  /// Calcula el ID único para una notificación de medicamento
  int _getNotificationId(int medicationIndex, int timeIndex) {
    return _baseNotificationId + (medicationIndex * 10) + timeIndex;
  }

  /// Maneja el payload de notificaciones de medicamentos
  void handleMedicationNotificationPayload(String payload) {
    try {
      if (!payload.startsWith('medication:')) return;
      
      final parts = payload.split(':');
      if (parts.length < 4) return;
      
      final medicationId = parts[1];
      final timeOfDay = parts[2];
      final isReminder = parts[3] == 'true';
      
      // Aquí podrías navegar a la pantalla del pastillero
      // o mostrar un diálogo para marcar como tomado
      debugPrint('🔔 Notificación de medicamento recibida: $medicationId, $timeOfDay, reminder: $isReminder');
      
    } catch (e) {
      debugPrint('❌ Error manejando payload de notificación: $e');
    }
  }
}