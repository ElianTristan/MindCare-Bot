import 'package:flutter/material.dart';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/services/firestore_service.dart';

enum CorrelationType {
  positive,
  negative,
  noCorrelation,
  insufficientData,
}

class MoodMedicationCorrelation {
  final double correlationCoefficient;
  final CorrelationType correlationType;
  final List<DayCorrelation> dailyData;
  final String insight;
  final Color visualColor;
  final int analyzedDays;
  final DateTime analysisStartDate;
  final DateTime analysisEndDate;

  MoodMedicationCorrelation({
    required this.correlationCoefficient,
    required this.correlationType,
    required this.dailyData,
    required this.insight,
    required this.visualColor,
    required this.analyzedDays,
    required this.analysisStartDate,
    required this.analysisEndDate,
  });

  static Future<MoodMedicationCorrelation> analyze({
    required String userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final firestoreService = FirestoreService();
    final dailyData = <DayCorrelation>[];
    
    // Obtener datos día por día
    var currentDate = startDate;
    while (currentDate.isBefore(endDate) || currentDate.isAtSameMomentAs(endDate)) {
      try {
        // Obtener adherencia del día
        final medicationTakes = await firestoreService.getMedicationTakes(userId, date: currentDate);
        final medications = await firestoreService.getMedications(userId);
        
        // Calcular adherencia del día
        int scheduledCount = 0;
        int takenCount = 0;
        
        for (final medication in medications.where((m) => m.isActive && m.shouldTakeToday(currentDate))) {
          for (final time in medication.times) {
            if (time.specificTime != null) {
              scheduledCount++;
              
              final scheduledDateTime = DateTime(
                currentDate.year,
                currentDate.month,
                currentDate.day,
                time.specificTime!.hour,
                time.specificTime!.minute,
              );

              final take = medicationTakes.firstWhere(
                (t) => t.scheduledTime.difference(scheduledDateTime).abs().inMinutes <= 60,
                orElse: () => throw StateError('No take found'),
              );
              
              if (take.isTaken) takenCount++;
            }
          }
        }
        
        final adherencePercentage = scheduledCount > 0 ? (takenCount / scheduledCount * 100) : 100.0;
        
        // Obtener estado de ánimo del día
        final startOfDay = DateTime(currentDate.year, currentDate.month, currentDate.day);
        final endOfDay = startOfDay.add(const Duration(days: 1));

        final moodQuerySnap = await FirebaseFirestore.instance
            .collection('users')
            .doc(userId)
            .collection('moods')
            .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
            .where('date', isLessThan: Timestamp.fromDate(endOfDay))
            .limit(1)
            .get();
        
        final double? moodLevel = moodQuerySnap.docs.isNotEmpty 
            ? (moodQuerySnap.docs.first.data()['moodLevel'] as num).toDouble()
            : null;
        
        if (moodLevel != null) {
          dailyData.add(DayCorrelation(
            date: currentDate,
            adherencePercentage: adherencePercentage,
            moodLevel: moodLevel,
          ));
        }
      } catch (e) {
        // Si no hay datos para este día, continúa con el siguiente
        debugPrint('No data for $currentDate: $e');
      }
      
      currentDate = currentDate.add(const Duration(days: 1));
    }

    // Calcular correlación
    if (dailyData.length < 7) {
      return MoodMedicationCorrelation(
        correlationCoefficient: 0.0,
        correlationType: CorrelationType.insufficientData,
        dailyData: dailyData,
        insight: 'Necesitas al menos 7 días de datos para analizar la correlación.',
        visualColor: Colors.grey,
        analyzedDays: dailyData.length,
        analysisStartDate: startDate,
        analysisEndDate: endDate,
      );
    }

    final correlation = _calculatePearsonCorrelation(dailyData);
    final correlationType = _determineCorrelationType(correlation);
    final insight = _generateInsight(correlation, correlationType, dailyData);
    final color = _getCorrelationColor(correlationType);

    return MoodMedicationCorrelation(
      correlationCoefficient: correlation,
      correlationType: correlationType,
      dailyData: dailyData,
      insight: insight,
      visualColor: color,
      analyzedDays: dailyData.length,
      analysisStartDate: startDate,
      analysisEndDate: endDate,
    );
  }

  static double _calculatePearsonCorrelation(List<DayCorrelation> data) {
    if (data.length < 2) return 0.0;

    final n = data.length;
    final sumX = data.fold(0.0, (sum, d) => sum + d.adherencePercentage);
    final sumY = data.fold(0.0, (sum, d) => sum + d.moodLevel);
    final sumXY = data.fold(0.0, (sum, d) => sum + (d.adherencePercentage * d.moodLevel));
    final sumX2 = data.fold(0.0, (sum, d) => sum + (d.adherencePercentage * d.adherencePercentage));
    final sumY2 = data.fold(0.0, (sum, d) => sum + (d.moodLevel * d.moodLevel));

    final numerator = (n * sumXY) - (sumX * sumY);
    final denominator = ((n * sumX2) - (sumX * sumX)) * ((n * sumY2) - (sumY * sumY));

    if (denominator <= 0) return 0.0;

    final correlation = numerator / sqrt(denominator);
    return correlation.isNaN ? 0.0 : correlation;
  }

  static CorrelationType _determineCorrelationType(double correlation) {
    final absCorrelation = correlation.abs();
    
    if (absCorrelation < 0.1) {
      return CorrelationType.noCorrelation;
    } else if (correlation > 0.1) {
      return CorrelationType.positive;
    } else {
      return CorrelationType.negative;
    }
  }

  static String _generateInsight(double correlation, CorrelationType type, List<DayCorrelation> data) {
    final strength = correlation.abs();
    final avgAdherence = data.fold(0.0, (sum, d) => sum + d.adherencePercentage) / data.length;

    switch (type) {
      case CorrelationType.positive:
        if (strength > 0.5) {
          return 'Existe una correlación positiva fuerte entre tu adherencia a medicamentos y tu estado de ánimo. Los días que tomas tus medicamentos según lo programado, tu ánimo tiende a ser mejor.';
        } else if (strength > 0.3) {
          return 'Hay una correlación positiva moderada entre medicamentos y ánimo. Mantener la rutina de medicamentos puede ayudar a tu bienestar emocional.';
        } else {
          return 'Se observa una leve tendencia positiva entre adherencia y ánimo. Continúa con tu rutina de medicamentos.';
        }

      case CorrelationType.negative:
        return 'Los datos sugieren que otros factores pueden estar influyendo más en tu estado de ánimo que la adherencia a medicamentos. Considera hablar con tu médico.';

      case CorrelationType.noCorrelation:
        if (avgAdherence > 80) {
          return 'Tu adherencia a medicamentos es excelente (${avgAdherence.toInt()}%). El estado de ánimo puede estar influenciado por otros factores del día a día.';
        } else {
          return 'No se observa una correlación clara en este período. Mejorar la adherencia podría ayudar a evaluar mejor la relación.';
        }

      case CorrelationType.insufficientData:
        return 'Necesitas más días de datos para un análisis confiable.';
    }
  }

  static Color _getCorrelationColor(CorrelationType type) {
    switch (type) {
      case CorrelationType.positive:
        return Colors.green;
      case CorrelationType.negative:
        return Colors.orange;
      case CorrelationType.noCorrelation:
        return Colors.blue;
      case CorrelationType.insufficientData:
        return Colors.grey;
    }
  }

  String get correlationStrength {
    final abs = correlationCoefficient.abs();
    if (abs < 0.1) return 'Sin correlación';
    if (abs < 0.3) return 'Débil';
    if (abs < 0.5) return 'Moderada';
    if (abs < 0.7) return 'Fuerte';
    return 'Muy fuerte';
  }

  String get correlationDirection {
    if (correlationCoefficient > 0.1) return 'Positiva';
    if (correlationCoefficient < -0.1) return 'Negativa';
    return 'Neutral';
  }

  List<DayCorrelation> get significantDays {
    return dailyData.where((day) {
      return (day.adherencePercentage >= 80 && day.moodLevel >= 7) || 
             (day.adherencePercentage <= 50 && day.moodLevel <= 4);
    }).toList();
  }
}

class DayCorrelation {
  final DateTime date;
  final double adherencePercentage;
  final double moodLevel;

