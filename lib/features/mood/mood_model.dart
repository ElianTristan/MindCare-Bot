import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class MoodEntry {
  final String id;
  final DateTime date;
  final int moodLevel; // 1-10 scale
  final String? emoji;
  final String? notes;
  final DateTime createdAt;

  MoodEntry({
    required this.id,
    required this.date,
    required this.moodLevel,
    this.emoji,
    this.notes,
    required this.createdAt,
  });

  // Create from Firestore document
  factory MoodEntry.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MoodEntry(
      id: doc.id,
      date: (data['date'] as Timestamp).toDate(),
      moodLevel: data['moodLevel'] as int,
      emoji: data['emoji'] as String?,
      notes: data['notes'] as String?,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  // Convert to Firestore map
  Map<String, dynamic> toFirestore() {
    return {
      'date': Timestamp.fromDate(date),
      'moodLevel': moodLevel,
      'emoji': emoji,
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Get mood description
  String get moodDescription {
    switch (moodLevel) {
      case 1:
        return 'Muy mal';
      case 2:
        return 'Mal';
      case 3:
        return 'Bajo';
      case 4:
        return 'No muy bien';
      case 5:
        return 'Regular';
      case 6:
        return 'Bien';
      case 7:
        return 'Bastante bien';
      case 8:
        return 'Muy bien';
      case 9:
        return 'Excelente';
      case 10:
        return 'Increíble';
      default:
        return 'Desconocido';
    }
  }

  // Get mood color
  Color get moodColor {
    if (moodLevel <= 3) {
      return const Color(0xFFE53E3E); // Red
    } else if (moodLevel <= 5) {
      return const Color(0xFFED8936); // Orange
    } else if (moodLevel <= 7) {
      return const Color(0xFFECC94B); // Yellow
    } else {
      return const Color(0xFF48BB78); // Green
    }
  }

  // Get suggested emojis for mood level
  static List<String> getEmojisForMood(int moodLevel) {
    switch (moodLevel) {
      case 1:
      case 2:
        return ['😢', '😞', '😔', '😰', '😭'];
      case 3:
      case 4:
        return ['😕', '🙁', '😐', '😑', '😦'];
      case 5:
      case 6:
        return ['🙂', '😊', '😌', '😉', '🤗'];
      case 7:
      case 8:
        return ['😄', '😃', '😊', '🥰', '😍'];
      case 9:
      case 10:
        return ['🤩', '😁', '🥳', '🤗', '😍'];
      default:
        return ['🙂', '😊', '😄', '😢', '😐'];
    }
  }

  // Copy with method for updates
  MoodEntry copyWith({
    String? id,
    DateTime? date,
    int? moodLevel,
    String? emoji,
    String? notes,
    DateTime? createdAt,
  }) {
    return MoodEntry(
      id: id ?? this.id,
      date: date ?? this.date,
      moodLevel: moodLevel ?? this.moodLevel,
      emoji: emoji ?? this.emoji,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
