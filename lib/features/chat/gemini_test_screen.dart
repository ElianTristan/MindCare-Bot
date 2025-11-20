import 'package:flutter/material.dart';
import '../../core/services/gemini_ai_service.dart';

class GeminiTestScreen extends StatefulWidget {
  const GeminiTestScreen({super.key});

  @override
  State<GeminiTestScreen> createState() => _GeminiTestScreenState();
}

class _GeminiTestScreenState extends State<GeminiTestScreen> {
  final _controller = TextEditingController();
  final _service = GeminiAIService();
  String _response = '';
  bool _loading = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _loading = true;
      _response = '';
    });
    try {
      final resp = await _service.sendMessage(text);
      setState(() => _response = resp);
    } catch (e) {
      setState(() => _response = 'Error: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _sampleSuggestion() async {
    setState(() {
      _loading = true;
      _response = '';
    });
    try {
      final resp = await _service.generateActivitySuggestion(
        currentMood: 'triste',
        recentActivities: ['caminar', 'trabajo pesado'],
        goals: ['dormir mejor'],
      );
      setState(() => _response = resp);
    } catch (e) {
      setState(() => _response = 'Error: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Prueba Gemini (Debug)')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Envía un prompt a Gemini (vía Firebase AI) y recibe la respuesta.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              minLines: 1,
              maxLines: 4,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Escribe aquí tu prompt...',
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _loading ? null : _send,
                    child: _loading
                        ? const SizedBox(
                            height: 16,
                            width: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Enviar'),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: _loading ? null : _sampleSuggestion,
                  child: const Text('Sugerencia ejemplo'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Respuesta:'),
            const SizedBox(height: 8),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: SingleChildScrollView(
                  child: Text(_response.isNotEmpty
                      ? _response
                      : 'Aquí aparecerá la respuesta de Gemini.'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
