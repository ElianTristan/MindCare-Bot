import 'package:flutter/material.dart';

/// Modelo para estadísticas de adherencia de medicamentos
class AdherenceStats {
  final DateTime startDate;
  final DateTime endDate;
  final int totalScheduled;
  final int totalTaken;
  final double percentage;
  final Map<String, MedicationAdherenceDetail> medicationDetails;
  final List<DailyAdherence> dailyAdherence;
  final Map<String, int> timeOfDayStats; // 'morning', 'afternoon', 'evening' -> count taken

  AdherenceStats({
    required this.startDate,
    required this.endDate,
    required this.totalScheduled,
    required this.totalTaken,
    required this.percentage,
    required this.medicationDetails,
    required this.dailyAdherence,
    required this.timeOfDayStats,
  });

  /// Calcula estadísticas de adherencia
  factory AdherenceStats.calculate({
    required DateTime startDate,
    required DateTime endDate,
    required List<MedicationTakeRecord> takes,
    required Map<String, String> medicationNames,
  }) {
    final medicationDetails = <String, MedicationAdherenceDetail>{};
    final dailyAdherence = <DateTime, DailyAdherence>{};
    final timeOfDayStats = <String, int>{
      'morning': 0,
      'afternoon': 0,
      'evening': 0,
    };

    int totalScheduled = 0;
    int totalTaken = 0;

    // Procesar cada registro de toma
    for (final take in takes) {
      final date = DateTime(
        take.scheduledTime.year,
        take.scheduledTime.month,
        take.scheduledTime.day,
      );

      totalScheduled++;
      if (take.isTaken) {
        totalTaken++;
        
        // Actualizar estadísticas por hora del día
        final hour = take.scheduledTime.hour;
        if (hour >= 6 && hour < 12) {
          timeOfDayStats['morning'] = timeOfDayStats['morning']! + 1;
        } else if (hour >= 12 && hour < 18) {
          timeOfDayStats['afternoon'] = timeOfDayStats['afternoon']! + 1;
        } else {
          timeOfDayStats['evening'] = timeOfDayStats['evening']! + 1;
        }
      }

      // Actualizar estadísticas por medicamento
      if (!medicationDetails.containsKey(take.medicationId)) {
        medicationDetails[take.medicationId] = MedicationAdherenceDetail(
          medicationId: take.medicationId,
          medicationName: medicationNames[take.medicationId] ?? 'Medicamento',
          scheduled: 0,
          taken: 0,
        );
      }
      
      medicationDetails[take.medicationId] = medicationDetails[take.medicationId]!.copyWith(
        scheduled: medicationDetails[take.medicationId]!.scheduled + 1,
        taken: medicationDetails[take.medicationId]!.taken + (take.isTaken ? 1 : 0),
      );

      // Actualizar estadísticas diarias
      if (!dailyAdherence.containsKey(date)) {
        dailyAdherence[date] = DailyAdherence(
          date: date,
          scheduled: 0,
          taken: 0,
        );
      }
      
      dailyAdherence[date] = dailyAdherence[date]!.copyWith(
        scheduled: dailyAdherence[date]!.scheduled + 1,
        taken: dailyAdherence[date]!.taken + (take.isTaken ? 1 : 0),
      );
    }

    final percentage = totalScheduled > 0 ? (totalTaken / totalScheduled) * 100 : 0.0;
    
    // Ordenar adherencia diaria por fecha
    final sortedDailyAdherence = dailyAdherence.values.toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    return AdherenceStats(
      startDate: startDate,
      endDate: endDate,
      totalScheduled: totalScheduled,
      totalTaken: totalTaken,
      percentage: percentage,
      medicationDetails: medicationDetails,
      dailyAdherence: sortedDailyAdherence,
      timeOfDayStats: timeOfDayStats,
    );
  }

  /// Obtiene el color según el porcentaje de adherencia
  Color get adherenceColor {
    if (percentage >= 90) return Colors.green;
    if (percentage >= 80) return Colors.lightGreen;
    if (percentage >= 70) return Colors.orange;
    if (percentage >= 60) return Colors.deepOrange;
    return Colors.red;
  }

