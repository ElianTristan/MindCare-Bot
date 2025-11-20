import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/services/firestore_service.dart';
import 'gad7_model.dart';

class Gad7Screen extends StatefulWidget {
  const Gad7Screen({super.key});

  @override
  State<Gad7Screen> createState() => _Gad7ScreenState();
}

class _Gad7ScreenState extends State<Gad7Screen> {
  final _answers = <String, int>{};
  bool _saving = false;
  final _fire = FirestoreService();

  int get _total => _answers.values.fold(0, (a, b) => a + b);

  Future<void> _save() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    if (_answers.length < gad7Items.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Responde todas las preguntas')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await _fire.addGad7Result(user.uid, {
        'answers': gad7Items.map((q) => _answers[q.id]).toList(),
        'total': _total,
        'severity': gad7Severity(_total),
        'createdAt': DateTime.now().toIso8601String(),
      });
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/assessments/gad7/history');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo guardar. Intenta de nuevo.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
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
        title: Text('GAD-7', style: AppTextStyles.title),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'En las últimas 2 semanas, ¿con qué frecuencia te han afectado los siguientes problemas?',
            style: AppTextStyles.body,
          ),
          const SizedBox(height: 12),
          ...gad7Items.map((q) => _QuestionCard(
                question: q,
                value: _answers[q.id],
                onChanged: (v) => setState(() => _answers[q.id] = v),
              )),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderLight),
            ),
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const Icon(Icons.assessment_outlined,
                    color: AppColors.textSecondary, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Puntaje: $_total • Severidad: ${gad7Severity(_total)}',
                    style: AppTextStyles.caption,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                : Text('Guardar y ver historial',
                    style: AppTextStyles.button.copyWith(color: Colors.white)),
          )
        ],
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  final Gad7Item question;
  final int? value;
  final ValueChanged<int> onChanged;

  const _QuestionCard(
      {required this.question, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(question.text, style: AppTextStyles.body),
          const SizedBox(height: 8),
          ...gad7Options.entries.map(
            (e) => RadioListTile<int>(
              contentPadding: EdgeInsets.zero,
              title: Text(e.key, style: AppTextStyles.caption),
              value: e.value,
              groupValue: value,
              onChanged: (v) => v == null ? null : onChanged(v),
            ),
          )
        ],
      ),
    );
  }
}
