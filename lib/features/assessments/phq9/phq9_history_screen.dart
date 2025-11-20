import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/services/firestore_service.dart';

class Phq9HistoryScreen extends StatelessWidget {
  const Phq9HistoryScreen({super.key});

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final fire = FirestoreService();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Historial PHQ-9', style: AppTextStyles.title),
      ),
      body: uid == null
          ? Center(
              child: Text('Inicia sesión para ver tu historial',
                  style: AppTextStyles.caption))
          : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: fire.phq9Results(uid),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snap.data?.docs ?? [];
                if (docs.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.history,
                              size: 36, color: AppColors.textSecondary),
                          const SizedBox(height: 8),
                          Text('Aún no tienes registros',
                              style: AppTextStyles.caption,
                              textAlign: TextAlign.center),
                        ],
                      ),
                    ),
                  );
                }

                // Build scores for sparkline (oldest -> newest), limit last 12
                final scoresDesc =
                    docs.map((d) => (d.data()['total'] as int?) ?? 0).toList();
                final scores =
                    scoresDesc.reversed.take(12).toList().reversed.toList();

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.borderLight),
                        ),
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.show_chart,
                                    size: 18, color: AppColors.textSecondary),
                                const SizedBox(width: 8),
                                Text('Tendencia (últimos ${scores.length})',
                                    style: AppTextStyles.caption),
                              ],
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              height: 72,
                              width: double.infinity,
                              child: CustomPaint(
                                painter: _SparklinePainter(scores: scores),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text('0 ••• 27',
                                style: AppTextStyles.caption
                                    .copyWith(color: AppColors.textHint)),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: docs.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, i) {
                          final data = docs[i].data();
                          final total = data['total'] as int? ?? 0;
                          final severity = (data['severity'] as String?) ?? '';
                          final createdAtIso = data['createdAt'] as String?;
                          DateTime? dt;
                          if (createdAtIso != null) {
                            dt = DateTime.tryParse(createdAtIso);
                          }
                          final subtitle = dt != null ? _formatDate(dt) : '';
                          return Container(
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.borderLight),
                            ),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 12),
                            child: Row(
                              children: [
                                const Icon(Icons.assessment,
                                    color: AppColors.textSecondary),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('PHQ-9: $total',
                                          style: AppTextStyles.body),
                                      if (subtitle.isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Text('Fecha: $subtitle • $severity',
                                            style: AppTextStyles.caption),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: ElevatedButton.icon(
          onPressed: () => Navigator.pushNamed(context, '/assessments/phq9'),
          icon: const Icon(Icons.add, color: Colors.white, size: 18),
          label: Text('Nuevo cuestionario',
              style: AppTextStyles.button.copyWith(color: Colors.white)),
        ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final List<int> scores; // 0..27
  _SparklinePainter({required this.scores});

  @override
  void paint(Canvas canvas, Size size) {
    if (scores.isEmpty) return;
    final paintLine = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final paintFill = Paint()
      ..color = AppColors.primary.withOpacity(0.12)
      ..style = PaintingStyle.fill;

    const maxScore = 27.0;
    final n = scores.length;
    final dx = n == 1 ? 0.0 : size.width / (n - 1);
    final path = Path();
    final fillPath = Path();

    for (int i = 0; i < n; i++) {
      final x = dx * i;
      final v = scores[i].clamp(0, 27).toDouble();
      // y invertida (0 abajo, 27 arriba), con padding vertical ligero
      final y = size.height - (v / maxScore) * (size.height - 6) - 3;
      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }
    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    canvas.drawPath(fillPath, paintFill);
    canvas.drawPath(path, paintLine);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) {
    if (oldDelegate.scores.length != scores.length) return true;
    for (int i = 0; i < scores.length; i++) {
      if (oldDelegate.scores[i] != scores[i]) return true;
    }
    return false;
  }
}
