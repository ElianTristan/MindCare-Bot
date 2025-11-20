import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/widgets/coach_fab.dart';
import '../../core/services/firestore_service.dart';
import '../../core/services/coach_service.dart';
import '../../core/avatar/avatar_view.dart';
import '../../core/services/onboarding_service.dart';
import '../../core/services/notification_service.dart';
import '../mood/mood_model.dart';
// Ejercicios (restaurar flujo con pantalla de beneficios + comenzar)
import '../tools/exercises/exercise_intro_screen.dart';
import '../tools/exercises/breathing_exercise_screen.dart';
import '../tools/exercises/mindfulness_exercise_screen.dart';
import '../tools/exercises/gratitude_journal_screen.dart';
import '../tools/exercises/progressive_muscle_relaxation_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _user = FirebaseAuth.instance.currentUser;
  final _fire = FirestoreService();
  final CoachService _coach = const CoachService();

  String? _coachMessage;
  String? _suggestion;
  String? _displayName; // nombre preferido leído de Firestore o Auth
  bool _notifEnabled = onboardingService.notifications;
  String _nextReminder = '';
  bool _isTodayQuick = false;
  String _titlePreview = '';
  bool _assessLoaded = false;
  bool _showAssessNudge = false;
  int _daysSinceAssessment = 0;
  String? _lastPhqStr;
  String? _lastGadStr;
  MoodEntry? _todayMood;
  bool _moodLoaded = false;

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Buenos días';
    if (hour < 18) return 'Buenas tardes';
    return 'Buenas noches';
  }

  @override
  Widget build(BuildContext context) {
    // Lazy-load user data after first build
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (_coachMessage != null && _suggestion != null) return;
      final uid = _user?.uid;
      if (uid == null) return;
      try {
        final doc = await _fire.getUserDocument(uid);
        final data = doc.data();
        final name = (data?['name'] ?? _user?.displayName ?? '') as String;
        final goals =
            (data?['goals'] as List?)?.map((e) => e.toString()).toList() ??
                <String>[];
        final prefs = (data?['preferences'] as List?)
                ?.map((e) => e.toString())
                .toList() ??
            <String>[];
        final chall =
            (data?['challenges'] as List?)?.map((e) => e.toString()).toList() ??
                <String>[];
        setState(() {
          _displayName = name.isNotEmpty ? name : (_user?.displayName ?? '');
          _coachMessage =
              _coach.coachGreeting(name: _displayName ?? '', goals: goals);
          _suggestion =
              _coach.dailySuggestion(preferences: prefs, challenges: chall);
        });
      } catch (_) {
        // Keep defaults silently
      }
    });
    // Also refresh next reminder preview once per build frame
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final preview = NotificationService.instance.nextDescription(
        enabled: _notifEnabled,
        checkInTime: onboardingService.checkInTime,
        cadence: onboardingService.cadence,
      );
      if (mounted && preview != _nextReminder) {
        setState(() => _nextReminder = preview);
      }
      final copy = NotificationService.instance.previewCopy();
      final title = copy.$1;
      if (mounted && title != _titlePreview) {
        setState(() => _titlePreview = title);
      }
      final next = NotificationService.instance.nextDateTime(
        enabled: _notifEnabled,
        checkInTime: onboardingService.checkInTime,
        cadence: onboardingService.cadence,
      );
      final now = DateTime.now();
      final isToday = next.year == now.year &&
          next.month == now.month &&
          next.day == now.day;
      if (mounted && isToday != _isTodayQuick) {
        setState(() => _isTodayQuick = isToday);
      }
      // Lazy-load last assessment dates once
      if (!_assessLoaded) {
        final uid = _user?.uid;
        if (uid != null) {
          try {
            final lastPhq = await _fire.lastPhq9Date(uid);
            final lastGad = await _fire.lastGad7Date(uid);
            DateTime? latest;
            if (lastPhq != null && lastGad != null) {
              latest = lastPhq.isAfter(lastGad) ? lastPhq : lastGad;
            } else {
              latest = lastPhq ?? lastGad;
            }
            int days = 9999;
            if (latest != null) {
              final now = DateTime.now();
              days = now.difference(latest).inDays;
            }
            if (mounted) {
              setState(() {
                _assessLoaded = true;
                _daysSinceAssessment = days == 9999 ? days : days;
                _showAssessNudge = (latest == null) || (days >= 14);
                if (lastPhq != null) {
                  _lastPhqStr =
                      '${lastPhq.day.toString().padLeft(2, '0')}/${lastPhq.month.toString().padLeft(2, '0')}';
                }
                if (lastGad != null) {
                  _lastGadStr =
                      '${lastGad.day.toString().padLeft(2, '0')}/${lastGad.month.toString().padLeft(2, '0')}';
                }
              });
            }
          } catch (_) {
            if (mounted) setState(() => _assessLoaded = true);
          }
        } else {
          if (mounted) setState(() => _assessLoaded = true);
        }
      }
    });
    // Load today's mood
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (_moodLoaded) return;
      final uid = _user?.uid;
      if (uid != null) {
        try {
          final todayMood = await _fire.getTodayMood(uid);
          if (mounted) {
            setState(() {
              _todayMood = todayMood;
              _moodLoaded = true;
            });
          }
        } catch (_) {
          if (mounted) setState(() => _moodLoaded = true);
        }
      } else {
        if (mounted) setState(() => _moodLoaded = true);
      }
    });
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _getGreeting(),
                            style: AppTextStyles.overline,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            (_displayName?.isNotEmpty == true
                                    ? _displayName
                                    : (_user?.displayName)) ??
                                'Usuario',
                            style: AppTextStyles.display,
                          ),
                          if (_coachMessage != null) ...[
                            const SizedBox(height: 12),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.assistant,
                                    size: 16, color: AppColors.secondary),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _coachMessage!,
                                    style: AppTextStyles.caption,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    const AvatarView(size: 72),
                  ],
                ),
              ),
            ),

            // Notifications quick glance
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.alarm,
                              size: 18, color: AppColors.textSecondary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _notifEnabled
                                  ? 'Próximo recordatorio: $_nextReminder'
                                  : 'Recordatorios desactivados',
                              style: AppTextStyles.caption,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (_notifEnabled && _isTodayQuick) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.secondary.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color:
                                        AppColors.secondary.withOpacity(0.3)),
                              ),
                              child: Text(
                                'Hoy',
                                style: AppTextStyles.caption.copyWith(
                                    color: AppColors.secondary,
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                          const SizedBox(width: 8),
                          Switch(
                            value: _notifEnabled,
                            onChanged: (v) async {
                              setState(() => _notifEnabled = v);
                              onboardingService.notifications = v;
                              final uid = _user?.uid;
                              if (uid != null) {
                                await _fire.updateOnboardingData(uid, {
                                  'notifications': v,
                                  'updatedAt': DateTime.now().toIso8601String(),
                                });
                              }
                              await NotificationService.instance
                                  .scheduleFromOnboarding(
                                enabled: v,
                                checkInTime: onboardingService.checkInTime,
                                cadence: onboardingService.cadence,
                              );
                              if (!mounted) return;
                              final preview =
                                  NotificationService.instance.nextDescription(
                                enabled: _notifEnabled,
                                checkInTime: onboardingService.checkInTime,
                                cadence: onboardingService.cadence,
                              );
                              final next =
                                  NotificationService.instance.nextDateTime(
                                enabled: _notifEnabled,
                                checkInTime: onboardingService.checkInTime,
                                cadence: onboardingService.cadence,
                              );
                              final copy2 =
                                  NotificationService.instance.previewCopy();
                              final title2 = copy2.$1;
                              final now = DateTime.now();
                              final isToday = next.year == now.year &&
                                  next.month == now.month &&
                                  next.day == now.day;
                              setState(() {
                                _nextReminder = preview;
                                _isTodayQuick = isToday;
                                _titlePreview = title2;
                              });
                            },
                          )
                        ],
                      ),
                      if (_notifEnabled) ...[
                        const SizedBox(height: 6),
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
                      ],
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          TextButton(
                            onPressed: () async {
                              final ok = await NotificationService.instance
                                  .showTestNotification();
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(ok
                                      ? 'Notificación de prueba enviada'
                                      : 'Permiso denegado o no disponible'),
                                ),
                              );
                            },
                            child: const Text('Enviar prueba'),
                          ),
                          const SizedBox(width: 8),
                          TextButton(
                            onPressed: () {
                              Navigator.of(context)
                                  .pushNamed('/settings/notifications');
                            },
                            child: const Text('Configurar'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Assessment nudge if >=14 days
            if (_showAssessNudge)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.health_and_safety_outlined,
                                size: 18, color: AppColors.textSecondary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _daysSinceAssessment >= 14 ||
                                        _daysSinceAssessment == 9999
                                    ? 'Te recomendamos evaluar cada 2 semanas'
                                    : 'Evaluación recomendada',
                                style: AppTextStyles.caption,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.of(context)
                                    .pushNamed('/assessments/phq9'),
                                child: const Text('PHQ-9'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.of(context)
                                    .pushNamed('/assessments/gad7'),
                                child: const Text('GAD-7'),
                              ),
                            ),
                          ],
                        ),
                        if (_lastPhqStr != null || _lastGadStr != null) ...[
                          const SizedBox(height: 8),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.event_note,
                                  size: 16, color: AppColors.textSecondary),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  [
                                    if (_lastPhqStr != null)
                                      'Último PHQ-9: $_lastPhqStr',
                                    if (_lastGadStr != null)
                                      'Último GAD-7: $_lastGadStr',
                                  ].join('   •   '),
                                  style: AppTextStyles.caption,
                                ),
                              ),
                            ],
                          ),
                        ]
                      ],
                    ),
                  ),
                ),
              ),

            // Mood tracking card
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  padding: const EdgeInsets.all(20),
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
                              Icons.mood_outlined,
                              size: 20,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                                _todayMood != null
                                    ? 'Estado de ánimo de hoy'
                                    : '¿Cómo te sientes hoy?',
                                style: AppTextStyles.title),
                          ),
                          if (_moodLoaded)
                            TextButton(
                              onPressed: () {
                                Navigator.of(context)
                                    .pushNamed('/mood/history');
                              },
                              child: const Text('Ver historial'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (_todayMood != null) ...[
                        // Mostrar mood actual del día
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: _todayMood!.moodColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: _todayMood!.moodColor.withOpacity(0.3)),
                          ),
                          child: Row(
                            children: [
                              if (_todayMood!.emoji != null)
                                Text(
                                  _todayMood!.emoji!,
                                  style: const TextStyle(fontSize: 32),
                                )
                              else
                                Icon(
                                  Icons.mood,
                                  color: _todayMood!.moodColor,
                                  size: 32,
                                ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _todayMood!.moodDescription,
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: _todayMood!.moodColor,
                                      ),
                                    ),
                                    Text(
                                      '${_todayMood!.moodLevel}/10',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    if (_todayMood!.notes != null &&
                                        _todayMood!.notes!.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        _todayMood!.notes!,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textSecondary,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit_outlined),
                                onPressed: () {
                                  Navigator.of(context)
                                      .pushNamed('/mood/entry')
                                      .then((_) {
                                    // Reload mood after editing
                                    setState(() => _moodLoaded = false);
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      ] else if (_moodLoaded) ...[
                        // Botón para registrar mood
                        Container(
                          width: double.infinity,
                          height: 120,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.primary.withOpacity(0.2),
                              style: BorderStyle.solid,
                            ),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () {
                                Navigator.of(context)
                                    .pushNamed('/mood/entry')
                                    .then((_) {
                                  // Reload mood after adding
                                  setState(() => _moodLoaded = false);
                                });
                              },
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.add_reaction_outlined,
                                    size: 32,
                                    color: AppColors.primary.withOpacity(0.7),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Registrar mi estado de ánimo',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary.withOpacity(0.8),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Toca aquí para continuar',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ] else ...[
                        // Loading state
                        Container(
                          width: double.infinity,
                          height: 120,
                          decoration: BoxDecoration(
                            color: Colors.grey[50],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),

            // Pastillero digital widget
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.blue.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text('💊',
                                style: TextStyle(fontSize: 20)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text('Pastillero Digital',
                                style: AppTextStyles.title),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.of(context)
                                  .pushNamed('/medication/stats');
                            },
                            child: const Text('Ver estadísticas'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildMedicationQuickAction(
                              context,
                              title: 'Pastillero de Hoy',
                              subtitle: 'Registrar tomas',
                              icon: '📅',
                              color: Colors.blue,
                              onTap: () => Navigator.of(context)
                                  .pushNamed('/medication/daily'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildMedicationQuickAction(
                              context,
                              title: 'Mis Medicamentos',
                              subtitle: 'Gestionar lista',
                              icon: '📋',
                              color: Colors.green,
                              onTap: () => Navigator.of(context)
                                  .pushNamed('/medication/list'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Ejercicios personalizados (restaurado)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.secondary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text('🧠',
                                style: TextStyle(fontSize: 20)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Ejercicios Personalizados',
                              style: AppTextStyles.title,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.2,
                        children: [
                          _exerciseTile(
                            emoji: '🫁',
                            title: 'Respiración',
                            color: Colors.blue,
                            onTap: () => _openExercise('breathing'),
                          ),
                          _exerciseTile(
                            emoji: '🧘‍♂️',
                            title: 'Mindfulness',
                            color: Colors.purple,
                            onTap: () => _openExercise('mindfulness'),
                          ),
                          _exerciseTile(
                            emoji: '🙏',
                            title: 'Gratitud',
                            color: Colors.orange,
                            onTap: () => _openExercise('gratitude'),
                          ),
                          _exerciseTile(
                            emoji: '💆',
                            title: 'Relajación',
                            color: Colors.green,
                            onTap: () => _openExercise('relax'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            // Daily suggestion card with coach prompt
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Coach hint
                    Row(
                      children: [
                        const Icon(Icons.auto_awesome,
                            color: AppColors.secondary, size: 18),
                        const SizedBox(width: 8),
                        Text('Te acompaño con una idea rápida',
                            style: AppTextStyles.caption),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.secondary.withOpacity(0.1),
                            AppColors.primary.withOpacity(0.05),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.lightbulb_outline,
                                size: 20,
                                color: AppColors.secondary,
                              ),
                              const SizedBox(width: 8),
                              Text('Sugerencia del día',
                                  style: AppTextStyles.title),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _suggestion ??
                                'Toma 5 minutos para respirar profundamente y reconectar contigo mismo.',
                            style: AppTextStyles.body,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
      floatingActionButton: CoachFab(
        onQuickMood: () {
          // Bring attention to mood card
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Desplázate arriba para registrar tu ánimo')),
          );
        },
      ),
    );
  }

  Widget _buildMedicationQuickAction(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.2),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(icon, style: const TextStyle(fontSize: 20)),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                  textAlign: TextAlign.center,
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Tile para cada ejercicio
  Widget _exerciseTile({
    required String emoji,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.25)),
          ),
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 34)),
              const SizedBox(height: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Abre flujo con pantalla de beneficios primero
  void _openExercise(String type) {
    // Datos comunes
    late String introTitle;
    late String introDesc;
    late List<String> benefits;
    late String introEmoji;

    switch (type) {
      case 'breathing':
        introTitle = 'Respiración Guiada 4-4-4';
        introDesc =
            'Un ejercicio de respiración para calmar tu sistema nervioso: inhala 4s, sostén 4s, exhala 4s.';
        benefits = [
          'Reduce activación fisiológica rápida',
          'Mejora enfoque y claridad mental',
          'Regula el ritmo cardíaco',
          'Fácil de repetir en cualquier lugar',
        ];
        introEmoji = '🫁';
        break;
      case 'mindfulness':
        introTitle = 'Mindfulness Guiado';
        introDesc =
            'Práctica breve de atención plena para reconectar con el presente y tu cuerpo.';
        benefits = [
          'Disminuye rumiación y ansiedad',
          'Aumenta consciencia corporal',
          'Mejora regulación emocional',
          'Fortalece capacidad de enfoque',
        ];
        introEmoji = '🧘‍♂️';
        break;
      case 'gratitude':
        introTitle = 'Diario de Gratitud';
        introDesc =
            'Reflexiona sobre aspectos positivos de tu día para reforzar bienestar y perspectiva.';
        benefits = [
          'Incrementa emociones positivas',
          'Reduce sesgo negativo',
          'Refuerza resiliencia emocional',
          'Favorece hábitos de reflexión sana',
        ];
        introEmoji = '🙏';
        break;
      case 'relax':
        introTitle = 'Relajación Muscular Progresiva';
        introDesc =
            'Alterna tensión y relajación en grupos musculares para soltar acumulación de estrés físico.';
        benefits = [
          'Disminuye tensión acumulada',
          'Mejora calidad del sueño',
          'Aumenta consciencia corporal',
          'Ayuda a bajar activación general',
        ];
        introEmoji = '💆';
        break;
      default:
        introTitle = 'Ejercicio';
        introDesc = 'Ejercicio de bienestar.';
        benefits = ['Mejora tu bienestar', 'Fomenta hábitos saludables'];
        introEmoji = '✨';
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (introCtx) => ExerciseIntroScreen(
          title: introTitle,
          description: introDesc,
          benefits: benefits,
          emoji: introEmoji,
          onStart: () {
            // Navegar al ejercicio real reemplazando la intro
            Widget target;
            switch (type) {
              case 'breathing':
                target = BreathingExerciseScreen(
                  title: 'Respiración Guiada',
                  description:
                      'Ciclos de respiración 4-4-4 para regular tu estado interno.',
                );
                break;
              case 'mindfulness':
                target = const MindfulnessExerciseScreen(title: 'Mindfulness');
                break;
              case 'gratitude':
                target = const GratitudeJournalScreen(title: 'Gratitud');
                break;
              case 'relax':
                target = const ProgressiveMuscleRelaxationScreen();
                break;
              default:
                target = const MindfulnessExerciseScreen(title: 'Mindfulness');
            }
            Navigator.of(introCtx).pushReplacement(
              MaterialPageRoute(builder: (_) => target),
            );
          },
        ),
      ),
    );
  }
}
