import 'package:flutter/material.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_colors.dart';
import 'coach_avatar.dart';

class CoachFab extends StatelessWidget {
  final VoidCallback? onQuickMood;

  const CoachFab({super.key, this.onQuickMood});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: 2,
      onPressed: () => _openCoach(context),
      child: const Icon(Icons.assistant, size: 22),
    );
  }

  void _openCoach(BuildContext context) {
    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.borderLight,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const CoachAvatar(
                message:
                    'Estoy aquí para ayudarte. ¿Qué te gustaría hacer ahora?',
                icon: Icons.assistant,
              ),
              const SizedBox(height: 16),
              _SheetAction(
                icon: Icons.air,
                label: 'Respiración guiada (1 min)',
                onTap: () async {
                  Navigator.pop(ctx);
                  await _showBreathingExercise(context);
                },
              ),
              if (onQuickMood != null)
                _SheetAction(
                  icon: Icons.mood_outlined,
                  label: 'Registrar tu estado de ánimo',
                  onTap: () {
                    Navigator.pop(ctx);
                    onQuickMood!.call();
                  },
                ),
              _SheetAction(
                icon: Icons.chat_bubble_outline,
                label: 'Ir al chat',
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.of(context).pushNamed('/chat');
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SheetAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SheetAction(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 6),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.08),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: Text(label,
          style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w500)),
      onTap: onTap,
    );
  }
}

Future<void> _showBreathingExercise(BuildContext context) async {
  await showDialog(
    context: context,
    builder: (c) => const _BreathingDialog(),
  );
}

class _BreathingDialog extends StatefulWidget {
  const _BreathingDialog();

  @override
  State<_BreathingDialog> createState() => _BreathingDialogState();
}

class _BreathingDialogState extends State<_BreathingDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text('Respira conmigo', style: AppTextStyles.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Inhala 4s • Sostén 2s • Exhala 4s',
              style: AppTextStyles.caption),
          const SizedBox(height: 16),
          SizedBox(
            width: 140,
            height: 140,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final t = _controller.value; // 0..1
                final size = 60 + (t * 40);
                return Center(
                  child: Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withOpacity(0.2),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.secondary, width: 2),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Text('1 minuto', style: AppTextStyles.caption),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Listo'),
        )
      ],
    );
  }
}
