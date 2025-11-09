import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart' as flutter;

enum MedicationFrequency {
  daily, // Diario
  everyOtherDay, // Cada 2 días
  weekly, // Semanal
  asNeeded, // Según necesidad
}

extension MedicationFrequencyExtension on MedicationFrequency {
  String get label {
    switch (this) {
      case MedicationFrequency.daily:
        return 'Diario';
      case MedicationFrequency.everyOtherDay:
        return 'Cada 2 días';
      case MedicationFrequency.weekly:
        return 'Semanal';
      case MedicationFrequency.asNeeded:
        return 'Según necesidad';
    }
  }
}

enum TimeOfDay {
  morning, // Mañana (6:00 - 12:00)
  afternoon, // Tarde (12:00 - 18:00)
  evening, // Noche (18:00 - 24:00)
}

extension TimeOfDayExtension on TimeOfDay {
  String get label {
    switch (this) {
      case TimeOfDay.morning:
        return 'Mañana';
      case TimeOfDay.afternoon:
        return 'Tarde';
      case TimeOfDay.evening:
        return 'Noche';
    }
  }

  String get icon {
    switch (this) {
      case TimeOfDay.morning:
        return '🌅';
      case TimeOfDay.afternoon:
        return '☀️';
      case TimeOfDay.evening:
        return '🌙';
    }
  }

  flutter.Color get color {
    switch (this) {
      case TimeOfDay.morning:
        return const flutter.Color(0xFFFF9800); // Orange
      case TimeOfDay.afternoon:
        return const flutter.Color(0xFF2196F3); // Blue
      case TimeOfDay.evening:
        return const flutter.Color(0xFF9C27B0); // Purple
    }
  }
}

class MedicationTime {
  final TimeOfDay timeOfDay;
  final flutter.TimeOfDay? specificTime; // Flutter's TimeOfDay for time picker
  final String? notes; // Notas específicas del horario

  MedicationTime({
    required this.timeOfDay,
    this.specificTime,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'timeOfDay': timeOfDay.name,
      'specificTime': specificTime != null
          ? '${specificTime!.hour.toString().padLeft(2, '0')}:${specificTime!.minute.toString().padLeft(2, '0')}'
          : null,
      'notes': notes,
    };
  }

  factory MedicationTime.fromMap(Map<String, dynamic> map) {
    flutter.TimeOfDay? parsedSpecificTime;
    if (map['specificTime'] != null) {
      final parts = (map['specificTime'] as String).split(':');
      if (parts.length == 2) {
        parsedSpecificTime = flutter.TimeOfDay(
          hour: int.parse(parts[0]),
          minute: int.parse(parts[1]),
        );
      }
    }

    return MedicationTime(
      timeOfDay: TimeOfDay.values.firstWhere(
        (e) => e.name == map['timeOfDay'],
        orElse: () => TimeOfDay.morning,
      ),
      specificTime: parsedSpecificTime,
      notes: map['notes'],
    );
  }

  String get timeLabel {
    switch (timeOfDay) {
      case TimeOfDay.morning:
        return '🌅 Mañana';
      case TimeOfDay.afternoon:
        return '☀️ Tarde';
      case TimeOfDay.evening:
        return '🌙 Noche';
    }
  }
}

class Medication {
  final String? id;
  final String name;
  final String dosage; // "500mg", "1 pastilla", etc.
  final String? instructions; // "Tomar con comida", etc.
  final String? notes; // "Evitar conducir", etc.
  final List<MedicationTime> times; // Horarios de toma
  final MedicationFrequency frequency;
  final DateTime startDate;
  final DateTime? endDate; // Opcional, para tratamientos limitados
  final bool isActive;
  final DateTime createdAt;

  Medication({
    this.id,
    required this.name,
    required this.dosage,
    this.instructions,
    this.notes,
    required this.times,
    required this.frequency,
    required this.startDate,
    this.endDate,
    this.isActive = true,
    required this.createdAt,
  });

  // Create from Firestore document
  factory Medication.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Medication(
      id: doc.id,
      name: data['name'] ?? '',
      dosage: data['dosage'] ?? '',
      instructions: data['instructions'],
      notes: data['notes'],
      times: (data['times'] as List<dynamic>?)
              ?.map((t) => MedicationTime.fromMap(t as Map<String, dynamic>))
              .toList() ??
          [],
      frequency: MedicationFrequency.values.firstWhere(
        (e) => e.name == data['frequency'],
        orElse: () => MedicationFrequency.daily,
      ),
      startDate: (data['startDate'] as Timestamp).toDate(),
      endDate: data['endDate'] != null
          ? (data['endDate'] as Timestamp).toDate()
          : null,
      isActive: data['isActive'] ?? true,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  // Convert to Firestore map
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'dosage': dosage,
      'instructions': instructions,
      'notes': notes,
      'times': times.map((t) => t.toMap()).toList(),
      'frequency': frequency.name,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': endDate != null ? Timestamp.fromDate(endDate!) : null,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  String get frequencyLabel {
    switch (frequency) {
      case MedicationFrequency.daily:
        return 'Diario';
      case MedicationFrequency.everyOtherDay:
        return 'Cada 2 días';
      case MedicationFrequency.weekly:
        return 'Semanal';
      case MedicationFrequency.asNeeded:
        return 'Según necesidad';
    }
  }

