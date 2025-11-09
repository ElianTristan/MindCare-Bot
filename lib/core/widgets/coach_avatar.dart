import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// A friendly avatar + message bubble to guide users through the app.
/// Lightweight (no external assets), rendered with shapes for crisp look.
class CoachAvatar extends StatelessWidget {
  final String message;
  final IconData? icon;
  final Color accent;
  final EdgeInsetsGeometry padding;

  const CoachAvatar({
    super.key,
    required this.message,
    this.icon,
    this.accent = AppColors.primary,
    this.padding = const EdgeInsets.symmetric(vertical: 8),
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _AvatarFace(accent: accent, icon: icon),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Text(
              message,
              style: AppTextStyles.body,
            ),
          ),
        ),
      ],
    );
  }
}

class _AvatarFace extends StatelessWidget {
  final Color accent;
  final IconData? icon;

  const _AvatarFace({required this.accent, this.icon});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: accent.withOpacity(0.12),
            shape: BoxShape.circle,
            border: Border.all(color: accent.withOpacity(0.25)),
          ),
        ),
        Positioned.fill(
          child: Center(
            child: icon != null
                ? Icon(icon, color: accent, size: 20)
                : CustomPaint(
                    size: const Size(26, 26), painter: _FacePainter(accent)),
          ),
        ),
      ],
    );
  }
}

class _FacePainter extends CustomPainter {
  final Color accent;
  _FacePainter(this.accent);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = true;

    // Head
    paint.color = Colors.white;
    final headRect = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.drawRRect(
        RRect.fromRectAndRadius(headRect, const Radius.circular(8)), paint);
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = accent.withOpacity(0.3);
    canvas.drawRRect(
        RRect.fromRectAndRadius(headRect, const Radius.circular(8)), paint);

    // Eyes
    paint
      ..style = PaintingStyle.fill
      ..color = accent;
    canvas.drawCircle(
        Offset(size.width * 0.35, size.height * 0.45), 1.6, paint);
    canvas.drawCircle(
        Offset(size.width * 0.65, size.height * 0.45), 1.6, paint);

    // Smile
    final smilePaint = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    final path = Path();
    path.moveTo(size.width * 0.35, size.height * 0.65);
    path.quadraticBezierTo(size.width * 0.5, size.height * 0.78,
        size.width * 0.65, size.height * 0.65);
    canvas.drawPath(path, smilePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
