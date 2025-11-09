class OnboardingService {
  // Basic
  String name = '';

  // Multi-choice onboarding data
  List<String> goals =
      <String>[]; // e.g., Reducir estrés, Dormir mejor, Ansiedad
  List<String> challenges =
      <String>[]; // e.g., Falta de motivación, Preocupaciones constantes
  List<String> preferences =
      <String>[]; // e.g., Respiración, Diario, Mindfulness, Psicoeducación

  // Routine
  bool notifications = true;
  String checkInTime = 'Mañana'; // Mañana | Tarde | Noche
  String cadence = 'Diario'; // Diario | 3 veces por semana | Semanal

  // Quiet hours / Do Not Disturb
  bool dndEnabled = false;
  String dndStart = '22:00'; // 24h format HH:mm
  String dndEnd = '07:00'; // 24h format HH:mm

  void reset() {
    name = '';
    goals = <String>[];
    challenges = <String>[];
    preferences = <String>[];
    notifications = true;
    checkInTime = 'Mañana';
    cadence = 'Diario';
    dndEnabled = false;
    dndStart = '22:00';
    dndEnd = '07:00';
  }
}

// Simple singleton
final onboardingService = OnboardingService();
