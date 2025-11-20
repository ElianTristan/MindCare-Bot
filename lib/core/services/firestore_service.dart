import 'package:cloud_firestore/cloud_firestore.dart';
import '../../features/mood/mood_model.dart';
import '../../features/medication/medication_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Crea o actualiza el documento de usuario al registrarse
  Future<void> createUserDocument(String uid, Map<String, dynamic> data) {
    return _db.collection('users').doc(uid).set(data);
  }

  Future<DocumentSnapshot<Map<String, dynamic>>> getUserDocument(String uid) {
    return _db.collection('users').doc(uid).get();
  }

  Future<void> updateOnboardingData(String uid, Map<String, dynamic> data) {
    return _db.collection('users').doc(uid).set(data, SetOptions(merge: true));
  }

  // Guarda mensajes básicos en una subcolección por usuario
  Future<void> sendMessage(String uid, Map<String, dynamic> message) {
    return _db.collection('chats').doc(uid).collection('messages').add(message);
  }

  // Stream de mensajes (ordenados por creación) para mostrar en UI
  Stream<QuerySnapshot<Map<String, dynamic>>> messagesStream(String uid) {
    return _db
        .collection('chats')
        .doc(uid)
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // PHQ-9: guardar resultado
  Future<void> addPhq9Result(String uid, Map<String, dynamic> data) async {
    await _db.collection('users').doc(uid).collection('phq9').add(data);
  }

  // PHQ-9: stream de resultados (más reciente primero)
  Stream<QuerySnapshot<Map<String, dynamic>>> phq9Results(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('phq9')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Última fecha de PHQ-9 (DateTime local parseado de ISO) o null si no hay
  Future<DateTime?> lastPhq9Date(String uid) async {
    final snap = await _db
        .collection('users')
        .doc(uid)
        .collection('phq9')
        .orderBy('createdAt', descending: true)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    final iso = snap.docs.first.data()['createdAt'] as String?;
    return iso != null ? DateTime.tryParse(iso) : null;
  }

  // Último resultado PHQ-9: total, severity y fecha
  Future<Map<String, dynamic>?> lastPhq9Summary(String uid) async {
    final snap = await _db
        .collection('users')
        .doc(uid)
        .collection('phq9')
        .orderBy('createdAt', descending: true)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    final data = snap.docs.first.data();
    final createdAtIso = data['createdAt'] as String?;
    final createdAt = createdAtIso != null ? DateTime.tryParse(createdAtIso) : null;
    return {
      'total': data['total'] ?? 0,
      'severity': data['severity'] ?? '',
      'createdAt': createdAt,
    };
  }

  // GAD-7: guardar resultado
  Future<void> addGad7Result(String uid, Map<String, dynamic> data) async {
    await _db.collection('users').doc(uid).collection('gad7').add(data);
  }

  // GAD-7: stream de resultados (más reciente primero)
  Stream<QuerySnapshot<Map<String, dynamic>>> gad7Results(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('gad7')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Última fecha de GAD-7 (DateTime local parseado de ISO) o null si no hay
  Future<DateTime?> lastGad7Date(String uid) async {
    final snap = await _db
        .collection('users')
        .doc(uid)
        .collection('gad7')
        .orderBy('createdAt', descending: true)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    final iso = snap.docs.first.data()['createdAt'] as String?;
    return iso != null ? DateTime.tryParse(iso) : null;
  }

  // MOOD TRACKING

  // Mood: guardar entrada diaria
  Future<void> addMoodEntry(String uid, MoodEntry entry) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('moods')
        .add(entry.toFirestore());
  }

  // Mood: stream de entradas (más reciente primero)
  Stream<QuerySnapshot<Map<String, dynamic>>> moodEntries(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('moods')
        .orderBy('date', descending: true)
        .snapshots();
  }

  // Mood: obtener lista de entradas (para procesamiento local)
  Future<List<MoodEntry>> getMoodEntries(String uid, {int? limit}) async {
    Query<Map<String, dynamic>> query = _db
        .collection('users')
        .doc(uid)
        .collection('moods')
        .orderBy('date', descending: true);

    if (limit != null) {
      query = query.limit(limit);
    }

    final snap = await query.get();
    return snap.docs.map((doc) => MoodEntry.fromFirestore(doc)).toList();
  }

  // Mood: obtener entrada de hoy (si existe)
  Future<MoodEntry?> getTodayMood(String uid) async {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final snap = await _db
        .collection('users')
        .doc(uid)
        .collection('moods')
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .where('date', isLessThan: Timestamp.fromDate(endOfDay))
        .limit(1)
        .get();

    if (snap.docs.isEmpty) return null;
    return MoodEntry.fromFirestore(snap.docs.first);
  }

  // Mood: actualizar entrada existente
  Future<void> updateMoodEntry(
      String uid, String entryId, MoodEntry entry) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('moods')
        .doc(entryId)
        .update(entry.toFirestore());
  }

  // Mood: eliminar entrada
  Future<void> deleteMoodEntry(String uid, String entryId) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('moods')
        .doc(entryId)
        .delete();
  }

  // Mood: obtener promedio de humor de los últimos N días
  Future<double?> getAverageMood(String uid, {int days = 7}) async {
    final cutoffDate = DateTime.now().subtract(Duration(days: days));
    final snap = await _db
        .collection('users')
        .doc(uid)
        .collection('moods')
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(cutoffDate))
        .get();

    if (snap.docs.isEmpty) return null;

    final moods = snap.docs.map((doc) => MoodEntry.fromFirestore(doc)).toList();
    final average =
        moods.map((mood) => mood.moodLevel).reduce((a, b) => a + b) /
            moods.length;
    return average;
  }

  // MEDICATION MANAGEMENT

  // Medicamentos: agregar nuevo medicamento
  Future<void> addMedication(String uid, Medication medication) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('medications')
        .add(medication.toFirestore());
  }

  // Medicamentos: obtener lista de medicamentos activos
  Future<List<Medication>> getMedications(String uid,
      {bool? activeOnly}) async {
    Query<Map<String, dynamic>> query = _db
        .collection('users')
        .doc(uid)
        .collection('medications');

    // Si se requiere solo activos, filtrar (sin orderBy para evitar índice compuesto)
    if (activeOnly == true) {
      query = query.where('isActive', isEqualTo: true);
    } else {
      // Solo ordenar cuando NO se filtra
      query = query.orderBy('createdAt', descending: false);
    }

    final snap = await query.get();
    var medications = snap.docs.map((doc) => Medication.fromFirestore(doc)).toList();
    
    // Si filtramos, ordenar en memoria para evitar índice compuesto
    if (activeOnly == true) {
      medications.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    }
    
    return medications;
  }

  // Medicamentos: obtener TODOS sin filtros ni orden para evitar requisitos de índices
  Future<List<Medication>> getAllMedicationsUnordered(String uid) async {
    final snap = await _db
        .collection('users')
        .doc(uid)
        .collection('medications')
        .get();
    return snap.docs.map((doc) => Medication.fromFirestore(doc)).toList();
  }

  // Medicamentos: stream de medicamentos
  Stream<QuerySnapshot<Map<String, dynamic>>> medicationsStream(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('medications')
        .orderBy('createdAt', descending: false)
        .snapshots();
  }

  // Medicamentos: actualizar medicamento
  Future<void> updateMedication(
      String uid, String medicationId, Medication medication) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('medications')
        .doc(medicationId)
        .update(medication.toFirestore());
  }

  // Medicamentos: eliminar (desactivar) medicamento
  Future<void> deleteMedication(String uid, String medicationId) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('medications')
        .doc(medicationId)
        .update({'isActive': false});
  }

  // Medicamentos: obtener medicamentos para hoy
  Future<List<Medication>> getTodayMedications(String uid) async {
    // Evitar consultas con índices: traer todo y filtrar en memoria
    final all = await getAllMedicationsUnordered(uid);
    final medications = all.where((m) => m.isActive).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    final today = DateTime.now();

    return medications.where((med) => med.shouldTakeToday(today)).toList();
  }

  // MEDICATION TAKES (Registro de tomas)

  // Tomas: registrar que se tomó/no tomó un medicamento
  Future<void> recordMedicationTake(String uid, MedicationTake take) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('medicationTakes')
        .add(take.toFirestore());
  }

  // Tomas: actualizar registro de toma
  Future<void> updateMedicationTake(
      String uid, String takeId, MedicationTake take) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('medicationTakes')
        .doc(takeId)
        .update(take.toFirestore());
  }

  // Tomas: obtener registros de tomas por medicamento y fecha
  Future<List<MedicationTake>> getMedicationTakes(String uid,
      {String? medicationId, DateTime? date}) async {
    Query<Map<String, dynamic>> query = _db
        .collection('users')
        .doc(uid)
        .collection('medicationTakes')
        .orderBy('scheduledTime', descending: true);

    if (medicationId != null) {
      query = query.where('medicationId', isEqualTo: medicationId);
    }

    if (date != null) {
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));
      query = query
          .where('scheduledTime',
              isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('scheduledTime', isLessThan: Timestamp.fromDate(endOfDay));
    }

    final snap = await query.get();
    return snap.docs.map((doc) => MedicationTake.fromFirestore(doc)).toList();
  }

  // Tomas: obtener tomas de hoy
  Future<List<MedicationTake>> getTodayMedicationTakes(String uid) async {
    final today = DateTime.now();
    return getMedicationTakes(uid, date: today);
  }

  // Tomas: calcular adherencia (porcentaje de medicamentos tomados vs programados)
  Future<double> getMedicationAdherence(String uid, {int days = 7}) async {
    final endDate = DateTime.now();
    final startDate = endDate.subtract(Duration(days: days));

    Query<Map<String, dynamic>> query = _db
        .collection('users')
        .doc(uid)
        .collection('medicationTakes')
        .where('scheduledTime',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
        .where('scheduledTime',
            isLessThanOrEqualTo: Timestamp.fromDate(endDate));

    final snap = await query.get();
    final takes =
        snap.docs.map((doc) => MedicationTake.fromFirestore(doc)).toList();

    if (takes.isEmpty) return 0.0;

    final takenCount = takes.where((take) => take.isTaken).length;
    return (takenCount / takes.length) * 100;
  }

  // Tomas: verificar si ya existe un registro para medicamento y hora específica
  Future<MedicationTake?> getMedicationTakeBySchedule(
      String uid, String medicationId, DateTime scheduledTime) async {
    // Buscar en un rango de ±1 hora para evitar duplicados por diferencias menores de tiempo
    final startTime = scheduledTime.subtract(const Duration(hours: 1));
    final endTime = scheduledTime.add(const Duration(hours: 1));

  // Evitar índice compuesto: filtrar por rango de tiempo y luego por medicationId en memoria
  final snap = await _db
    .collection('users')
    .doc(uid)
    .collection('medicationTakes')
    .where('scheduledTime',
      isGreaterThanOrEqualTo: Timestamp.fromDate(startTime))
    .where('scheduledTime',
      isLessThanOrEqualTo: Timestamp.fromDate(endTime))
    .limit(50)
    .get();

    for (final d in snap.docs) {
      final t = MedicationTake.fromFirestore(d);
      if (t.medicationId == medicationId) return t;
    }
    return null;
  }
}
