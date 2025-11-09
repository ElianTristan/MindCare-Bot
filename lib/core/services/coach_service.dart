class CoachService {
  const CoachService();

  String coachGreeting({required String name, List<String>? goals}) {
    final firstName = (name.isEmpty ? 'Hola' : 'Hola $name').trim();
    final goal = (goals != null && goals.isNotEmpty)
        ? goals.first.toLowerCase()
        : 'tu bienestar';
    return "$firstName, hoy podemos dar un pequeño paso para ${_normalize(goal)}. Estoy contigo.";
  }

  String dailySuggestion(
      {List<String>? preferences, List<String>? challenges}) {
    // Priority by preferences
    final prefs = preferences ?? const [];
    if (prefs.contains('Respiración guiada')) {
      return 'Haz 3 ciclos de respiración 4-2-4. Inhala 4s, sostén 2s y exhala 4s.';
    }
    if (prefs.contains('Mindfulness')) {
      return 'Mindfulness 2 minutos: observa 3 cosas que ves, 2 que oyes y 1 que sientes.';
    }
    if (prefs.contains('Diario/Reflexión')) {
      return 'Anota en 3 líneas: ¿qué me preocupa?, ¿qué puedo controlar?, ¿qué haré hoy?';
    }
    if (prefs.contains('Ejercicios CBT')) {
      return 'CBT breve: identifica un pensamiento difícil y busca una alternativa más balanceada.';
    }
    if (prefs.contains('Psicoeducación')) {
      return 'Dato: las emociones suben y bajan como olas; respira y date 10 minutos antes de actuar.';
    }
    if (prefs.contains('Rutinas breves')) {
      return 'Micro-rutina: levántate, estira brazos 30s y toma un vaso de agua.';
    }

    // Fallback by challenges
    final chall = challenges ?? const [];
    if (chall.contains('Dificultad para dormir')) {
      return 'Esta noche evita pantallas 30 minutos antes y prueba respiración 4-2-4 en cama.';
    }
    if (chall.contains('Preocupaciones constantes')) {
      return 'Agenda 5 min de “tiempo para preocuparse” y vuelve al presente el resto del día.';
    }

    // Generic fallback
    return 'Toma 5 minutos para respirar y reconectar contigo mismo.';
  }

  String _normalize(String s) {
    // Ensure friendly lower-case without punctuation issues
    return s.replaceAll(RegExp(r'[.!?]'), '').toLowerCase();
  }
}