  DayCorrelation({
    required this.date,
    required this.adherencePercentage,
    required this.moodLevel,
  });

  Color get dayColor {
    // Color basado en la combinación de adherencia y mood
    if (adherencePercentage >= 80 && moodLevel >= 7) {
      return Colors.green; // Excelente día
    } else if (adherencePercentage >= 60 && moodLevel >= 5) {
      return Colors.blue; // Buen día
    } else if (adherencePercentage <= 40 || moodLevel <= 3) {
      return Colors.red; // Día difícil
    } else {
      return Colors.orange; // Día promedio
    }
  }

  String get dayDescription {
    if (adherencePercentage >= 80 && moodLevel >= 7) {
      return 'Excelente día: Alta adherencia y buen ánimo';
    } else if (adherencePercentage >= 60 && moodLevel >= 5) {
      return 'Buen día: Adherencia adecuada y ánimo estable';
    } else if (adherencePercentage <= 40 && moodLevel <= 3) {
      return 'Día difícil: Baja adherencia y ánimo bajo';
    } else if (adherencePercentage >= 80 && moodLevel <= 4) {
      return 'Adherencia alta pero ánimo bajo';
    } else if (adherencePercentage <= 50 && moodLevel >= 7) {
      return 'Buen ánimo pese a baja adherencia';
    } else {
      return 'Día promedio';
    }
  }
}

class CorrelationAnalysisService {
  static Future<MoodMedicationCorrelation> getCorrelationAnalysis({
    required String userId,
    required int daysBack,
  }) async {
    final endDate = DateTime.now();
    final startDate = endDate.subtract(Duration(days: daysBack));

    return await MoodMedicationCorrelation.analyze(
      userId: userId,
      startDate: startDate,
      endDate: endDate,
    );
  }

