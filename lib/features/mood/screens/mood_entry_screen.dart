import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../mood_model.dart';
import '../../../core/services/firestore_service.dart';

class MoodEntryScreen extends StatefulWidget {
  final MoodEntry? existingEntry; // Para editar una entrada existente

  const MoodEntryScreen({super.key, this.existingEntry});

  @override
  State<MoodEntryScreen> createState() => _MoodEntryScreenState();
}

class _MoodEntryScreenState extends State<MoodEntryScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final TextEditingController _notesController = TextEditingController();

  int _selectedMood = 5;
  String? _selectedEmoji;
  bool _isLoading = false;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    if (widget.existingEntry != null) {
      _isEditing = true;
      _selectedMood = widget.existingEntry!.moodLevel;
      _selectedEmoji = widget.existingEntry!.emoji;
      _notesController.text = widget.existingEntry!.notes ?? '';
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveMoodEntry() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      final entry = MoodEntry(
        id: widget.existingEntry?.id ?? '',
        date: today,
        moodLevel: _selectedMood,
        emoji: _selectedEmoji,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        createdAt: widget.existingEntry?.createdAt ?? now,
      );

      if (_isEditing && widget.existingEntry != null) {
        await _firestoreService.updateMoodEntry(
            user.uid, widget.existingEntry!.id, entry);
      } else {
        await _firestoreService.addMoodEntry(user.uid, entry);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEditing
                ? 'Estado de ánimo actualizado'
                : 'Estado de ánimo guardado'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar Estado de Ánimo' : 'Cómo te Sientes'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Título principal
            const Text(
              '¿Cómo te sientes hoy?',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _isEditing
                  ? 'Actualiza tu estado de ánimo'
                  : 'Registra tu estado de ánimo del día',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 32),

            // Selector de estado de ánimo
            const Text(
              'Estado de ánimo',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),

            // Escala visual 1-10
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _getMoodColor(_selectedMood).withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: _getMoodColor(_selectedMood).withOpacity(0.3)),
              ),
              child: Column(
                children: [
                  Text(
                    _getMoodDescription(_selectedMood),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: _getMoodColor(_selectedMood),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Slider
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: _getMoodColor(_selectedMood),
                      thumbColor: _getMoodColor(_selectedMood),
                      overlayColor:
                          _getMoodColor(_selectedMood).withOpacity(0.2),
                      valueIndicatorColor: _getMoodColor(_selectedMood),
                    ),
                    child: Slider(
                      value: _selectedMood.toDouble(),
                      min: 1,
                      max: 10,
                      divisions: 9,
                      label: _selectedMood.toString(),
                      onChanged: (value) {
                        setState(() {
                          _selectedMood = value.round();
                          // Reset emoji when mood changes
                          _selectedEmoji = null;
                        });
                      },
                    ),
                  ),

                  // Escala numérica
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('1',
                          style: TextStyle(fontSize: 12, color: Colors.grey)),
                      Text('5',
                          style: TextStyle(fontSize: 12, color: Colors.grey)),
                      Text('10',
                          style: TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Selector de emoji
            const Text(
              'Emoji (opcional)',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children:
                    MoodEntry.getEmojisForMood(_selectedMood).map((emoji) {
                  final isSelected = _selectedEmoji == emoji;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedEmoji = isSelected ? null : emoji;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? _getMoodColor(_selectedMood).withOpacity(0.2)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        border: isSelected
                            ? Border.all(color: _getMoodColor(_selectedMood))
                            : null,
                      ),
                      child: Text(
                        emoji,
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 24),

            // Campo de notas
            const Text(
              'Notas (opcional)',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _notesController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: '¿Qué ha influido en tu estado de ánimo hoy?',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.all(16),
              ),
            ),

            const SizedBox(height: 32),

            // Botón guardar
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveMoodEntry,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _getMoodColor(_selectedMood),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        _isEditing ? 'Actualizar' : 'Guardar Estado de Ánimo',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getMoodColor(int mood) {
    if (mood <= 3) {
      return const Color(0xFFE53E3E); // Red
    } else if (mood <= 5) {
      return const Color(0xFFED8936); // Orange
    } else if (mood <= 7) {
      return const Color(0xFFECC94B); // Yellow
    } else {
      return const Color(0xFF48BB78); // Green
    }
  }

  String _getMoodDescription(int mood) {
    switch (mood) {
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
}
