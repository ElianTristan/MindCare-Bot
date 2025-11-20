import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzdata;
import 'onboarding_service.dart';
import '../../navigation/app_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firestore_service.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    if (kIsWeb) {
      // Local notifications are not supported on Flutter web (ignore gracefully)
      _initialized = true;
      return;
    }

    // Timezone init
    tzdata.initializeTimeZones();
    final String localName = tz.local.name; // forces init of local location
    debugPrint('TZ local: $localName');

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: darwinInit,
      macOS: darwinInit,
    );

    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        final payload = response.payload;
        if (payload != null && payload.isNotEmpty) {
          _handleNotificationPayload(payload);
        }
      },
      // Background handler could be added if needed
    );
    if (launchDetails?.didNotificationLaunchApp == true) {
      final payload = launchDetails!.notificationResponse?.payload;
      if (payload != null && payload.isNotEmpty) {
        // Delay to ensure navigator is ready
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _handleNotificationPayload(payload);
        });
      }
    }
    _initialized = true;
  }

  void _handleNotificationPayload(String payload) {
    String route = payload;
    if (payload.startsWith('route:')) {
      route = payload.substring('route:'.length);
    }
    if (route.isEmpty) return;
    AppRouter.navigatorKey.currentState?.pushNamed(route);
  }

  Future<bool> requestPermissionIfNeeded() async {
    if (kIsWeb) return false;
    if (Platform.isIOS || Platform.isMacOS) {
      final result = await _plugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);
      return result ?? false;
    }
    // Android 13+ runtime permission could be handled via permission_handler; for now assume granted
    return true;
  }

  NotificationDetails _details() {
    const android = AndroidNotificationDetails(
      'mindcare_daily',
      'Recordatorios MindCare',
      channelDescription: 'Recordatorios de check-in y hábitos',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    );
    const ios = DarwinNotificationDetails();
    return const NotificationDetails(android: android, iOS: ios, macOS: ios);
  }

  (int hour, int minute) _parseHm(String hhmm) {
    final parts = hhmm.split(':');
    int h = 0, m = 0;
    if (parts.isNotEmpty) h = int.tryParse(parts[0]) ?? 0;
    if (parts.length > 1) m = int.tryParse(parts[1]) ?? 0;
    return (h.clamp(0, 23), m.clamp(0, 59));
  }

  tz.TZDateTime _nextInstanceOf(int hour, int minute, {int weekday = -1}) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (weekday > 0) {
      // set to next desired weekday at the given time
      while (scheduled.weekday != weekday || !scheduled.isAfter(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
        scheduled = tz.TZDateTime(tz.local, scheduled.year, scheduled.month,
            scheduled.day, hour, minute);
      }
      return scheduled;
    }
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  (int hour, int minute) _timeForLabel(String checkInTime) {
    switch (checkInTime.toLowerCase()) {
      case 'tarde':
        return (15, 0);
      case 'noche':
        return (21, 0);
      case 'mañana':
      case 'manana':
      default:
        return (9, 0);
    }
  }

  Future<void> cancelAll() async {
    if (!_initialized) await initialize();
    await _plugin.cancelAll();
  }

  bool _isWithinDnd(tz.TZDateTime dt) {
    if (!onboardingService.dndEnabled) return false;
    final (sh, sm) = _parseHm(onboardingService.dndStart);
    final (eh, em) = _parseHm(onboardingService.dndEnd);
    final startM = sh * 60 + sm;
    final endM = eh * 60 + em;
    final m = dt.hour * 60 + dt.minute;
    final crossingMidnight = startM > endM;
    if (!crossingMidnight) {
      return m >= startM && m < endM;
    } else {
      // within if late night after start OR early morning before end
      return m >= startM || m < endM;
    }
  }

  tz.TZDateTime _applyDnd(tz.TZDateTime candidate) {
    if (!onboardingService.dndEnabled) return candidate;
    if (!_isWithinDnd(candidate)) return candidate;
    final (sh, sm) = _parseHm(onboardingService.dndStart);
    final (eh, em) = _parseHm(onboardingService.dndEnd);
    final startM = sh * 60 + sm;
    final endM = eh * 60 + em;
    final m = candidate.hour * 60 + candidate.minute;
    final crossingMidnight = startM > endM;
    if (!crossingMidnight) {
      // move to end today
      return tz.TZDateTime(
          tz.local, candidate.year, candidate.month, candidate.day, eh, em);
    } else {
      // if after start, move to end next day; otherwise move to end today
      if (m >= startM) {
        final nextDay = candidate.add(const Duration(days: 1));
        return tz.TZDateTime(
            tz.local, nextDay.year, nextDay.month, nextDay.day, eh, em);
      } else {
        return tz.TZDateTime(
            tz.local, candidate.year, candidate.month, candidate.day, eh, em);
      }
    }
  }

  Future<void> scheduleFromOnboarding({
    required bool enabled,
    required String checkInTime,
    required String cadence,
  }) async {
    if (!_initialized) await initialize();
    await cancelAll();
    if (!enabled) return;

    final ok = await requestPermissionIfNeeded();
    if (!ok) return;

    final (h, m) = _timeForLabel(checkInTime);
    final details = _details();
    final (baseTitle, baseBody) =
        _personalizedCopy(checkInTime: checkInTime, cadence: cadence);
    // Check if assessments are overdue (>=14 days since last PHQ-9/GAD-7)
    final overlay = await _assessmentOverlayIfOverdue();
    String overlayBody(String body) {
      if (overlay == null) return body;
      return '$overlay $body';
    }

    var next =
        nextDateTime(enabled: true, checkInTime: checkInTime, cadence: cadence);
    // Apply DND window to the immediate next occurrence (affects one-off and first repeat)
    next = _applyDnd(next);
    final now = tz.TZDateTime.now(tz.local);
    final isToday =
        next.year == now.year && next.month == now.month && next.day == now.day;

    if (cadence.toLowerCase().startsWith('diario')) {
      // If next is today, send a one-off with [Hoy] and start repeating from tomorrow
      if (isToday) {
        final todayTitle = _withHoyPrefix(baseTitle, next);
        await _plugin.zonedSchedule(
          101, // one-off today
          todayTitle,
          overlayBody(baseBody),
          next,
          details,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          payload: '/app',
        );
        // Repeating daily starting tomorrow at DND-safe time
        var tomorrow = next.add(const Duration(days: 1));
        tomorrow = _applyDnd(tomorrow);
        await _plugin.zonedSchedule(
          100, // repeating daily starting tomorrow
          baseTitle,
          baseBody,
          tomorrow,
          details,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.time,
          payload: '/app',
        );
      } else {
        // If overdue, create a one-off for the next time with overlay, then start repeating the day after
        var when = _nextInstanceOf(h, m);
        when = _applyDnd(when);
        if (overlay != null) {
          await _plugin.zonedSchedule(
            102, // one-off next with overlay
            baseTitle,
            overlayBody(baseBody),
            when,
            details,
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
            payload: '/app',
          );
          var startRepeat = _applyDnd(when.add(const Duration(days: 1)));
          await _plugin.zonedSchedule(
            100,
            baseTitle,
            baseBody,
            startRepeat,
            details,
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
            matchDateTimeComponents: DateTimeComponents.time,
            payload: '/app',
          );
        } else {
          await _plugin.zonedSchedule(
            100,
            baseTitle,
            baseBody,
            when,
            details,
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
            matchDateTimeComponents: DateTimeComponents.time,
            payload: '/app',
          );
        }
      }
      return;
    }

    if (cadence.toLowerCase().startsWith('3 veces')) {
      // Lunes(1), Miércoles(3), Viernes(5)
      final weekdays = <int>[
        DateTime.monday,
        DateTime.wednesday,
        DateTime.friday
      ];
      // If next is today among these weekdays, schedule a one-off [Hoy]
      final nextWd = next.weekday;
      if ((isToday || overlay != null) && weekdays.contains(nextWd)) {
        final todayTitle =
            isToday ? _withHoyPrefix(baseTitle, next) : baseTitle;
        await _plugin.zonedSchedule(
          211, // one-off today for 3x week
          todayTitle,
          overlayBody(baseBody),
          next,
          details,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          payload: '/app',
        );
      }
      var id = 200;
      for (final wd in weekdays) {
        var when = _nextInstanceOf(h, m, weekday: wd);
        when = _applyDnd(when);
        // If today is this weekday and we already created a one-off, start repeating next week
        if ((isToday || (overlay != null && wd == nextWd)) && wd == nextWd) {
          when = _applyDnd(when.add(const Duration(days: 7)));
        }
        await _plugin.zonedSchedule(
          id++,
          baseTitle,
          baseBody,
          when,
          details,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
          payload: '/app',
        );
      }
      return;
    }

    // Semanal -> Lunes a la hora indicada
    var when = _nextInstanceOf(h, m, weekday: DateTime.monday);
    when = _applyDnd(when);
    if ((isToday || overlay != null) && next.weekday == DateTime.monday) {
      final todayTitle = isToday ? _withHoyPrefix(baseTitle, next) : baseTitle;
      await _plugin.zonedSchedule(
        311, // one-off today for weekly
        todayTitle,
        overlayBody(baseBody),
        next,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: '/app',
      );
      when = _applyDnd(when.add(const Duration(days: 7)));
    }
    await _plugin.zonedSchedule(
      300,
      baseTitle,
      baseBody,
      when,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      payload: '/app',
    );
  }

  Future<String?> _assessmentOverlayIfOverdue() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return null;
      final fire = FirestoreService();
      final lastPhq = await fire.lastPhq9Date(uid);
      final lastGad = await fire.lastGad7Date(uid);
      DateTime? latest;
      String which = '';
      if (lastPhq != null && lastGad != null) {
        if (lastPhq.isAfter(lastGad)) {
          latest = lastPhq;
          which = 'PHQ-9';
        } else {
          latest = lastGad;
          which = 'GAD-7';
        }
      } else if (lastPhq != null) {
        latest = lastPhq;
        which = 'PHQ-9';
      } else if (lastGad != null) {
        latest = lastGad;
        which = 'GAD-7';
      }
      if (latest == null) {
        return 'Si te sirve, puedes completar una evaluación breve (PHQ-9 o GAD-7).';
      }
      final days = DateTime.now().difference(latest).inDays;
      if (days >= 14) {
        return 'Nota: han pasado $days días desde tu último $which. Cuando puedas, completa una evaluación.';
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> rescheduleFromCurrentPrefs() async {
    await scheduleFromOnboarding(
      enabled: onboardingService.notifications,
      checkInTime: onboardingService.checkInTime,
      cadence: onboardingService.cadence,
    );
  }

  // Personalized copy based on onboarding selections
  (String title, String body) _personalizedCopy(
      {String? checkInTime, String? cadence}) {
    final goals = onboardingService.goals.map((e) => e.toLowerCase()).toList();
    final challenges =
        onboardingService.challenges.map((e) => e.toLowerCase()).toList();
    String title = 'Tu check-in de MindCare';
    String body = '¿Cómo te sientes? Toma 1 minuto para registrarlo.';

    // Primero priorizamos retos específicos
    if (challenges
        .any((c) => c.contains('motivacion') || c.contains('motivación'))) {
      title = 'Pequeño impulso';
      body =
          'Dale un inicio pequeño: 2 minutos. Luego registra cómo te sientes.';
    } else if (challenges.any((c) =>
        c.contains('pensamientos') ||
        c.contains('rumiacion') ||
        c.contains('rumiación'))) {
      title = 'Reencuadre rápido';
      body =
          'Escribe 1 pensamiento y reformúlalo con amabilidad. Regístralo al final.';
    } else if (challenges.any((c) => c.contains('dormir'))) {
      title = 'Descanso mejorado';
      body =
          'Rutina breve: apaga pantallas y respira 1 minuto. ¿Cómo te sientes ahora?';
    } else if (challenges.any((c) =>
        c.contains('estres') ||
        c.contains('estrés') ||
        c.contains('labor') ||
        c.contains('escuela'))) {
      title = 'Pausa consciente';
      body = 'Pausa de 60s: 3 respiraciones profundas. Registra tu estado.';
    } else if (challenges.any((c) => c.contains('emociones intensas'))) {
      title = 'Regula tu energía';
      body = 'Prueba 4-6 respiración (4 inhala, 6 exhala). Luego registra.';
    } else {
      // Si no hay retos, usamos metas generales
      if (goals.any((g) => g.contains('dormir'))) {
        title = 'Un respiro antes de seguir';
        body = 'Antes de seguir, respira 1 minuto. ¿Cómo te sientes ahora?';
      } else if (goals.any((g) =>
          g.contains('estres') ||
          g.contains('estrés') ||
          g.contains('ansiedad'))) {
        title = 'Pausa consciente';
        body = 'Pausa breve: 3 respiraciones profundas. Registra tu estado.';
      } else if (goals
          .any((g) => g.contains('habitos') || g.contains('hábitos'))) {
        title = 'Hábito a tu ritmo';
        body = 'Pequeño paso, gran avance. ¿Cómo va tu hábito hoy?';
      } else if (goals.any((g) => g.contains('concentr'))) {
        title = 'Foco suave';
        body = 'Enfócate por 2 minutos. Luego registra cómo te sientes.';
      }
    }
    // Ajuste por franja horaria (mañana/tarde/noche)
    String time = (checkInTime ?? onboardingService.checkInTime);
    final norm = time
        .toLowerCase()
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u');
    if (norm.contains('manana')) {
      // Energizante y breve
      if (title == 'Tu check-in de MindCare') title = 'Arranque suave';
      body = 'Buen inicio. $body';
    } else if (norm.contains('tarde')) {
      // Pausa a mitad del día
      if (title == 'Tu check-in de MindCare') title = 'Pausa de la tarde';
      body = 'Tómate una pausa breve. $body';
    } else if (norm.contains('noche')) {
      // Cierre calmado
      if (title == 'Tu check-in de MindCare') title = 'Cierre del día';
      body = 'Desconecta poco a poco. $body';
    }

    // Ajuste por día de la semana usando el próximo agendamiento real
    final c = cadence ?? onboardingService.cadence;
    final next = nextDateTime(enabled: true, checkInTime: time, cadence: c);
    switch (next.weekday) {
      case DateTime.monday:
        if (title == 'Tu check-in de MindCare' || title == 'Arranque suave') {
          title = 'Reinicio amable';
        }
        body = 'Nueva semana, nuevo ritmo. $body';
        break;
      case DateTime.tuesday:
        if (title == 'Tu check-in de MindCare') title = 'Sigue el ritmo';
        body = 'Continúa con pasos pequeños. $body';
        break;
      case DateTime.wednesday:
        if (title == 'Tu check-in de MindCare') title = 'Mitad de semana';
        body = 'Toma aire, vas bien. $body';
        break;
      case DateTime.thursday:
        if (title == 'Tu check-in de MindCare') title = 'Empuje final';
        body = 'Último esfuerzo suave. $body';
        break;
      case DateTime.friday:
        if (title == 'Tu check-in de MindCare' || title == 'Cierre del día') {
          title = 'Cierre ligero';
        }
        body = 'Celebra lo avanzado. $body';
        break;
      case DateTime.saturday:
        if (title == 'Tu check-in de MindCare') {
          title = 'Fin de semana consciente';
        }
        body = 'Regálate un momento presente. $body';
        break;
      case DateTime.sunday:
        if (title == 'Tu check-in de MindCare') title = 'Balance de la semana';
        body = 'Reconoce 1 cosa que valoras. $body';
        break;
    }
    return (title, body);
  }

  // Prefix helper: add "[Hoy]" when the scheduled time is today (local tz)
  String _withHoyPrefix(String title, tz.TZDateTime when) {
    final now = tz.TZDateTime.now(tz.local);
    final isToday =
        when.year == now.year && when.month == now.month && when.day == now.day;
    if (!isToday) return title;
    // Avoid duplicating the tag if already present
    if (title.startsWith('[Hoy]')) return title;
    return '[Hoy] $title';
  }

  // Public preview for UI (includes [Hoy] if the next reminder is today)
  (String title, String body) previewCopy() {
    final (baseTitle, body) = _personalizedCopy();
    final next = nextDateTime(
      enabled: onboardingService.notifications,
      checkInTime: onboardingService.checkInTime,
      cadence: onboardingService.cadence,
    );
    final title = _withHoyPrefix(baseTitle, next);
    return (title, body);
  }

  // Utilities to preview next schedule
  tz.TZDateTime nextDateTime({
    required bool enabled,
    required String checkInTime,
    required String cadence,
  }) {
    if (!enabled) {
      // return now to indicate nothing scheduled
      return tz.TZDateTime.now(tz.local);
    }
    final (h, m) = _timeForLabel(checkInTime);
    if (cadence.toLowerCase().startsWith('diario')) {
      return _nextInstanceOf(h, m);
    }
    if (cadence.toLowerCase().startsWith('3 veces')) {
      final weekdays = <int>[
        DateTime.monday,
        DateTime.wednesday,
        DateTime.friday
      ];
      tz.TZDateTime? nearest;
      for (final wd in weekdays) {
        final candidate = _nextInstanceOf(h, m, weekday: wd);
        if (nearest == null || candidate.isBefore(nearest)) nearest = candidate;
      }
      return nearest ?? _nextInstanceOf(h, m);
    }
    // semanal
    return _nextInstanceOf(h, m, weekday: DateTime.monday);
  }

  String nextDescription({
    required bool enabled,
    required String checkInTime,
    required String cadence,
  }) {
    if (!enabled) return 'Desactivadas';
    final dt = nextDateTime(
      enabled: enabled,
      checkInTime: checkInTime,
      cadence: cadence,
    );
    final now = tz.TZDateTime.now(tz.local);
    final isToday =
        dt.year == now.year && dt.month == now.month && dt.day == now.day;
    final weekdayNames = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    if (isToday) return 'Hoy $hh:$mm';
    final wd = weekdayNames[(dt.weekday + 6) % 7];
    return '$wd ${dt.day}/${dt.month} $hh:$mm';
  }

  // Show an immediate test notification with current personalized copy
  Future<bool> showTestNotification() async {
    if (!_initialized) await initialize();
    final ok = await requestPermissionIfNeeded();
    if (!ok) return false;
    final (baseTitle, body) = _personalizedCopy();
    final now = tz.TZDateTime.now(tz.local);
    final title = _withHoyPrefix(baseTitle, now);
    await _plugin.show(9999, title, body, _details(),
        payload: '/settings/notifications');
    return true;
  }
}
