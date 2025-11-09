import 'package:flutter/material.dart';
import '../../../core/services/onboarding_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/selectable_chip.dart';
import '../../../core/avatar/avatar_scope.dart';
import '../../../core/avatar/avatar_view.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  // Curated options
  final List<Map<String, dynamic>> _goalOptions = [
    {'label': 'Reducir estrés', 'icon': Icons.self_improvement},
    {'label': 'Ansiedad', 'icon': Icons.favorite_outline},
    {'label': 'Dormir mejor', 'icon': Icons.nightlight_round},
    {'label': 'Estado de ánimo', 'icon': Icons.mood_outlined},
    {'label': 'Hábitos saludables', 'icon': Icons.calendar_month},
    {'label': 'Concentración', 'icon': Icons.center_focus_strong},
  ];

  final List<Map<String, dynamic>> _challengeOptions = [
    {'label': 'Preocupaciones constantes', 'icon': Icons.cloudy_snowing},
    {
      'label': 'Falta de motivación',
      'icon': Icons.energy_savings_leaf_outlined
    },
    {'label': 'Pensamientos repetitivos', 'icon': Icons.refresh_outlined},
    {'label': 'Dificultad para dormir', 'icon': Icons.bedtime},
    {'label': 'Estrés laboral/escolar', 'icon': Icons.work_outline},
    {'label': 'Emociones intensas', 'icon': Icons.bolt_outlined},
  ];

  final List<Map<String, dynamic>> _preferenceOptions = [
    {'label': 'Respiración guiada', 'icon': Icons.air},
    {'label': 'Mindfulness', 'icon': Icons.spa_outlined},
    {'label': 'Diario/Reflexión', 'icon': Icons.edit_note},
    {'label': 'Ejercicios CBT', 'icon': Icons.psychology_alt_outlined},
    {'label': 'Psicoeducación', 'icon': Icons.school_outlined},
    {'label': 'Rutinas breves', 'icon': Icons.timer_outlined},
  ];

  final Set<String> _goalsSelected = {...onboardingService.goals};
  final Set<String> _challengesSelected = {...onboardingService.challenges};
  final Set<String> _preferencesSelected = {...onboardingService.preferences};

  void _recomputeAvatar() {
    // Elige un avatar según las selecciones con una prioridad simple.
    String normalize(String v) => v
        .trim()
        .toLowerCase()
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u');

    String? mapLabel(String label) {
      final k = normalize(label);
      if (k.contains('dormir')) return 'dormir_mejor';
      if (k.contains('concentracion')) return 'concentracion';
      if (k.contains('concentración')) return 'concentracion';
      if (k.contains('estres') || k.contains('ansiedad')) return 'estres';
      if (k.contains('motivacion')) return 'falta_de_motivacion';
      if (k.contains('estado de animo') || k.contains('pensamientos')) {
        return 'pensativo';
      }
      if (k.contains('emociones intensas') || k.contains('habitos')) {
        return 'entusiasta';
      }
      return null;
    }

    // recorre por prioridad
    const priority = [
      'estres',
      'dormir_mejor',
      'concentracion',
      'falta_de_motivacion',
      'pensativo',
      'entusiasta',
    ];

    final all = [
      ..._goalsSelected.map(mapLabel),
      ..._challengesSelected.map(mapLabel),
      ..._preferencesSelected.map(mapLabel),
    ].whereType<String>().toSet();

    for (final key in priority) {
      if (all.contains(key)) {
        AvatarScope.of(context).updateAvatar(key);
        return;
      }
    }
    AvatarScope.of(context).updateAvatar('principal');
  }

  Color? _tintForLabel(String label) {
    final k = label.toLowerCase();
    if (k.contains('estres') || k.contains('ansiedad')) return AppColors.error;
    if (k.contains('dormir')) return Colors.indigo;
    if (k.contains('concentr')) return Colors.blueGrey;
    if (k.contains('motivaci')) return AppColors.warning;
    if (k.contains('estado de animo') || k.contains('pensamientos')) {
      return AppColors.secondary; // pensativo
    }
    if (k.contains('emociones intensas') || k.contains('habitos')) {
      return AppColors.success; // entusiasta/positivo
    }
    return null;
  }

  void _toggle(Set<String> set, String value) {
    set.contains(value) ? set.remove(value) : set.add(value);
    setState(() {});
    _recomputeAvatar();
  }

  void _next() {
    onboardingService
      ..goals = _goalsSelected.toList()
      ..challenges = _challengesSelected.toList()
      ..preferences = _preferencesSelected.toList();
    Navigator.pushNamed(context, '/onboarding/routine');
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
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: AvatarView(size: 36),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 32),

              // Progress indicator
              LinearProgressIndicator(
                value: 0.5,
                backgroundColor: AppColors.borderLight,
                valueColor:
                    const AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),

              const SizedBox(height: 40),

              // Title + avatar
              Text('Personalicemos tu acompañamiento',
                  style: AppTextStyles.headline),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const AvatarView(size: 56),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Elige algunas opciones. Luego podremos ajustarlas en cualquier momento.',
                      style: AppTextStyles.caption,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              Text('¿Qué te gustaría mejorar?', style: AppTextStyles.title),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _goalOptions
                    .map((e) => SelectableChip(
                          label: e['label'],
                          icon: e['icon'],
                          selected: _goalsSelected.contains(e['label']),
                          tintColor: _tintForLabel(e['label']),
                          onTap: () => _toggle(_goalsSelected, e['label']),
                        ))
                    .toList(),
              ),

              const SizedBox(height: 24),

              Text('¿Qué te está costando hoy?', style: AppTextStyles.title),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _challengeOptions
                    .map((e) => SelectableChip(
                          label: e['label'],
                          icon: e['icon'],
                          selected: _challengesSelected.contains(e['label']),
                          tintColor: _tintForLabel(e['label']),
                          onTap: () => _toggle(_challengesSelected, e['label']),
                        ))
                    .toList(),
              ),

              const SizedBox(height: 24),

              Text('¿Cómo prefieres trabajar?', style: AppTextStyles.title),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _preferenceOptions
                    .map((e) => SelectableChip(
                          label: e['label'],
                          icon: e['icon'],
                          selected: _preferencesSelected.contains(e['label']),
                          tintColor: _tintForLabel(e['label']),
                          onTap: () =>
                              _toggle(_preferencesSelected, e['label']),
                        ))
                    .toList(),
              ),

              const Spacer(),

              // Next button
              ElevatedButton(
                onPressed: _goalsSelected.isEmpty &&
                        _challengesSelected.isEmpty &&
                        _preferencesSelected.isEmpty
                    ? null
                    : _next,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: Text('Siguiente',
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
