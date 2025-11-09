// No Flutter imports needed here.

/// Central place to resolve avatar keys (mood or context) into asset paths
/// and provide lightweight normalization/mappings.
class AvatarService {
  const AvatarService();

  /// Supported canonical avatar keys
  /// - moods: feliz, triste, pensativo, entusiasta
  /// - contexts: dormir_mejor, concentracion, falta_de_motivacion, estres
  static const Set<String> supportedKeys = {
    'feliz',
    'triste',
    'pensativo',
    'entusiasta',
    'dormir_mejor',
    'concentracion',
    'falta_de_motivacion',
    'estres',
  };

  /// Map synonyms from UI/sections to canonical keys
  static String normalizeKey(String input) {
    final raw = input.trim().toLowerCase();
    // quick replacements
    String k = raw
        .replaceAll('ó', 'o')
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ú', 'u')
        .replaceAll(' ', '_');

    // Mood synonyms
    switch (k) {
      case 'feliz':
      case 'alegre':
      case 'contento':
        return 'feliz';
      case 'triste':
      case 'bajoneado':
        return 'triste';
      case 'pensativo':
      case 'neutral':
      case 'tranquilo':
      case 'reflexivo':
        return 'pensativo';
      case 'entusiasta':
      case 'energetico':
      case 'motivado':
      case 'motivador':
        return 'entusiasta';
    }

    // Context synonyms
    switch (k) {
      case 'dormir_mejor':
      case 'suenio':
      case 'sueño':
      case 'sleep':
        return 'dormir_mejor';
      case 'concentracion':
      case 'focus':
      case 'enfoque':
        return 'concentracion';
      case 'falta_de_motivacion':
      case 'desmotivado':
      case 'desmotivacion':
        return 'falta_de_motivacion';
      case 'estres':
      case 'ansioso':
      case 'ansiedad':
      case 'stress':
        return 'estres';
    }

    // Already canonical?
    if (supportedKeys.contains(k)) return k;

    // Default fallback
    return 'entusiasta';
  }

  /// Return the asset path for a canonical or non-canonical key.
  /// Falls back to a safe default that already exists in the repo.
  static String assetFor(String key) {
    final canonical = normalizeKey(key);
    return 'assets/avatars/avatar_' + canonical + '.png';
  }

  /// Decide avatar from signals in the app. Mood has priority over section.
  /// Provide either [mood] or [section], or both.
  String resolve({String? mood, String? section}) {
    if (mood != null && mood.trim().isNotEmpty) {
      return normalizeKey(mood);
    }
    if (section != null && section.trim().isNotEmpty) {
      return normalizeKey(section);
    }
    return 'entusiasta';
  }
}