  static Future<List<String>> getActionableRecommendations({
    required MoodMedicationCorrelation correlation,
  }) async {
    final recommendations = <String>[];

    switch (correlation.correlationType) {
      case CorrelationType.positive:
        recommendations.addAll([
          'Mantén tu rutina de medicamentos, está teniendo un impacto positivo',
          'Programa recordatorios para los horarios donde más se te olvida',
          'Celebra los días de alta adherencia - es un logro importante',
        ]);
        break;

      case CorrelationType.negative:
        recommendations.addAll([
          'Consulta con tu médico sobre posibles ajustes en la medicación',
          'Considera factores externos que puedan estar afectando tu ánimo',
          'Mantén un diario de síntomas además del seguimiento de medicamentos',
        ]);
        break;

      case CorrelationType.noCorrelation:
        recommendations.addAll([
          'Continúa con la adherencia mientras evaluamos otros factores',
          'Registra más detalles sobre tu día a día en las notas de ánimo',
          'Considera incorporar otras actividades de bienestar',
        ]);
        break;

      case CorrelationType.insufficientData:
        recommendations.addAll([
          'Registra tu estado de ánimo diariamente por al menos una semana',
          'Asegúrate de tomar y registrar tus medicamentos consistentemente',
          'Vuelve a revisar el análisis cuando tengas más datos',
        ]);
        break;
    }

    // Recomendaciones específicas basadas en patrones
    final avgAdherence = correlation.dailyData.isNotEmpty
        ? correlation.dailyData.fold(0.0, (sum, d) => sum + d.adherencePercentage) / correlation.dailyData.length
        : 0.0;

    if (avgAdherence < 70) {
      recommendations.add('Tu adherencia promedio es del ${avgAdherence.toInt()}%. Intenta mejorarla al 80% o más');
    }

    final lowMoodDays = correlation.dailyData.where((d) => d.moodLevel <= 4).length;
    if (lowMoodDays > correlation.dailyData.length * 0.3) {
      recommendations.add('Has tenido varios días de ánimo bajo. Considera hablar con un profesional de la salud');
    }

    return recommendations;
  }
}