  /// Obtiene un mensaje descriptivo del nivel de adherencia
  String get adherenceMessage {
    if (percentage >= 95) return '¡Excelente adherencia!';
    if (percentage >= 85) return 'Muy buena adherencia';
    if (percentage >= 75) return 'Buena adherencia';
    if (percentage >= 65) return 'Adherencia regular';
    if (percentage >= 50) return 'Adherencia baja';
    return 'Adherencia muy baja';
  }

  /// Obtiene el mejor período del día para tomar medicamentos
  String get bestTimeOfDay {
    final maxCount = [
      timeOfDayStats['morning']!,
      timeOfDayStats['afternoon']!,
      timeOfDayStats['evening']!,
    ].reduce((a, b) => a > b ? a : b);

    if (timeOfDayStats['morning'] == maxCount) return '🌅 Mañana';
    if (timeOfDayStats['afternoon'] == maxCount) return '☀️ Tarde';
    return '🌙 Noche';
  }
}

/// Detalle de adherencia por medicamento específico
class MedicationAdherenceDetail {
  final String medicationId;
  final String medicationName;
  final int scheduled;
  final int taken;

  MedicationAdherenceDetail({
    required this.medicationId,
    required this.medicationName,
    required this.scheduled,
    required this.taken,
  });

  double get percentage => scheduled > 0 ? (taken / scheduled) * 100 : 0.0;
  
  Color get color {
    if (percentage >= 90) return Colors.green;
    if (percentage >= 80) return Colors.lightGreen;
    if (percentage >= 70) return Colors.orange;
    return Colors.red;
  }

  MedicationAdherenceDetail copyWith({
    String? medicationId,
    String? medicationName,
    int? scheduled,
    int? taken,
  }) {
    return MedicationAdherenceDetail(
      medicationId: medicationId ?? this.medicationId,
      medicationName: medicationName ?? this.medicationName,
      scheduled: scheduled ?? this.scheduled,
      taken: taken ?? this.taken,
    );
  }
}

/// Adherencia diaria
class DailyAdherence {
  final DateTime date;
  final int scheduled;
  final int taken;

  DailyAdherence({
    required this.date,
    required this.scheduled,
    required this.taken,
  });

  double get percentage => scheduled > 0 ? (taken / scheduled) * 100 : 0.0;
  
  Color get color {
    if (percentage >= 90) return Colors.green;
    if (percentage >= 80) return Colors.lightGreen;
    if (percentage >= 70) return Colors.orange;
    return Colors.red;
  }

  DailyAdherence copyWith({
    DateTime? date,
    int? scheduled,
    int? taken,
  }) {
    return DailyAdherence(
      date: date ?? this.date,
      scheduled: scheduled ?? this.scheduled,
      taken: taken ?? this.taken,
    );
  }
}

/// Registro de toma para cálculos de adherencia
class MedicationTakeRecord {
  final String medicationId;
  final DateTime scheduledTime;
  final bool isTaken;
  final DateTime? takenTime;

  MedicationTakeRecord({
    required this.medicationId,
    required this.scheduledTime,
    required this.isTaken,
    this.takenTime,
  });

  /// Tiempo de retraso en toma (positivo = tarde, negativo = temprano)
  Duration? get delay {
    if (!isTaken || takenTime == null) return null;
    return takenTime!.difference(scheduledTime);
  }

  /// Clasifica la toma según el tiempo
  String get timeliness {
    if (!isTaken) return 'No tomado';
    if (takenTime == null) return 'Tomado';
    
    final delayMinutes = delay!.inMinutes;
    if (delayMinutes.abs() <= 30) return 'A tiempo';
    if (delayMinutes > 0) return 'Tarde';
    return 'Temprano';
  }
}

/// Períodos de análisis disponibles
enum AnalysisPeriod {
  week,
  month,
  threeMonths,
  year,
}

extension AnalysisPeriodExtension on AnalysisPeriod {
  String get label {
    switch (this) {
      case AnalysisPeriod.week:
        return 'Última semana';
      case AnalysisPeriod.month:
        return 'Último mes';
      case AnalysisPeriod.threeMonths:
        return 'Últimos 3 meses';
      case AnalysisPeriod.year:
        return 'Último año';
    }
  }

  int get days {
    switch (this) {
      case AnalysisPeriod.week:
        return 7;
      case AnalysisPeriod.month:
        return 30;
      case AnalysisPeriod.threeMonths:
        return 90;
      case AnalysisPeriod.year:
        return 365;
    }
  }

  DateTime get startDate {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day).subtract(Duration(days: days));
  }
}