  // Obtener próxima hora de toma
  DateTime? getNextDoseTime() {
    if (!isActive || times.isEmpty) return null;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Verificar si debe tomar hoy según la frecuencia
    if (!shouldTakeToday(today)) return null;

    // Encontrar la próxima hora de hoy
    for (final medTime in times) {
      if (medTime.specificTime != null) {
        final scheduleTime = today.add(
          Duration(
            hours: medTime.specificTime!.hour,
            minutes: medTime.specificTime!.minute,
          ),
        );

        if (scheduleTime.isAfter(now)) {
          return scheduleTime;
        }
      }
    }

    // Si no hay más horarios hoy, calcular para el próximo día válido
    DateTime nextValidDay = today.add(const Duration(days: 1));
    while (!shouldTakeToday(nextValidDay)) {
      nextValidDay = nextValidDay.add(const Duration(days: 1));
    }

    if (times.isNotEmpty && times.first.specificTime != null) {
      final firstTime = times.first;
      return nextValidDay.add(
        Duration(
          hours: firstTime.specificTime!.hour,
          minutes: firstTime.specificTime!.minute,
        ),
      );
    }

    return null;
  }

  // Verificar si debe tomar el medicamento en una fecha específica
  bool shouldTakeToday(DateTime date) {
    if (!isActive) return false;
    if (date
        .isBefore(DateTime(startDate.year, startDate.month, startDate.day))) {
      return false;
    }
    if (endDate != null &&
        date.isAfter(DateTime(endDate!.year, endDate!.month, endDate!.day))) {
      return false;
    }

    switch (frequency) {
      case MedicationFrequency.daily:
        return true;
      case MedicationFrequency.everyOtherDay:
        final daysDiff = date.difference(startDate).inDays;
        return daysDiff % 2 == 0;
      case MedicationFrequency.weekly:
        final daysDiff = date.difference(startDate).inDays;
        return daysDiff % 7 == 0;
      case MedicationFrequency.asNeeded:
        return false; // Solo manual
    }
  }

  // Copy with method for updates
  Medication copyWith({
    String? id,
    String? name,
    String? dosage,
    String? notes,
    List<MedicationTime>? times,
    MedicationFrequency? frequency,
    DateTime? startDate,
    DateTime? endDate,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return Medication(
      id: id ?? this.id,
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      notes: notes ?? this.notes,
      times: times ?? this.times,
      frequency: frequency ?? this.frequency,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

// Modelo para registrar cuando se tomó una dosis
class MedicationTake {
  final String? id;
  final String medicationId;
  final DateTime scheduledTime; // Hora programada
  final DateTime? takenTime; // Hora real de toma (null si no se tomó)
  final bool isTaken;
  final String? notes; // "Se me olvidó", "Tomé tarde por...", etc.
  final int? moodBefore; // Estado de ánimo antes (1-10, opcional)
  final int? moodAfter; // Estado de ánimo después (1-10, opcional)

  MedicationTake({
    this.id,
    required this.medicationId,
    required this.scheduledTime,
    this.takenTime,
    required this.isTaken,
    this.notes,
    this.moodBefore,
    this.moodAfter,
  });

  factory MedicationTake.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MedicationTake(
      id: doc.id,
      medicationId: data['medicationId'] ?? '',
      scheduledTime: (data['scheduledTime'] as Timestamp).toDate(),
      takenTime: data['takenTime'] != null
          ? (data['takenTime'] as Timestamp).toDate()
          : null,
      isTaken: data['isTaken'] ?? false,
      notes: data['notes'],
      moodBefore: data['moodBefore'],
      moodAfter: data['moodAfter'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'medicationId': medicationId,
      'scheduledTime': Timestamp.fromDate(scheduledTime),
      'takenTime': takenTime != null ? Timestamp.fromDate(takenTime!) : null,
      'isTaken': isTaken,
      'notes': notes,
      'moodBefore': moodBefore,
      'moodAfter': moodAfter,
    };
  }

  String get statusLabel {
    if (!isTaken) return 'No tomado';
    if (takenTime == null) return 'Tomado';

    final diff = takenTime!.difference(scheduledTime).inMinutes;
    if (diff.abs() <= 30) return 'Tomado a tiempo';
    if (diff > 0) return 'Tomado tarde';
    return 'Tomado temprano';
  }

  flutter.Color get statusColor {
    if (!isTaken) return flutter.Colors.red;
    if (takenTime == null) return flutter.Colors.green;

    final diff = takenTime!.difference(scheduledTime).inMinutes;
    if (diff.abs() <= 30) return flutter.Colors.green;
    if (diff > 0) return flutter.Colors.orange;
    return flutter.Colors.blue;
  }
}
